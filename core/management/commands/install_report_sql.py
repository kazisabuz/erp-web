"""python manage.py install_report_sql  -  (re)create the PostgreSQL report objects:
core/sql/report_views.sql      Oracle views (LC_DELIVERY_VIEW, CHALLAN_WISE_BILL, INCOM_DEL_VIEW)
core/sql/oracle_functions.sql  the SMS Oracle functions (PI_ARR, LC_COUNT_QTY, DEL_COMP ...) in PostgreSQL
core/sql/report_functions.sql  one function per Oracle report query (schema rpt), installed one by one:
core/sql/factory_views.sql     Factory Module views          } only when the factory tables exist
core/sql/factory_report_functions.sql  Factory report functions } (factory app migrated)
core/sql/procurement_report_functions.sql  Procurement report functions (procurement app migrated)
core/sql/hrm_views.sql         HRM: schema hrmv, one view per hrm_* table under its Oracle name } only when the
core/sql/hrm_functions.sql     HRM Oracle functions (TIME_CONV, SAL_DEDUC, ADVAN ...)          } hrm tables exist
core/sql/hrm_report_views.sql  HRM: EMP_UNIT, V_SALARY, V_LEAVE ... (the views the payroll reports read)  }
core/sql/hrm_report_indexes.sql    HRM indexes for the reports (attendance, salary, leave ...)     }
core/sql/hrm_report_functions.sql  HRM report functions                                        } (hrm migrated)
                               a function that fails is reported and the others are still installed.
Safe to run again at any time (e.g. after editing a .sql file)."""
from pathlib import Path

from django.core.management.base import BaseCommand
from django.db import connection, transaction

SQL_DIR = Path(__file__).resolve().parents[2] / "sql"


def _say(stdout, text):
    if stdout:
        stdout.write(text)
        try:
            stdout.flush()
        except Exception:
            pass


BUSY_SQL = """SELECT pid, usename, state, now() - coalesce(xact_start, query_start) AS running,
                     left(regexp_replace(query, '\\s+', ' ', 'g'), 90)
              FROM pg_stat_activity
              WHERE datname = current_database() AND pid <> pg_backend_pid()
                AND (state LIKE 'idle in transaction%%'
                     OR (state = 'active' AND (query ILIKE '%%rpt.f_%%' OR now() - query_start > interval '5 seconds')))
              ORDER BY 4 DESC"""


def busy(cur):
    """other sessions that can hold the HRM tables: running reports, open transactions"""
    cur.execute(BUSY_SQL)
    return cur.fetchall()


def stop_reports(cur):
    """cancel report queries that are still running (e.g. a browser closed during a slow report)"""
    cur.execute("""SELECT pid, pg_cancel_backend(pid) FROM pg_stat_activity
                   WHERE datname = current_database() AND pid <> pg_backend_pid()
                     AND state = 'active' AND query ILIKE '%%rpt.f_%%'""")
    return len(cur.fetchall())


