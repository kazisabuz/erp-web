from django.db import migrations, models


class Migration(migrations.Migration):
    """audit columns created_on / created_by / ip_address on every table (core/audit.py fills them);
    nullable, so adding them is quick on big tables"""

    dependencies = [("procurement", "0003_remove_merged_lists"), ("hrm", "0006_project_masters")]

    operations = [
        migrations.AddField("prrepmst", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("prrepmst", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("prrepmst", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
        migrations.AddField("prregdtl", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("prregdtl", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("prregdtl", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
        migrations.AddField("workoredercond", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("workoredercond", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("workoredercond", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
        migrations.AddField("rcpplaningmst", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("rcpplaningmst", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("rcpplaningmst", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
        migrations.AddField("rcpplaningdtl", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("rcpplaningdtl", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("rcpplaningdtl", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
        migrations.AddField("suppbill", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("suppbill", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("suppbill", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
        migrations.AddField("suppcatagory", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("suppcatagory", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("suppcatagory", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
        migrations.AddField("condentry", "created_on", models.DateTimeField(blank=True, editable=False, null=True)),
        migrations.AddField("condentry", "created_by", models.CharField(blank=True, editable=False, max_length=50, null=True)),
        migrations.AddField("condentry", "ip_address", models.GenericIPAddressField(blank=True, editable=False, null=True)),
    ]
