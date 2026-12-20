"""
Generic Oracle-Forms-style screens.

Most remaining input screens of sms_menu2.mmb are "a master block + detail blocks" or "a grid of rows".
Instead of a hand-written view + form + template for every screen, each one is described once in
sales/screen_defs.py with a Screen(...) and served by the views in sales/screen_views.py.

Three kinds:
  mode="master"  one record of `model` + detail blocks (Child) linked by a key value
  mode="grid"    an editable list of rows (PI Audit, L/C Audit, PI Status)
  mode="group"   rows of one table that share header values (Challan Entry: LC_DEL rows of one challan)

Details are linked by VALUE, not only by Django FK, because many Oracle detail tables have no
foreign key (e.g. MCN_BK_DTL.TRAN_MST_MST_ID -> MCN_BK_MST.TRAN_MST_ID). Child.link is the attribute
on the detail row (for an FK use its attname, e.g. "bill_id"), Child.parent_key the master field it holds.
"""
from dataclasses import dataclass, field
from decimal import Decimal
from typing import Callable, Optional

from django import forms
from django.db import models as dj
from django.db.models import Max

from .forms import DATE, company_choices

# --------------------------------------------------------------------------- LOVs (lists of values)

def _lov_buyer():
    from core.models import Buyer
    return [(b.buyer_code, f"{b.buyer_name.strip()} ({b.buyer_code})") for b in Buyer.objects.order_by("buyer_name")]


def _lov_bank():
    from core.models import Bank
    return [(b.bank_code, f"{b.bank_name.strip()}{', ' + b.branch_name.strip() if b.branch_name else ''} ({b.bank_code})")
            for b in Bank.objects.order_by("bank_name")]


def _lov_count():
    from core.models import YarnCount
    return [(c.count_code, f"{c.count_name.strip()}{' - ' + c.count_details.strip() if c.count_details else ''} ({c.count_code})")
            for c in YarnCount.objects.order_by("count_name")]


def _lov_employee():
    from core.models import Employee
    return [(e.emp_code, f"{e.emp_name.strip()} ({e.emp_code})") for e in Employee.objects.order_by("emp_name")]


def _lov_count_group():
    from core.models import CountGroup
    return [(str(g.cnt_gp_code), f"{g.name.strip()} ({g.cnt_gp_code})") for g in CountGroup.objects.order_by("name")]


def _lov_company():
    return company_choices()[1:]


LOVS = {"buyer": _lov_buyer, "bank": _lov_bank, "count": _lov_count, "employee": _lov_employee,
        "count_group": _lov_count_group, "company": _lov_company}

# FK target model -> LOV, so ForeignKey fields get the same "Name (code)" lists
FK_LOV = {"Buyer": "buyer", "Bank": "bank", "YarnCount": "count", "Employee": "employee"}
CURRENCIES = ["USD", "EURO", "TAKA"]


def lov_choices(kind, current=None):
    out = [("", "")] + list(LOVS[kind]())
    if current not in (None, "") and str(current) not in {str(v) for v, _ in out}:
        out.append((str(current), str(current)))
    return out


# --------------------------------------------------------------------------- screen description

@dataclass
class Child:
    model: type
    prefix: str
    title: str
    parent_key: str                       # field on the master whose value the rows carry
    link: str                             # attribute on the row holding that value (FK attname or plain column)
    fields: list
    labels: dict = field(default_factory=dict)
    lov: dict = field(default_factory=dict)          # field -> LOV name
    choices: dict = field(default_factory=dict)      # field -> list of values or (value, label)
    calc: dict = field(default_factory=dict)         # column -> (label, JS expression using v('field'))
    store: dict = field(default_factory=dict)        # field -> python fn(row) computed on save
    totals: list = field(default_factory=list)       # fields / calc columns summed in the footer
    defaults: dict = field(default_factory=dict)     # field -> value for new rows
    auto_id: Optional[str] = None                    # id column given MAX+1 on new rows
    drill: Optional[str] = None                      # screen key that opens one row (next level)
    extra: int = 5
    required: list = field(default_factory=list)     # a row with any value must have these
    order: list = field(default_factory=list)
    note: str = ""
    on_save: Optional[Callable] = None               # fn(row) after a row is saved
    on_delete: Optional[Callable] = None             # fn(row) before a row is deleted


