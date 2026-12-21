from django.db import migrations


class Migration(migrations.Migration):
    """PR_BANK and ROW_COTTON_GROUP are now views over BANK and RC_COTTON_GP (masterdata 0001):
    only Django's record of the models is removed here, nothing in the database."""

    dependencies = [("procurement", "0002_bank_code_report_sql"), ("masterdata", "0001_merge_lists")]

    operations = [
        migrations.SeparateDatabaseAndState(
            state_operations=[migrations.DeleteModel(name="PrBank"), migrations.DeleteModel(name="RowCottonGroup")],
            database_operations=[],
        ),
    ]
