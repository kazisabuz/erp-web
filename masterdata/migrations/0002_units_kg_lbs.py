from django.db import migrations


def seed(apps, schema_editor):
    """The Unit Entry list gets the units the forms already used (KG, LBS on the challan) if they are missing."""
    U = apps.get_model("factory", "StUnitConvert")
    have = {(n or "").strip().upper() for n in U.objects.values_list("unit_name", flat=True)}
    nxt = (max(U.objects.values_list("st_unit_convert_id", flat=True), default=0) or 0) + 1
    for name in ("KG", "LBS"):
        if name not in have:
            U.objects.create(st_unit_convert_id=nxt, unit_name=name, convert_unit="", convert_qty=None)
            nxt += 1


class Migration(migrations.Migration):
    dependencies = [("masterdata", "0001_merge_lists"), ("factory", "0006_remove_merged_lists")]
    operations = [migrations.RunPython(seed, migrations.RunPython.noop)]