@dataclass
class Screen:
    key: str
    title: str
    oracle: str
    model: type
    mode: str = "master"
    fields: list = field(default_factory=list)       # editable master fields (master) / row fields (grid, group)
    labels: dict = field(default_factory=dict)
    lov: dict = field(default_factory=dict)
    choices: dict = field(default_factory=dict)
    required: list = field(default_factory=list)
    readonly: list = field(default_factory=list)     # (label, fn(obj)) shown as display fields
    key_field: Optional[str] = None                  # generated number shown read-only (e.g. INV_CODE)
    key_label: str = ""
    new_key: Optional[Callable] = None               # fn(obj) -> value; default MAX(key_field)+1
    numbers: dict = field(default_factory=dict)      # field -> fn(obj) generated on insert (e.g. invoice no)
    children: list = field(default_factory=list)
    list_columns: list = field(default_factory=list) # (label, "field__path" or fn(obj))
    search: list = field(default_factory=list)       # lookups for the list search box
    order: list = field(default_factory=list)
    calc: dict = field(default_factory=dict)         # master display -> (label, JS expression using m('field'))
    store: dict = field(default_factory=dict)        # master field -> fn(obj) computed on save
    fill: dict = field(default_factory=dict)         # master field -> fn(value, request) -> {"master":{}, "children":{}}
    clean: Optional[Callable] = None                 # fn(form, formsets, obj) -> list of error texts (blocks the save)
    warn: Optional[Callable] = None                  # fn(form, formsets, obj) -> list of warnings (ABC_MESSAGE without RAISE)
    after_save: Optional[Callable] = None            # fn(obj, request, is_new)
    after_delete: Optional[Callable] = None          # fn(obj) before the record is deleted
    initial: Optional[Callable] = None               # fn(request) -> initial values of a new record
    group_fields: list = field(default_factory=list) # group mode: header fields shared by the rows
    group_keys: list = field(default_factory=list)   # group mode: header fields that identify the group
    line_required: list = field(default_factory=list)
    line_calc: dict = field(default_factory=dict)
    line_totals: list = field(default_factory=list)
    line_store: dict = field(default_factory=dict)
    group_defaults: Optional[Callable] = None        # group mode: fn() -> initial header values for a new group

    def group_initial(self):
        return self.group_defaults() if self.group_defaults else {}
    grid_filters: list = field(default_factory=list) # grid mode: (name, label, lookup, kind)
    grid_extra: int = 0
    grid_readonly: list = field(default_factory=list)  # grid mode: (label, fn(obj)) columns
    parent: Optional[tuple] = None                   # (screen key, parent key field, this model's link field)
    columns: int = 2
    note: str = ""
    menu_new: bool = True
    delete_children: bool = False                    # True: delete rows with the master; False: Oracle rule

    @property
    def list_url_name(self):
        return "sales:screen_list"


REGISTRY = {}


def register(*screens):
    for s in screens:
        REGISTRY[s.key] = s
    return screens


def get(key):
    return REGISTRY.get(key)


# --------------------------------------------------------------------------- forms

def _style(f, name, lov=None):
    w = f.widget
    if isinstance(w, (forms.Select, forms.SelectMultiple)):
        w.attrs.setdefault("class", "custom-select custom-select-sm")
    elif isinstance(w, forms.CheckboxInput):
        w.attrs.setdefault("class", "")
    else:
        w.attrs.setdefault("class", "form-control form-control-sm")
    w.attrs["class"] += f" f-{name}"
    if isinstance(f, (forms.DecimalField, forms.IntegerField, forms.FloatField)):
        w.attrs["class"] += " text-right"
        w.attrs.setdefault("step", "any")
    if isinstance(f, forms.DateField):
        w.attrs["class"] += " datefield"
        w.attrs["autocomplete"] = "off"
    if lov:
        w.attrs["data-lov"] = "1"


def _apply(form, spec_lov, spec_choices, labels, required, instance=None):
    for name, f in list(form.fields.items()):
        current = getattr(instance, name, None) if instance is not None else None
        if name in labels:
            f.label = labels[name]
        lov = spec_lov.get(name)
        if lov:
            form.fields[name] = f = forms.ChoiceField(label=f.label, required=f.required, choices=lov_choices(lov, current))
        elif name in spec_choices:
            vals = [(c, c) if not isinstance(c, (tuple, list)) else tuple(c) for c in spec_choices[name]]
            vals = [("", "")] + [v for v in vals if v[0] != ""]
            if current not in (None, "") and str(current) not in {str(v) for v, _ in vals}:
                vals.append((str(current), str(current)))
            form.fields[name] = f = forms.ChoiceField(label=f.label, required=f.required, choices=vals)
        elif isinstance(f, forms.ModelChoiceField):
            tgt = f.queryset.model.__name__
            if tgt in FK_LOV:
                lov = FK_LOV[tgt]
                rel = form._meta.model._meta.get_field(name)
                to = rel.target_field.attname
                labels_map = dict(LOVS[lov]())          # built once per form, not once per option
                f.label_from_instance = lambda o, m=labels_map, t=to: m.get(getattr(o, t), str(o))
                order = {"buyer": "buyer_name", "bank": "bank_name", "count": "count_name", "employee": "emp_name"}[lov]
                f.queryset = f.queryset.order_by(order)
        if name in required:
            f.required = True
        _style(f, name, lov or isinstance(f, forms.ModelChoiceField))


