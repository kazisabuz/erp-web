from django.db import migrations, models


def install(apps, schema_editor):
    """Procurement report functions, now that the procurement tables exist."""
    from core.management.commands.install_report_sql import install as run
    run(schema_editor.connection)


class Migration(migrations.Migration):
    """PR_BANK.BANK_CODE as text (PR_REP_MST.BANK_CODE is text in the Oracle forms), then the report SQL."""

    dependencies = [("procurement", "0001_initial"), ("factory", "0004_stsupplier_procurement"), ("core", "0009_report_sql")]
    operations = [
        migrations.AlterField(model_name="prbank", name="bank_code", field=models.CharField(max_length=10, unique=True)),
        migrations.RunPython(install, migrations.RunPython.noop),
    ]
