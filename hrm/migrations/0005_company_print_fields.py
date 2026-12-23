from django.db import migrations, models


class Migration(migrations.Migration):
    """HRM company = the company list of the whole project: short name, phones, email, factory address"""

    dependencies = [("hrm", "0004_leave_application")]

    operations = [
        migrations.AddField("hrmcompanyinfo", name, models.CharField(blank=True, default="", max_length=n))
        for name, n in (("comp_sort", 30), ("phone", 20), ("fax", 20), ("email", 100), ("fac_addr", 200),
                        ("fac_phone", 20), ("fac_email", 200), ("com_id", 100))
    ]