def install(conn=None, stdout=None, stop=False):
    conn = conn or connection
    failed = []
    with conn.cursor() as cur:
        if stop:
            _say(stdout, f"  stopped {stop_reports(cur)} running report(s)")
        others = busy(cur)
        if others:
            _say(stdout, "  other sessions are using the database (they can make this wait):")
            for pid, user, state, running, q in others:
                _say(stdout, f"    pid {pid} {user} {state} for {running}: {q}")
        # never wait for ever on a lock: stop with a message instead
        cur.execute("SET lock_timeout = '20s'")
        cur.execute("SHOW server_version_num")
        version = int(cur.fetchone()[0])
        cur.execute("SELECT to_regclass('rc_tran_mst') IS NOT NULL AND to_regclass('pay_shift') IS NOT NULL")
        factory = cur.fetchone()[0]
        cur.execute("SELECT to_regclass('pr_rep_mst') IS NOT NULL AND to_regclass('pr_bank') IS NOT NULL")
        procurement = factory and cur.fetchone()[0]
        cur.execute("SELECT to_regclass('hrm_employee') IS NOT NULL AND to_regclass('hrm_daily_attend') IS NOT NULL")
        hrm = cur.fetchone()[0]
        for name in (("hrm_views.sql", "hrm_functions.sql", "hrm_report_views.sql") if hrm else ()):
            if (SQL_DIR / name).exists():
                _say(stdout, f"  {name} ...")
                cur.execute((SQL_DIR / name).read_text(encoding="utf-8"))
                if stdout:
                    stdout.write(f"  {name}: done")
        if hrm and (SQL_DIR / "hrm_report_indexes.sql").exists():
            _say(stdout, "  hrm_report_indexes.sql ... (the first time this can take a few minutes on a big attendance table)")
            made = 0
            for stmt in (SQL_DIR / "hrm_report_indexes.sql").read_text(encoding="utf-8").split(";\n"):
                stmt = "\n".join(ln for ln in stmt.splitlines() if not ln.strip().startswith("--")).strip()
                if not stmt:
                    continue
                try:
                    with transaction.atomic(using=conn.alias):
                        cur.execute(stmt)
                    made += 1
                except Exception as e:          # a table this database does not have: skip that index
                    if "lock timeout" in str(e):
                        raise
                    failed.append(("index", str(e).splitlines()[0]))
            if stdout:
                stdout.write(f"  hrm_report_indexes.sql: {made} statements")
        for name in ("report_views.sql", "oracle_functions.sql") + (("factory_views.sql",) if factory else ()):
            if not (SQL_DIR / name).exists():
                continue
            _say(stdout, f"  {name} ...")
            cur.execute((SQL_DIR / name).read_text(encoding="utf-8"))
            if stdout:
                stdout.write(f"  {name}: done")
        if not factory and stdout:
            stdout.write("  factory tables not created yet: factory reports skipped (run migrate first)")
        blocks = []
        for name in (("report_functions.sql",) + (("factory_report_functions.sql",) if factory else ())
                     + (("procurement_report_functions.sql",) if procurement else ())
                     + (("hrm_report_functions.sql",) if hrm else ())):
            if not (SQL_DIR / name).exists():
                continue
            text = (SQL_DIR / name).read_text(encoding="utf-8")
            head, *more = text.split("\n-- @@ ")
            cur.execute(head)                   # CREATE SCHEMA rpt
            blocks += more
        _say(stdout, f"  installing {len(blocks)} report functions ...")
        for block in blocks:
            fn = block.split()[0]
            try:
                with transaction.atomic(using=conn.alias):
                    cur.execute("-- " + block)
            except Exception as e:              # keep going: one bad function must not stop the others
                if "lock timeout" in str(e):
                    raise
                failed.append((fn, str(e).splitlines()[0]))
        cur.execute("SELECT count(*) FROM pg_proc WHERE pronamespace = 'rpt'::regnamespace")
        n = cur.fetchone()[0]
        cur.execute("RESET lock_timeout")
    if stdout:
        stdout.write(f"  report_functions.sql: {n} functions (PostgreSQL {version // 10000})")
        for fn, err in failed:
            stdout.write(f"  NOT installed: {fn}: {err}")
    return n


class Command(BaseCommand):
    help = "Create/replace the PostgreSQL views and functions used by the reports."

    def add_arguments(self, parser):
        parser.add_argument("--stop-reports", action="store_true",
                            help="first cancel report queries that are still running in the database")

    def handle(self, *args, **opts):
        from django.db import OperationalError, connection as conn
        try:
            n = install(stdout=self.stdout, stop=opts.get("stop_reports"))
        except OperationalError as e:
            if "lock timeout" not in str(e):
                raise
            self.stdout.write(self.style.ERROR("Waited 20 seconds: another session is using the HRM tables."))
            try:
                conn.close()
                with conn.cursor() as cur:
                    for pid, user, state, running, q in busy(cur):
                        self.stdout.write(f"    pid {pid} {user} {state} for {running}: {q}")
            except Exception:
                pass
            self.stdout.write("Stop the ERP server (Ctrl+C in its window), then run:\n"
                              "    python manage.py install_report_sql --stop-reports")
            return
        self.stdout.write(self.style.SUCCESS(f"Report SQL installed: {n} report functions in schema rpt."))
