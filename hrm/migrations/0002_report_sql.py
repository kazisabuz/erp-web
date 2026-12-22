from django.db import migrations


def install(apps, schema_editor):
    """HRM report SQL (hrmv views, HRM Oracle functions, report functions), now that the hrm tables exist."""
    from core.management.commands.install_report_sql import install as run
    run(schema_editor.connection)


class Migration(migrations.Migration):
    dependencies = [("hrm", "0001_initial"), ("core", "0009_report_sql")]
    operations = [migrations.RunPython(install, migrations.RunPython.noop)]
