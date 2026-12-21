from django.db import migrations, models


class Migration(migrations.Migration):
    """Single master lists: COUNT takes the factory count columns, BANK the procurement bank columns,
    BUYER the raw cotton buyer id (the rows are merged by masterdata 0001)."""

    dependencies = [("core", "0009_report_sql")]

    operations = [
        # Count  (+ PROD_COUNT)
        migrations.AlterField("yarncount", "count_name", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("yarncount", "prod_count_id", models.BigIntegerField(unique=True, null=True, blank=True)),
        migrations.AddField("yarncount", "prod_type", models.CharField(max_length=50, blank=True, default="")),
        migrations.AddField("yarncount", "prod_sub_type", models.CharField(max_length=50, blank=True, default="")),
        migrations.AddField("yarncount", "lbs_op_bal", models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)),
        migrations.AddField("yarncount", "pkt_op_bal", models.BigIntegerField(null=True, blank=True)),
        migrations.AddField("yarncount", "kg_op_bal", models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)),
        # Bank  (+ procurement bank list)
        migrations.AlterField("bank", "bank_name", models.CharField(max_length=200, blank=True, default="")),
        migrations.AlterField("bank", "swift_cd", models.CharField(max_length=50, blank=True, default="")),
        migrations.AddField("bank", "contruct_no", models.CharField(max_length=50, blank=True, default="")),
        migrations.AddField("bank", "email", models.CharField(max_length=200, blank=True, default="")),
        migrations.AddField("bank", "fax", models.CharField(max_length=200, blank=True, default="")),
        migrations.AddField("bank", "web_site", models.CharField(max_length=200, blank=True, default="")),
        migrations.AddField("bank", "account_name", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("bank", "acc_no", models.CharField(max_length=200, blank=True, default="")),
        # Buyer  (+ RC_BUYER_INFO)
        migrations.AlterField("buyer", "buyer_name", models.CharField(max_length=150, blank=True, default="")),
        migrations.AddField("buyer", "buyer_id", models.BigIntegerField(unique=True, null=True, blank=True)),
    ]
