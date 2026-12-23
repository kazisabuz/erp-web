from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):
    """user rights by role and menu item (core/rights.py) + site settings"""

    dependencies = [("core", "0011_audit_fields"), ("auth", "0012_alter_user_first_name_max_length")]

    operations = [
        migrations.CreateModel(
            name="RoleRight",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("key", models.CharField(max_length=120)),
                ("can_view", models.BooleanField(default=False)),
                ("can_add", models.BooleanField(default=False)),
                ("can_edit", models.BooleanField(default=False)),
                ("can_delete", models.BooleanField(default=False)),
                ("group", models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name="rights",
                                            to="auth.group")),
                ("created_on", models.DateTimeField(blank=True, editable=False, null=True)),
                ("created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
                ("ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
            ],
            options={"db_table": "core_role_right", "verbose_name": "Role Right", "unique_together": {("group", "key")}},
        ),
        migrations.CreateModel(
            name="AppSetting",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("key", models.CharField(max_length=50, unique=True)),
                ("value", models.CharField(blank=True, default="", max_length=200)),
                ("created_on", models.DateTimeField(blank=True, editable=False, null=True)),
                ("created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
                ("ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
            ],
            options={"db_table": "core_app_setting", "verbose_name": "App Setting"},
        ),
    ]
