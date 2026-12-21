from pathlib import Path

from django.db import migrations

SQL = Path(__file__).resolve().parents[1] / "sql" / "merge_masters.sql"


def merge(apps, schema_editor):
    """One list per master: merge the old duplicate lists (same name -> one record), re-point the entries
    that used the old ids, keep the old tables as MD_OLD_<name>, and put views with the old names in their place."""
    with schema_editor.connection.cursor() as c:
        c.execute(SQL.read_text(encoding="utf-8"))
        c.execute("SELECT * FROM md_merge_all()")
        for (line,) in c.fetchall():
            print("  " + line)
    # the report views / functions read the old names: (re)install them over the new views
    from core.management.commands.install_report_sql import install
    install(schema_editor.connection)


class Migration(migrations.Migration):
    atomic = True
    dependencies = [("core", "0010_master_lists"), ("factory", "0005_master_lists"),
                    ("procurement", "0002_bank_code_report_sql")]
    operations = [migrations.RunPython(merge, migrations.RunPython.noop)]
