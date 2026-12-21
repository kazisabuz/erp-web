from django.db import migrations, models


class Migration(migrations.Migration):
    """Single master lists: PARTY takes the phone/fax/web columns of the three party lists; longer names for the
    merged supplier and cotton group lists (the rows are merged by masterdata 0001)."""

    dependencies = [("factory", "0004_stsupplier_procurement")]

    operations = [
        migrations.AlterField("facparty", "name", models.CharField(max_length=150, blank=True, default="")),
        migrations.AddField("facparty", "phone", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("facparty", "fax", models.CharField(max_length=100, blank=True, default="")),
        migrations.AddField("facparty", "web", models.CharField(max_length=100, blank=True, default="")),
        migrations.AlterField("stsupplier", "supp_name", models.CharField(max_length=150, blank=True, default="")),
        migrations.AlterField("rccottongp", "cotton_group", models.CharField(max_length=200, blank=True, default="")),
    ]
