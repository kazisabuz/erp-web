from django.db import migrations


def install(apps, schema_editor):
    from core.management.commands.install_report_sql import install as run
    run(schema_editor.connection)


def remove(apps, schema_editor):
    with schema_editor.connection.cursor() as cur:
        cur.execute("DROP SCHEMA IF EXISTS rpt CASCADE;"
                    "DROP VIEW IF EXISTS lc_delivery_view, challan_wise_bill, incom_del_view;")


class Migration(migrations.Migration):
    """Oracle views, SMS functions and the report functions (schema rpt) - see core/sql/."""

    dependencies = [("core", "0008_docrec_report_columns")]
    operations = [migrations.RunPython(install, remove)]
