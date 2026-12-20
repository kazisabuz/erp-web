"""
Every table gets a basic list / search / edit screen in /admin/ automatically.
Good enough for master data (Buyer, Bank, Count, Employee ...) and for checking imported data.
Real data-entry screens (PI, LC, DO ...) are built separately in the `sales` app etc.
"""
from django.apps import apps
from django.contrib import admin
from django.db import models

SEARCHABLE = (models.CharField,)


def make_admin(model):
    fields = [f for f in model._meta.concrete_fields if f.name != "id" and not isinstance(f, models.BinaryField)]
    list_display = [f.name for f in fields[:7]]
    search = [f.name for f in fields if isinstance(f, SEARCHABLE) and (f.max_length or 0) <= 1010]
    fk_names = [f.name for f in fields if f.is_relation and f.editable]
    readonly = [f.name for f in fields if not f.editable]          # e.g. created_by / created_at
    return type(f"{model.__name__}Admin", (admin.ModelAdmin,), {
        "list_display": list_display,
        "search_fields": search,
        "raw_id_fields": fk_names,      # avoids loading thousands of rows into dropdowns
        "readonly_fields": readonly,
        "list_per_page": 50,
    })


for m in apps.get_app_config("core").get_models():
    admin.site.register(m, make_admin(m))


# ---- D.O number setting: company as a dropdown from COMPANY_INFO -------------------
from django import forms  # noqa: E402

from .models import CompanyInfo, DoNumberSetting  # noqa: E402


class DoNumberSettingForm(forms.ModelForm):
    company_name = forms.ChoiceField(required=False, label="Company",
                                     help_text="Leave empty = default for all companies without their own setting.")

    class Meta:
        model = DoNumberSetting
        fields = ["company_name", "do_type", "prefix", "digits", "last_number"]

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["company_name"].choices = [("", "-- All companies (default) --")] + [
            (c.comp_sort.strip(), f"{c.com_name.strip()} ({c.comp_sort.strip()})")
            for c in CompanyInfo.objects.exclude(comp_sort="").order_by("com_name")]


admin.site.unregister(DoNumberSetting)


@admin.register(DoNumberSetting)
class DoNumberSettingAdmin(admin.ModelAdmin):
    form = DoNumberSettingForm
    list_display = ("company_name", "do_type", "prefix", "digits", "last_number", "example", "updated_on")
    list_editable = ("prefix", "digits", "last_number")
    list_filter = ("do_type",)

    @admin.display(description="Next D.O number")
    def example(self, obj):
        n = obj.last_number + 1
        return f"{obj.prefix}{n:0{obj.digits}d}"
