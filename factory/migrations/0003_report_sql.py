from django.db import migrations


def install(apps, schema_editor):
    """Factory report views and functions, now that the factory tables exist."""
    from core.management.commands.install_report_sql import install as run
    run(schema_editor.connection)


class Migration(migrations.Migration):

    dependencies = [("factory", "0002_payshift"), ("core", "0009_report_sql")]
    operations = [migrations.RunPython(install, migrations.RunPython.noop)]