def _date_widgets(model, names):
    from django.db import models as m
    out = {}
    for n in names:
        try:
            if isinstance(model._meta.get_field(n), m.DateField):
                out[n] = DATE
        except Exception:
            pass
    return out


def master_form_class(screen):
    names = screen.fields

    class F(forms.ModelForm):
        class Meta:
            model = screen.model
            fields = names
            widgets = {**_date_widgets(screen.model, names)}

        def __init__(self, *a, **kw):
            super().__init__(*a, **kw)
            for n in names:
                fld, mf = self.fields.get(n), self._meta.model._meta.get_field(n)
                if fld is None:
                    continue
                if isinstance(fld.widget, forms.Textarea):
                    fld.widget.attrs["rows"] = 2
                elif isinstance(mf, dj.CharField) and (mf.max_length or 0) >= 300 \
                        and n not in screen.lov and n not in screen.choices:
                    fld.widget = forms.Textarea(attrs={"rows": 2})
            _apply(self, screen.lov, screen.choices, screen.labels, screen.required, self.instance)

        def clean(self):
            data = super().clean()
            for n, v in list(data.items()):
                fld = self._meta.model._meta.get_field(n) if n in names else None
                if fld is not None and getattr(fld, "max_length", None) and isinstance(v, str) and not fld.is_relation:
                    data[n] = v.strip()
            return data
    F.__name__ = f"{screen.model.__name__}ScreenForm"
    return F


def _row_form_class(model, names, lov, choices, labels):
    class R(forms.ModelForm):
        class Meta:
            pass
        Meta.model = model
        Meta.fields = names
        Meta.widgets = _date_widgets(model, names)

        def __init__(self, *a, **kw):
            super().__init__(*a, **kw)
            _apply(self, lov, choices, labels, [], self.instance)
            for f in self.fields.values():
                f.required = False
    return R


def child_formset(child, data=None, parent_value=None, new=False):
    form = _row_form_class(child.model, child.fields, child.lov, child.choices, child.labels)
    FS = forms.modelformset_factory(child.model, form=form, extra=child.extra, can_delete=True)
    qs = child.model.objects.none() if (new or parent_value in (None, "")) \
        else child.model.objects.filter(**{child.link: parent_value}).order_by(*(child.order or ["pk"]))
    return FS(data, queryset=qs, prefix=child.prefix)


def grid_formset(screen, data=None, queryset=None):
    form = _row_form_class(screen.model, screen.fields, screen.lov, screen.choices, screen.labels)
    FS = forms.modelformset_factory(screen.model, form=form, extra=screen.grid_extra, can_delete=bool(screen.grid_extra))
    return FS(data, queryset=queryset, prefix="rows")


def group_forms(screen, data=None, header_initial=None, queryset=None):
    hf = forms.models.fields_for_model(screen.model, fields=screen.group_fields,
                                       widgets=_date_widgets(screen.model, screen.group_fields))
    H = type("GroupHeader", (forms.Form,), dict(hf))
    H._meta = type("Meta", (), {"model": screen.model})       # _apply looks up model fields through _meta
    header = H(data, initial=header_initial or {})             # no prefix: ids are id_<field> like master forms
    _apply(header, screen.lov, screen.choices, screen.labels, screen.required)
    lines = grid_formset_lines(screen, data, queryset)
    return header, lines


def grid_formset_lines(screen, data, queryset):
    form = _row_form_class(screen.model, screen.fields, screen.lov, screen.choices, screen.labels)
    FS = forms.modelformset_factory(screen.model, form=form, extra=6, can_delete=True)
    return FS(data, queryset=queryset if queryset is not None else screen.model.objects.none(), prefix="lines")


# --------------------------------------------------------------------------- helpers used by definitions

def next_number(model, fieldname, **filters):
    """NVL(MAX(col),0)+1 (as the Oracle PRE-INSERT triggers did)."""
    v = model.objects.filter(**filters).aggregate(m=Max(fieldname))["m"]
    return (v or 0) + 1


def dec(v):
    try:
        return Decimal(str(v or 0))
    except Exception:
        return Decimal(0)


def row_has_data(form):
    cd = getattr(form, "cleaned_data", None) or {}
    return any(v not in (None, "", False) for k, v in cd.items() if k not in ("id", "DELETE"))


def resolve(obj, path):
    if callable(path):
        return path(obj)
    cur = obj
    for part in path.split("__"):
        cur = getattr(cur, part, None) if cur is not None else None
    return cur
