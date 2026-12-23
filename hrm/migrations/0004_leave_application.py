from django.conf import settings
from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):
    """web-only tables: user <-> employee link and leave applications (approval flow)"""

    dependencies = [
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
        ("hrm", "0003_payroll_schema"),
    ]

    operations = [
        migrations.CreateModel(
            name="HrmUserEmployee",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("emp_id", models.BigIntegerField(unique=True)),
                ("user", models.OneToOneField(on_delete=django.db.models.deletion.CASCADE, related_name="hrm_link",
                                              to=settings.AUTH_USER_MODEL)),
            ],
            options={"db_table": "hrm_user_employee", "verbose_name": "HRM User - Employee"},
        ),
        migrations.CreateModel(
            name="HrmLeaveApplication",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("emp_id", models.BigIntegerField(db_index=True)),
                ("fiscal_year_id", models.BigIntegerField(blank=True, null=True)),
                ("lv_rule_id", models.BigIntegerField()),
                ("leave_start_date", models.DateField()),
                ("leave_end_date", models.DateField()),
                ("days", models.DecimalField(decimal_places=1, default=0, max_digits=6)),
                ("reason", models.CharField(blank=True, default="", max_length=500)),
                ("leave_address", models.CharField(blank=True, default="", max_length=150)),
                ("leave_contract_no", models.CharField(blank=True, default="", max_length=20)),
                ("attachment", models.BinaryField(blank=True, null=True)),
                ("attachment_name", models.CharField(blank=True, default="", max_length=150)),
                ("attachment_type", models.CharField(blank=True, default="", max_length=100)),
                ("reliever_emp_id", models.BigIntegerField(blank=True, null=True)),
                ("approver_emp_id", models.BigIntegerField(blank=True, null=True)),
                ("status", models.CharField(choices=[("W", "Waiting for reliever"), ("P", "Waiting for approval"),
                                                     ("A", "Approved"), ("J", "Rejected"), ("C", "Cancelled")],
                                            db_index=True, default="P", max_length=1)),
                ("applied_on", models.DateTimeField(auto_now_add=True)),
                ("reliever_on", models.DateTimeField(blank=True, null=True)),
                ("reliever_note", models.CharField(blank=True, default="", max_length=200)),
                ("decided_on", models.DateTimeField(blank=True, null=True)),
                ("decision_note", models.CharField(blank=True, default="", max_length=200)),
                ("lv_sl_no", models.BigIntegerField(blank=True, null=True)),
                ("applied_by", models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL,
                                                 related_name="+", to=settings.AUTH_USER_MODEL)),
                ("decided_by", models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.SET_NULL,
                                                 related_name="+", to=settings.AUTH_USER_MODEL)),
            ],
            options={"db_table": "hrm_leave_application", "verbose_name": "HRM Leave Application",
                     "ordering": ["-applied_on"]},
        ),
    ]
