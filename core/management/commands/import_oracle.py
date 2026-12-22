"""
Copy ALL tables of the Oracle SMS schema into PostgreSQL (Oracle is only read, never changed).

    python manage.py import_oracle --dry-run              # full test run, then roll back
    python manage.py import_oracle                        # copy everything
    python manage.py import_oracle --replace              # empty PostgreSQL tables first, then copy
    python manage.py import_oracle --tables PI_MASTER PI_DETAILS   # only some tables (+ --replace to reload them)

Rules:
  * Column names are matched automatically (PostgreSQL column = Oracle column in lower case).
  * Text: NULL -> '', CHAR padding trimmed, too-long values cut to the column size (reported).
  * Master codes (buyer / bank / count / employee) that are used but missing in the master table
    get a placeholder row "UNKNOWN <code>", so no transaction loses its reference.
  * Detail rows whose header does not exist (orphans) are skipped and reported.
  * Duplicate natural keys (e.g. the same INV_NO twice in BILL_EXCHANGE) - first row kept, rest reported.
  * The old duplicate master lists (PROD_COUNT, RC_SUPPLIER, WC_SUPP_INFO, RC_PARTY_INFO, WC_PARTY, YS_PARTY,
    RC_BUYER_INFO) are copied into MD_OLD_<name> and merged into the single lists (COUNT, ST_SUPPLIER,
    PARTY, BUYER) by md_merge_all() (masterdata/sql/merge_masters.sql); the entries copied in the same run
    are re-pointed from the old ids to the merged records.
"""
import datetime as dt
from collections import defaultdict
from decimal import Decimal, InvalidOperation

from django.apps import apps
from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import connection, models, transaction
from django.utils import timezone

MASTER_NAME_FIELD = {"Buyer": "buyer_name", "Bank": "bank_name", "YarnCount": "count_name", "Employee": "emp_name"}
LEGACY_ISLAMI_BANK_CODE = "7"
EXPECTED_NEW_FIELDS = {"default_nego_bank", "created_by", "created_at", "created_on", "ip_address",   # new columns, not in Oracle
                       "delivery_order", "full_bil_id", "tran_id", "deposit", "con_rate", "conv_rate",
                       "ex_rate_agt_loss", "total", "lc_rcv", "variance", "reg_inv_no",
                       "ex_rate_or_loss", "sales_return", "bkdoc_sub_date", "bk_accept_date", "payment_date",
                       "btma_sub_date", "btma_rcv_date"}
LEGACY_ISLAMI_BANK_BUYERS = {52, 1, 5, 133, 57, 248, 48, 140, 257, 19, 323, 324, 325}

# old Oracle list -> (single list, PostgreSQL tables that use its ids)   see masterdata/sql/merge_masters.sql
MERGED_LISTS = {
    "PROD_COUNT": ("count", ["ys_tran_dtl", "prod_dtl", "tran_dtl_ring", "tran_dtl_cone", "tran_dtl_rotton"]),
    "RC_SUPPLIER": ("supplier", ["rc_tran_mst", "rc_landed_mst", "rcp_planing_dtl"]),
    "WC_SUPP_INFO": ("supplier", ["wc_tran_mst"]),
    "RC_PARTY_INFO": ("party", ["rc_tran_mst", "rc_landed_mst"]),
    "WC_PARTY": ("party", ["wc_tran_mst"]),
    "YS_PARTY": ("party", ["ys_tran_mst"]),
    "RC_BUYER_INFO": ("buyer", ["rc_tran_mst", "rc_landed_mst"]),
}
# the single list a master table belongs to (reloading it means merging its old lists again)
MERGED_MASTERS = {"count": "count", "st_supplier": "supplier", "party": "party", "buyer": "buyer"}


class DryRun(Exception):
    pass


def ordered_models():
    """Models in dependency order: referenced tables first."""
    ms = [m for app in ("core", "factory", "procurement", "hrm") if apps.is_installed(app)
          for m in apps.get_app_config(app).get_models()
          if getattr(m, "ORACLE_TABLE", None)]
    done, out = set(), []

    def visit(m):
        if m in done:
            return
        done.add(m)
        for f in m._meta.concrete_fields:
            if f.is_relation and f.related_model is not m and f.related_model in ms:
                visit(f.related_model)
        out.append(m)
    for m in ms:
        visit(m)
    return out


