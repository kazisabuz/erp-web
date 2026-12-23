from django.db import migrations, models


def seed(apps, schema_editor):
    S = apps.get_model("hrm", "HrmSetting")
    S.objects.get_or_create(key="EMP_ID_PREFIX", defaults={"value": "EMP-", "note": "Employee ID prefix, e.g. IPDC-"})
    S.objects.get_or_create(key="EMP_ID_DIGITS", defaults={"value": "4", "note": "digits of the number: 4 -> 0001"})


class Migration(migrations.Migration):
    """Employee ID shown everywhere as Name (ID); its format is an HRM setting"""

    dependencies = [("hrm", "0006_project_masters")]

    operations = [
        migrations.AddField("hrmemployee", "emp_display_id",
                            models.CharField(blank=True, max_length=30, null=True, unique=True)),
        migrations.CreateModel(
            name="HrmSetting",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("key", models.CharField(max_length=50, unique=True)),
                ("value", models.CharField(blank=True, default="", max_length=200)),
                ("note", models.CharField(blank=True, default="", max_length=200)),
            ],
            options={"db_table": "hrm_setting", "verbose_name": "HRM Setting"},
        ),
        migrations.RunPython(seed, migrations.RunPython.noop),
    ]
