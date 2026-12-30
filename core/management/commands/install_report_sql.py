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
core/sql/hrm_report_functions.sql  HRM report functions                                        } (hrm migrated)
                               a function that fails is reported and the others are still installed.
Safe to run again at any time (e.g. after editing a .sql file)."""
from pathlib import Path

from django.core.management.base import BaseCommand
from django.db import connection, transaction

SQL_DIR = Path(__file__).resolve().parents[2] / "sql"


def install(conn=None, stdout=None):
    conn = conn or connection
    failed = []
    with conn.cursor() as cur:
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
                cur.execute((SQL_DIR / name).read_text(encoding="utf-8"))
                if stdout:
                    stdout.write(f"  {name}: done")
        for name in ("report_views.sql", "oracle_functions.sql") + (("factory_views.sql",) if factory else ()):
            if not (SQL_DIR / name).exists():
                continue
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
        for block in blocks:
            fn = block.split()[0]
            try:
                with transaction.atomic(using=conn.alias):
                    cur.execute("-- " + block)
            except Exception as e:              # keep going: one bad function must not stop the others
                failed.append((fn, str(e).splitlines()[0]))
        cur.execute("SELECT count(*) FROM pg_proc WHERE pronamespace = 'rpt'::regnamespace")
        n = cur.fetchone()[0]
    if stdout:
        stdout.write(f"  report_functions.sql: {n} functions (PostgreSQL {version // 10000})")
        for fn, err in failed:
            stdout.write(f"  NOT installed: {fn}: {err}")
    return n


class Command(BaseCommand):
    help = "Create/replace the PostgreSQL views and functions used by the reports."

    def handle(self, *args, **opts):
        n = install(stdout=self.stdout)
        self.stdout.write(self.style.SUCCESS(f"Report SQL installed: {n} report functions in schema rpt."))
