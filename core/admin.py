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
    fk_names = [f.name for f in fields if f.is_relation]
    return type(f"{model.__name__}Admin", (admin.ModelAdmin,), {
        "list_display": list_display,
        "search_fields": search,
        "raw_id_fields": fk_names,      # avoids loading thousands of rows into dropdowns
        "list_per_page": 50,
    })


for m in apps.get_app_config("core").get_models():
    admin.site.register(m, make_admin(m))
