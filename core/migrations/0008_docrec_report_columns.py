from django.db import migrations, models


class Migration(migrations.Migration):
    """DOC_REC columns read by Oracle reports (Realise_rep, pamnt_trukar) but missing from the DDL export."""

    dependencies = [("core", "0007_docrec_reg_inv_no_alterdocont")]

    operations = [
        migrations.AddField("docrec", "ex_rate_or_loss", models.DecimalField("Exchange rate gain/loss", max_digits=24, decimal_places=6, null=True, blank=True)),
        migrations.AddField("docrec", "sales_return", models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)),
        migrations.AddField("docrec", "bkdoc_sub_date", models.DateField("Bank doc sub date (old)", null=True, blank=True)),
        migrations.AddField("docrec", "bk_accept_date", models.DateField("Bank accept date (old)", null=True, blank=True)),
        migrations.AddField("docrec", "payment_date", models.DateField(null=True, blank=True)),
        migrations.AddField("docrec", "btma_sub_date", models.DateField("BTMA sub date", null=True, blank=True)),
        migrations.AddField("docrec", "btma_rcv_date", models.DateField("BTMA rcv date", null=True, blank=True)),
    ]
