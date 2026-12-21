from django.db import migrations, models


class Migration(migrations.Migration):
    """Supplier columns the procurement Supplier List uses (category, managing director, key person, evaluation)."""

    dependencies = [("factory", "0003_report_sql")]

    operations = [
        migrations.AlterField("stsupplier", "supp_name", models.CharField(max_length=100, blank=True, default="")),
        migrations.AlterField("stsupplier", "supp_address", models.CharField(max_length=200, blank=True, default="")),
        migrations.AlterField("stsupplier", "supp_phone", models.CharField(max_length=100, blank=True, default="")),
        migrations.AlterField("stsupplier", "supp_email", models.CharField(max_length=100, blank=True, default="")),
        migrations.AlterField("stsupplier", "supp_web", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "catagory_code", models.BigIntegerField(null=True, blank=True)),
        migrations.AddField("stsupplier", "fax", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "com_md", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "md_desi", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "md_mob", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "key_person", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "key_desi", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "key_per_mob", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "country", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("stsupplier", "scope", models.CharField(max_length=200, blank=True, default="")),
        migrations.AddField("stsupplier", "cat_price", models.CharField(max_length=20, blank=True, default="")),
        migrations.AddField("stsupplier", "cat_qual", models.CharField(max_length=40, blank=True, default="")),
        migrations.AddField("stsupplier", "cat_del", models.CharField(max_length=40, blank=True, default="")),
    ]