class Command(BaseCommand):
    help = "Copy the Oracle SMS schema into PostgreSQL"

    def note(self, table, msg, example=None, n=1):
        entry = self.report[table].setdefault(msg, [0, []])
        entry[0] += n
        if example is not None and len(entry[1]) < 8 and example not in entry[1]:
            entry[1].append(example)

    def add_arguments(self, p):
        p.add_argument("--dry-run", action="store_true")
        p.add_argument("--replace", action="store_true", help="Empty the PostgreSQL tables first")
        p.add_argument("--tables", nargs="*", help="Oracle table names to import (default: all)")
        p.add_argument("--skip", nargs="*", help="Oracle table names to leave out (e.g. big raw punch logs)")
        p.add_argument("--app", help="Only the tables of this app, e.g. --app hrm (HRM schema tables)")
        p.add_argument("--batch", type=int, default=2000)
        p.add_argument("--no-placeholders", dest="placeholders", action="store_false",
                       help="Do not create UNKNOWN masters; keep the code empty instead (reported)")

    # ------------------------------------------------------------------ oracle
    def connect(self, app=None):
        try:
            import oracledb
        except ImportError:
            raise CommandError("pip install oracledb")
        cfg = dict(settings.ORACLE_SOURCE)
        if app == "hrm":     # the HRM schema has its own Oracle login: HRM_ORACLE_USER / _PASSWORD / _DSN in .env
            import os
            cfg["user"] = os.environ.get("HRM_ORACLE_USER") or cfg["user"]
            cfg["password"] = os.environ.get("HRM_ORACLE_PASSWORD") or cfg["password"]
            cfg["dsn"] = os.environ.get("HRM_ORACLE_DSN") or cfg["dsn"]
        if not cfg["dsn"]:
            raise CommandError("Set ORACLE_DSN, ORACLE_USER, ORACLE_PASSWORD in .env")
        if cfg.get("client_lib_dir"):
            oracledb.init_oracle_client(lib_dir=cfg["client_lib_dir"])
        oracledb.defaults.fetch_decimals = True      # keep exact NUMBER values (no float rounding)
        return oracledb.connect(user=cfg["user"], password=cfg["password"], dsn=cfg["dsn"])

    # ------------------------------------------------------------------ main
    def handle(self, *a, **o):
        self.report = defaultdict(dict)
        self.placeholders = o["placeholders"]
        self.batch = o["batch"]
        models_ = ordered_models()
        if o["app"]:
            models_ = [m for m in models_ if m._meta.app_label == o["app"]]
            if not models_:
                raise CommandError(f"No Oracle tables in app '{o['app']}' (is it in INSTALLED_APPS?)")
        if o["skip"]:
            skip = {t.upper() for t in o["skip"]}
            models_ = [m for m in models_ if m.ORACLE_TABLE not in skip]
        if o["tables"]:
            wanted = {t.upper() for t in o["tables"]}
            unknown = wanted - {m.ORACLE_TABLE for m in models_} - set(MERGED_LISTS)
            if unknown:
                raise CommandError(f"Unknown tables: {', '.join(sorted(unknown))}")
            if o["replace"]:
                # TRUNCATE ... CASCADE also empties child tables, so reload those too
                changed = True
                while changed:
                    changed = False
                    for m in models_:
                        if m.ORACLE_TABLE not in wanted and any(
                                f.is_relation and getattr(f.related_model, "ORACLE_TABLE", None) in wanted
                                and f.remote_field.on_delete is models.CASCADE
                                for f in m._meta.concrete_fields):
                            wanted.add(m.ORACLE_TABLE)
                            changed = True
            models_ = [m for m in models_ if m.ORACLE_TABLE in wanted]
        conn = self.connect(o["app"])
        try:
            with transaction.atomic():
                if o["replace"]:
                    names = ", ".join(connection.ops.quote_name(m._meta.db_table) for m in models_)
                    with connection.cursor() as c:
                        c.execute(f"TRUNCATE {names} RESTART IDENTITY CASCADE")
                for m in models_:
                    self.import_model(conn, m)
                self.post_import()
                legacy = [t for t in MERGED_LISTS if not o["tables"] or t in {x.upper() for x in o["tables"]}]
                if o["app"] and o["app"] != "masterdata":
                    legacy = []                     # e.g. --app hrm: the merged master lists are not touched
                self.merge_lists(conn, legacy, {m._meta.db_table for m in models_})
                if o["dry_run"]:
                    raise DryRun
        except DryRun:
            self.stdout.write(self.style.WARNING("\nDRY RUN - everything rolled back, nothing saved."))
        finally:
            conn.close()
        self.print_report()

    def import_model(self, conn, model):
        table = model.ORACLE_TABLE
        cur = conn.cursor()
        try:
            schema = getattr(model, "ORACLE_SCHEMA", None)        # e.g. HRM tables are in schema HRM
            cur.execute(f'SELECT * FROM "{schema}"."{table}"' if schema else f'SELECT * FROM "{table}"')
        except Exception as e:  # table missing in this Oracle DB
            self.note(table, f"cannot read table: {e}")
            return
        ora_cols = [d[0].upper() for d in cur.description]
        fields = [f for f in model._meta.concrete_fields if not f.primary_key and f.column.upper() in ora_cols]
        not_in_oracle = [f.name for f in model._meta.concrete_fields
                         if not f.primary_key and f.column.upper() not in ora_cols]
        extra_in_oracle = set(ora_cols) - {f.column.upper() for f in model._meta.concrete_fields}
        if extra_in_oracle:
            self.note(table, f"Oracle columns not in model (ignored): {', '.join(sorted(extra_in_oracle))}")
        not_in_oracle = [n for n in not_in_oracle if n not in EXPECTED_NEW_FIELDS]
        if not_in_oracle:
            self.note(table, f"model fields not in Oracle (left empty): {', '.join(not_in_oracle)}")
        idx = {c: i for i, c in enumerate(ora_cols)}

        uniques = [f for f in fields if f.unique]
        seen = {f.name: set(model.objects.values_list(f.attname, flat=True)) for f in uniques}
        fk_cache = {}
        for f in fields:
            if f.is_relation:
                tgt = f.target_field
                fk_cache[f.name] = set(f.related_model.objects.values_list(tgt.attname, flat=True))

        buf, n = [], 0
        for row in cur:
            obj, ok = {}, True
            for f in fields:
                raw = row[idx[f.column.upper()]]
                if f.is_relation:
                    val = self.convert(f.target_field, raw, table, f.column)
                    if val in (None, ""):
                        if not f.null:
                            self.note(table, f"skipped: empty {f.column.upper()} (required)")
                            ok = False
                            break
                        val = None
                    elif val not in fk_cache[f.name]:
                        if f.remote_field.on_delete is models.CASCADE:
                            self.note(table, f"skipped orphan: {f.column.upper()} not found in {f.related_model.ORACLE_TABLE}", val)
                            ok = False
                            break
                        target = f.related_model.ORACLE_TABLE
                        if self.placeholders:
                            self.make_placeholder(f, val)
                            fk_cache[f.name].add(val)
                            self.note(table, f"{f.column.upper()} code missing in {target} -> placeholder created", val)
                        else:
                            self.note(table, f"{f.column.upper()} code missing in {target} -> left empty", val)
                            val = None
                    obj[f.attname] = val
                else:
                    val = self.convert(f, raw, table, f.column)
                    if f.unique:
                        if val in (None, ""):
                            self.note(table, f"skipped: empty natural key {f.column.upper()}")
                            ok = False
                            break
                        if val in seen[f.name]:
                            self.note(table, f"skipped duplicate {f.column.upper()} (first row kept)", val)
                            ok = False
                            break
                    obj[f.attname] = val
            if not ok:
                continue
            for f in uniques:
                seen[f.name].add(obj[f.attname])
            buf.append(model(**obj))
            if len(buf) >= self.batch:
                model.objects.bulk_create(buf)
                n += len(buf)
                buf = []
        if buf:
            model.objects.bulk_create(buf)
            n += len(buf)
        self.stdout.write(f"{table:<24} {n:>8} rows")

    # ------------------------------------------------------------------ helpers
    def convert(self, f, v, table, col):
        if isinstance(f, (models.CharField, models.TextField)):
            if v is None:
                return "" if not f.null else None
            if isinstance(v, Decimal):
                v = format(v.normalize(), "f")       # number stored in a text column, e.g. code 52 -> "52"
            s = str(v).strip()
            if f.max_length and len(s) > f.max_length:
                self.note(table, f"text cut to {f.max_length} chars in {col.upper()}", s[:30])
                s = s[:f.max_length]
            return s
        if v is None:
            return None
        if isinstance(f, models.DateTimeField):
            return timezone.make_aware(v) if timezone.is_naive(v) else v
        if isinstance(f, models.DateField):
            return v.date() if isinstance(v, dt.datetime) else v
        if isinstance(f, (models.IntegerField, models.BigIntegerField)) and not isinstance(f, models.AutoField):
            try:
                return int(Decimal(str(v).strip()))
            except (InvalidOperation, ValueError):
                self.note(table, f"not a number in {col.upper()} (set empty)", str(v)[:20])
                return None
        if isinstance(f, models.DecimalField):
            try:
                return Decimal(str(v).strip())
            except InvalidOperation:
                self.note(table, f"not a number in {col.upper()} (set empty)", str(v)[:20])
                return None
        if isinstance(f, models.FloatField):
            return float(v)
        if isinstance(f, models.BinaryField):
            return bytes(v)
        return v

    def make_placeholder(self, fk, val):
        target = fk.related_model
        data = {fk.target_field.attname: val}
        name_field = MASTER_NAME_FIELD.get(target.__name__)
        if name_field:
            data[name_field] = f"UNKNOWN {val}"
        target.objects.create(**data)
        self.note(target.ORACLE_TABLE, "placeholder rows created (UNKNOWN <code>)", val)

    def post_import(self):
        """Fill the new BUYER.default_nego_bank column from the list hard-coded in PI_ENTRY."""
        Buyer = apps.get_model("core", "Buyer")
        Bank = apps.get_model("core", "Bank")
        if not Bank.objects.filter(bank_code=LEGACY_ISLAMI_BANK_CODE).exists():
            return
        codes = [b for b in Buyer.objects.values_list("buyer_code", flat=True)
                 if b.isdigit() and int(b) in LEGACY_ISLAMI_BANK_BUYERS]
        Buyer.objects.filter(buyer_code__in=codes).update(default_nego_bank_id=LEGACY_ISLAMI_BANK_CODE)

    def merge_lists(self, conn, legacy, loaded):
        """Copy the old duplicate lists into MD_OLD_<name> and merge them into the single master lists."""
        with connection.cursor() as c:
            c.execute("SELECT to_regproc('md_merge_all') IS NOT NULL")
            if not c.fetchone()[0]:
                self.note("MASTER DATA", "md_merge_all() missing: run migrate first (masterdata 0001)")
                return
            lists = {MERGED_MASTERS[t] for t in loaded if t in MERGED_MASTERS}
            for table in legacy:
                old = "md_old_" + table.lower()
                c.execute("SELECT to_regclass(%s) IS NOT NULL", [old])
                if not c.fetchone()[0]:
                    continue
                cur = conn.cursor()
                try:
                    cur.execute(f'SELECT * FROM "{table}"')
                except Exception as e:
                    self.note(table, f"cannot read table: {e}")
                    continue
                c.execute("SELECT column_name FROM information_schema.columns WHERE table_schema = current_schema() "
                          "AND table_name = %s AND column_name <> 'id'", [old])
                pg_cols = {r[0] for r in c.fetchall()}
                ora = [d[0].lower() for d in cur.description]
                cols = [x for x in ora if x in pg_cols]
                rows = [[(v.strip() if isinstance(v, str) else v) for i, v in enumerate(r) if ora[i] in cols] for r in cur]
                c.execute(f"TRUNCATE {old}")
                if rows:
                    c.executemany(f"INSERT INTO {old} ({', '.join(cols)}) VALUES ({', '.join(['%s'] * len(cols))})", rows)
                lists.add(MERGED_LISTS[table][0])
                self.stdout.write(f"{table:<24} {len(rows):>8} rows  (merged into the single list)")
            for lst in sorted(lists):
                # merge this list again; re-point only the entries copied in this run (they carry the old ids)
                c.execute("DELETE FROM md_id_map WHERE list = %s", [lst])
                c.execute("DELETE FROM md_done WHERE step LIKE %s", [f"merge {lst} %"])
                for tbl in loaded:
                    c.execute("DELETE FROM md_done WHERE step LIKE %s", [f"repoint {lst} % {tbl}.%"])
            if lists:
                c.execute("SELECT * FROM md_merge_all()")
                for (line,) in c.fetchall():
                    self.stdout.write("  " + line)

    def print_report(self):
        self.stdout.write("\n===== REPORT =====")
        if not self.report:
            self.stdout.write("No problems found.")
        for table, issues in self.report.items():
            self.stdout.write(self.style.WARNING(table))
            for msg, (n, examples) in issues.items():
                ex = f"   e.g. {', '.join(map(str, examples))}" if examples else ""
                self.stdout.write(f"   {n:>7}  {msg}{ex}")
        self.stdout.write(self.style.SUCCESS("Done."))
