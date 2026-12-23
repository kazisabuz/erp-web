from pathlib import Path

from django.db import migrations

BASE = Path(__file__).resolve().parents[2]
SQL_MD = BASE / "masterdata" / "sql" / "merge_masters.sql"      # md_* helper functions
SQL = Path(__file__).resolve().parents[1] / "sql" / "hrm_masters.sql"


def merge(apps, schema_editor):
    """Employee, department, section, designation and company of the whole project come from HRM:
    old entries are re-pointed to the HRM row with the same name, the old tables are kept as MD_OLD_<name>
    and views with the old names / columns over the HRM tables take their place (the reports keep working)."""
    with schema_editor.connection.cursor() as c:
        c.execute(SQL_MD.read_text(encoding="utf-8"))
        c.execute(SQL.read_text(encoding="utf-8"))
        c.execute("SELECT * FROM hm_merge_all()")
        for (line,) in c.fetchall():
            print("  " + line)
        c.execute("SELECT source, old_id, old_name FROM hm_unmatched ORDER BY source, old_name")
        rows = c.fetchall()
        if rows:
            print("  old employees with no HRM employee of the same name (add or rename them in HRM, then tell IT):")
            for src, oid, nm in rows:
                print(f"    {'Commercial' if src == 'employee' else 'Factory/Store'} {oid}: {nm}")
    from core.management.commands.install_report_sql import install
    install(schema_editor.connection)


class Migration(migrations.Migration):
    atomic = True
    dependencies = [("hrm", "0005_company_print_fields"), ("masterdata", "0002_units_kg_lbs"),
                    ("core", "0010_master_lists"), ("factory", "0006_remove_merged_lists"),
                    ("procurement", "0003_remove_merged_lists")]
    operations = [migrations.RunPython(merge, migrations.RunPython.noop)]
