from django.db import migrations


class Migration(migrations.Migration):
    """The old factory lists are now views over the single master lists (masterdata 0001):
    only Django's record of the models is removed here, nothing in the database."""

    dependencies = [("factory", "0005_master_lists"), ("masterdata", "0001_merge_lists")]

    operations = [
        migrations.SeparateDatabaseAndState(
            state_operations=[migrations.DeleteModel(name=n) for n in
                              ("ProdCount", "RcSupplier", "WcSuppInfo", "RcPartyInfo", "WcParty", "YsParty", "RcBuyerInfo")],
            database_operations=[],
        ),
    ]
