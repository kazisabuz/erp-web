from django.db import migrations, models


class Migration(migrations.Migration):
    """pictures of the site kept in the database (login page logo)"""

    dependencies = [("core", "0012_role_rights")]

    operations = [
        migrations.CreateModel(
            name="AppImage",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("key", models.CharField(max_length=50, unique=True)),
                ("data", models.BinaryField()),
                ("content_type", models.CharField(blank=True, default="", max_length=50)),
                ("name", models.CharField(blank=True, default="", max_length=150)),
                ("created_on", models.DateTimeField(blank=True, editable=False, null=True)),
                ("created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
                ("ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
            ],
            options={"db_table": "core_app_image", "verbose_name": "App Image"},
        ),
    ]
