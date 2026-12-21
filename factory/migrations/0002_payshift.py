from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [("factory", "0001_initial")]

    operations = [
        migrations.CreateModel(
            name="PayShift",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("shift_id", models.BigIntegerField(null=True, blank=True)),
                ("shift_name", models.CharField(max_length=50, blank=True, default="")),
            ],
            options={"db_table": "pay_shift", "verbose_name": "Pay Shift"},
        ),
    ]
