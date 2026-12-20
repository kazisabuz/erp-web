"""Views that serve every Screen of sales/screen_defs.py (see sales/screens.py)."""
from urllib.parse import urlencode

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.core.paginator import Paginator
from django.db import transaction
from django.db.models import Count, Min, Q, Sum
from django.http import Http404, JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.views.decorators.http import require_POST

from . import screen_defs  # noqa: F401  (registers the screens)
from . import screens as S


def _screen(key, mode=None):
    s = S.get(key)
    if not s or (mode and s.mode != mode):
        raise Http404("Unknown screen")
    return s


def _show(v):
    """12.0000 -> 12 for numeric keys."""
    from decimal import Decimal
    if isinstance(v, Decimal) and v == v.to_integral_value():
        return str(int(v))
    return "" if v is None else str(v)


def _perm(request, s, action):
    if not request.user.has_perm(f"core.{action}_{s.model._meta.model_name}"):
        raise PermissionDenied


def _parent_info(s, obj=None, parent_value=None):
    """Drill-down screens: the record one level up, for the 'back' link."""
    if not s.parent:
        return None
    pkey, pfield, link = s.parent
    ps = S.get(pkey)
    value = getattr(obj, link) if obj is not None else parent_value
    if value in (None, "") or not ps:
        return None
    pobj = ps.model.objects.filter(**{pfield: value}).first()
    return {"screen": ps, "obj": pobj, "value": value,
            "url": reverse("sales:screen_edit", args=[ps.key, pobj.pk]) if pobj else ""}


# --------------------------------------------------------------------------- list

@login_required
def screen_list(request, key):
    s = _screen(key)
    if s.mode == "grid":
        return redirect("sales:screen_grid", key=key)
    q = request.GET.get("q", "").strip()
    parent = request.GET.get("parent", "").strip()
    qs = s.model.objects.all()
    if parent and s.parent:
        qs = qs.filter(**{s.parent[2]: parent})
    if q and s.search:
        cond = Q()
        for lk in s.search:
            cond |= Q(**{lk: q})
        qs = qs.filter(cond)
    if s.mode == "group":
        paths = list(dict.fromkeys(s.group_fields + [f for _, f in s.list_columns if isinstance(f, str)]))
        rows = (qs.values(*paths).annotate(first=Min("pk"), lines=Count("pk"), kg=Sum("no_of_kg"))
                .order_by(*(s.order or ["-first"])))
        page = Paginator(rows, 25).get_page(request.GET.get("page"))
        cols = [(lbl, f) for lbl, f in s.list_columns]
        page.object_list = [{"pk": r["first"], "cells": [r.get(f) if isinstance(f, str) else "" for _, f in cols]
                             + [r["lines"], r["kg"]]} for r in page.object_list]
        headers = [c[0] for c in cols] + ["Lines", "Total Kg"]
    else:
        qs = qs.order_by(*(s.order or ["-pk"]))
        page = Paginator(qs, 25).get_page(request.GET.get("page"))
        page.object_list = [{"pk": o.pk, "cells": [_cell(S.resolve(o, f)) for _, f in s.list_columns]} for o in page.object_list]
        headers = [c[0] for c in s.list_columns]
    return render(request, "sales/screen_list.html", {
        "s": s, "page": page, "q": q, "headers": headers, "parent": parent,
        "parent_info": _parent_info(s, parent_value=parent) if parent else None,
        "keep": urlencode({k: v for k, v in (("q", q), ("parent", parent)) if v})})


def _cell(v):
    from decimal import Decimal
    if isinstance(v, Decimal):
        return _show(v) if v == v.to_integral_value() else f"{v:,.2f}"
    return v


# --------------------------------------------------------------------------- master + details

def _child_errors(child, fs):
    errs = []
    for f in fs.forms:
        if not hasattr(f, "cleaned_data") or f.cleaned_data.get("DELETE") or not S.row_has_data(f):
            continue
        for r in child.required:
            if f.cleaned_data.get(r) in (None, ""):
                f.add_error(r, "Required")
                errs.append(r)
    return errs


@login_required
def screen_edit(request, key, pk=None):
    s = _screen(key)
    if s.mode == "group":
        return group_edit(request, key, pk)
    if s.mode != "master":
        raise Http404
    obj = get_object_or_404(s.model, pk=pk) if pk else None
    is_new = obj is None
    parent_value = request.GET.get("parent") or request.POST.get("_parent") or ""
    F = S.master_form_class(s)
    data = request.POST if request.method == "POST" else None
    form = F(data, instance=obj, initial=(s.initial(request) if (s.initial and is_new and data is None) else None))
    pvals = {c.prefix: (getattr(obj, c.parent_key) if obj else None) for c in s.children}
    sets = [(c, S.child_formset(c, data, pvals[c.prefix], new=is_new)) for c in s.children]

    if data is not None:
        ok = form.is_valid() & all([fs.is_valid() for _, fs in sets])
        if ok:
            bad = [e for c, fs in sets for e in _child_errors(c, fs)]
            if bad:
                ok = False
        if ok and s.clean:
            for e in s.clean(form, dict((c.prefix, fs) for c, fs in sets), obj) or []:
                form.add_error(None, e)
                ok = False
        if ok:
            warnings = s.warn(form, dict((c.prefix, fs) for c, fs in sets), obj) if s.warn else []
            obj = _save_master(s, form, sets, is_new, parent_value, request)
            for w in warnings or []:
                messages.warning(request, w)
            messages.success(request, f"{s.title}: saved{(' ' + _show(getattr(obj, s.key_field))) if s.key_field else ''}.")
            return redirect("sales:screen_edit", key=key, pk=obj.pk)

    blocks = []
    for c, fs in sets:
        rows = []
        for f in fs.forms:
            rows.append({"form": f, "drill": (reverse("sales:screen_edit", args=[c.drill, f.instance.pk])
                                              if c.drill and f.instance.pk else "")})
        blocks.append({"c": c, "fs": fs, "rows": rows, "labels": [fs.empty_form[n].label for n in c.fields],
                       "calc": [(k, v[0], v[1]) for k, v in c.calc.items()],
                       "foot": _foot(c.fields, c.calc, c.totals)})
    half = (len(s.fields) + s.columns - 1) // s.columns or 1
    names = [form[n] for n in s.fields]
    return render(request, "sales/screen_form.html", {
        "s": s, "form": form, "obj": obj, "blocks": blocks,
        "cols": [names[i:i + half] for i in range(0, len(names), half)],
        "readonly": [(lbl, fn(obj) if obj else "") for lbl, fn in s.readonly],
        "key_value": _show(getattr(obj, s.key_field)) if (obj and s.key_field) else "",
        "mcalc": [(k, v[0], v[1]) for k, v in s.calc.items()],
        "fill_fields": list(s.fill.keys()),
        "parent_value": parent_value, "parent_info": _parent_info(s, obj, parent_value)})


@transaction.atomic
def _save_master(s, form, sets, is_new, parent_value, request):
    old_keys = {}
    if not is_new:
        orig = s.model.objects.get(pk=form.instance.pk)
        old_keys = {c.prefix: getattr(orig, c.parent_key) for c, _ in sets}
    obj = form.save(commit=False)
    if is_new:
        if s.key_field and getattr(obj, s.key_field) in (None, ""):
            setattr(obj, s.key_field, s.new_key(obj) if s.new_key else S.next_number(s.model, s.key_field))
        for f, fn in s.numbers.items():
            if getattr(obj, f) in (None, ""):
                setattr(obj, f, fn(obj))
        if s.parent and parent_value:
            setattr(obj, s.parent[2], parent_value)
    for f, fn in s.store.items():
        setattr(obj, f, fn(obj))
    obj.save()
    for c, fs in sets:
        pv = getattr(obj, c.parent_key)
        old = old_keys.get(c.prefix)
        if old not in (None, "") and old != pv:      # master key renamed: keep the details with it
            c.model.objects.filter(**{c.link: old}).update(**{c.link: pv})
        for f in fs.forms:
            if not hasattr(f, "cleaned_data"):
                continue
            inst = f.instance
            if f.cleaned_data.get("DELETE") or (inst.pk and not S.row_has_data(f)):
                if inst.pk:
                    if c.on_delete:
                        c.on_delete(inst)
                    inst.delete()
                continue
            if not S.row_has_data(f) or (inst.pk and not f.has_changed() and not c.store):
                continue
            row = f.save(commit=False)
            setattr(row, c.link, pv)
            for k, v in c.defaults.items():
                if getattr(row, k) in (None, ""):
                    setattr(row, k, v)
            if c.auto_id and getattr(row, c.auto_id) in (None, ""):
                setattr(row, c.auto_id, S.next_number(c.model, c.auto_id))
            for k, fn in c.store.items():
                setattr(row, k, fn(row))
            row.save()
            if c.on_save:
                c.on_save(row)
    if s.after_save:
        s.after_save(obj, request, is_new)
    return obj


@login_required
@require_POST
def screen_delete(request, key, pk):
    s = _screen(key)
    _perm(request, s, "delete")
    obj = get_object_or_404(s.model, pk=pk)
    if s.mode == "group":
        rows = s.model.objects.filter(**{f: getattr(obj, f) for f in s.group_keys})
        n = rows.count()
        rows.delete()
        messages.success(request, f"{s.title}: {n} line(s) deleted.")
        return redirect("sales:screen_list", key=key)
    has = [c.title for c in s.children if c.model.objects.filter(**{c.link: getattr(obj, c.parent_key)}).exists()]
    if has and not s.delete_children:
        messages.error(request, "Cannot delete master record when matching detail records exist "
                                f"({', '.join(has)}). Delete the lines first and save.")
        return redirect("sales:screen_edit", key=key, pk=pk)
    with transaction.atomic():
        for c in s.children:
            rows = c.model.objects.filter(**{c.link: getattr(obj, c.parent_key)})
            if c.on_delete:
                for r in rows:
                    c.on_delete(r)
            rows.delete()
        if s.after_delete:
            s.after_delete(obj)
        parent = _parent_info(s, obj)
        obj.delete()
    messages.success(request, f"{s.title}: deleted.")
    if parent and parent["url"]:
        return redirect(parent["url"])
    return redirect("sales:screen_list", key=key)


@login_required
def screen_fill(request, key, field):
    """Value typed/picked in a master field -> values for other fields and empty detail lines (KEY-NEXT-ITEM)."""
    s = _screen(key)
    fn = s.fill.get(field)
    if not fn:
        raise Http404
    try:
        out = fn(request.GET.get("v", "").strip(), request) or {}
    except Exception as e:      # never break the screen on a lookup error
        out = {"error": str(e)}
    return JsonResponse(out, json_dumps_params={"default": str})


# --------------------------------------------------------------------------- grid (PI Audit, L/C Audit, PI Status)

def _grid_queryset(s, params):
    qs = s.model.objects.all()
    used = {}
    for name, label, lookup, kind in s.grid_filters:
        v = (params.get(name) or "").strip()
        if v:
            used[name] = v
            if kind == "search":
                cond = Q()
                for lk in lookup:
                    cond |= Q(**{lk: v})
                qs = qs.filter(cond)
            else:
                qs = qs.filter(**{lookup: v})
    return qs.order_by(*(s.order or ["-pk"])), used


@login_required
def screen_grid(request, key):
    s = _screen(key, "grid")
    if request.method == "POST":
        ids = [v for k, v in request.POST.items() if k.startswith("rows-") and k.endswith("-id") and v]
        fs = S.grid_formset(s, request.POST, s.model.objects.filter(pk__in=ids))
        if fs.is_valid():
            n = 0
            with transaction.atomic():
                for f in fs.forms:
                    if f.cleaned_data.get("DELETE") and f.instance.pk:
                        f.instance.delete(); n += 1
                    elif f.has_changed() and S.row_has_data(f):
                        f.save(); n += 1
            messages.success(request, f"{s.title}: {n} row(s) saved.")
            return redirect(f"{reverse('sales:screen_grid', args=[key])}?{request.POST.get('_query', '')}")
    else:
        fs = None
    qs, used = _grid_queryset(s, request.GET)
    page = Paginator(qs, 50).get_page(request.GET.get("page"))
    if fs is None:
        fs = S.grid_formset(s, None, s.model.objects.filter(pk__in=[o.pk for o in page.object_list]).order_by(*(s.order or ["-pk"])))
    rows = [{"form": f, "ro": [fn(f.instance) if f.instance.pk else "" for _, fn in s.grid_readonly]} for f in fs.forms]
    return render(request, "sales/screen_grid.html", {
        "s": s, "fs": fs, "rows": rows, "page": page, "used": used,
        "filters": [(n, l, k, request.GET.get(n, "")) for n, l, _, k in s.grid_filters],
        "ro_labels": [l for l, _ in s.grid_readonly], "labels": [fs.empty_form[n].label for n in s.fields],
        "query": urlencode(used), "keep": urlencode(used)})


# --------------------------------------------------------------------------- group (Challan Entry)

@login_required
def group_edit(request, key, pk=None):
    s = _screen(key, "group")
    first = get_object_or_404(s.model, pk=pk) if pk else None
    gkey = s.group_keys
    old = {f: getattr(first, f) for f in gkey} if first else None
    qs = s.model.objects.filter(**old).order_by("pk") if first else s.model.objects.none()
    data = request.POST if request.method == "POST" else None
    initial = {f: getattr(first, f) for f in s.group_fields} if first else dict(s.group_initial())
    if first:
        for f in s.group_fields:
            fld = s.model._meta.get_field(f)
            if fld.is_relation:
                initial[f] = getattr(first, fld.attname)
    if data is not None:
        ids = [v for k, v in data.items() if k.startswith("lines-") and k.endswith("-id") and v]
        qs = s.model.objects.filter(pk__in=ids).order_by("pk") if ids else qs
    header, lines = S.group_forms(s, data, initial, qs)
    if data is not None:
        ok = header.is_valid() & lines.is_valid()
        if ok:
            for f in lines.forms:
                if f.cleaned_data.get("DELETE") or not S.row_has_data(f):
                    continue
                for r in s.line_required:
                    if f.cleaned_data.get(r) in (None, ""):
                        f.add_error(r, "Required"); ok = False
            if not any(S.row_has_data(f) and not f.cleaned_data.get("DELETE") for f in lines.forms):
                header.add_error(None, "Enter at least one line."); ok = False
        if ok and s.clean:
            for e in s.clean(header, {"lines": lines}, first) or []:
                header.add_error(None, e); ok = False
        if ok:
            warnings = s.warn(header, {"lines": lines}, first) if s.warn else []
            first = _save_group(s, header, lines, old)
            for w in warnings or []:
                messages.warning(request, w)
            messages.success(request, f"{s.title}: saved.")
            return redirect("sales:screen_edit", key=key, pk=first.pk)
    return render(request, "sales/screen_group.html", {
        "s": s, "header": header, "lines": lines, "first": first,
        "hcols": _split([header[n] for n in s.group_fields], s.columns),
        "labels": [lines.empty_form[n].label for n in s.fields],
        "calc": [(k, v[0], v[1]) for k, v in s.line_calc.items()], "foot": _foot(s.fields, s.line_calc, s.line_totals),
        "rows": [{"form": f, "drill": ""} for f in lines.forms],
        "fill_fields": list(s.fill.keys()), "mcalc": []})


def _foot(fields, calc, totals):
    """Footer cells: the column name where a total is shown, '' elsewhere ([] = no total row)."""
    if not totals:
        return []
    return [n if n in totals else "" for n in list(fields) + list(calc.keys())]


def _split(items, n):
    half = (len(items) + n - 1) // n or 1
    return [items[i:i + half] for i in range(0, len(items), half)]


def _header_values(s, header):
    """Header values as model attribute -> value (FKs by their code column)."""
    vals = {}
    for f in s.group_fields:
        fld = s.model._meta.get_field(f)
        v = header.cleaned_data.get(f)
        if fld.is_relation:
            vals[fld.attname] = getattr(v, fld.target_field.attname) if hasattr(v, "_meta") else (v or None)
        else:
            vals[f] = "" if v is None and not fld.null else v
    return vals


@transaction.atomic
def _save_group(s, header, lines, old):
    vals = _header_values(s, header)
    first = None
    for f in lines.forms:
        inst = f.instance
        if f.cleaned_data.get("DELETE") or (inst.pk and not S.row_has_data(f)):
            if inst.pk:
                inst.delete()
            continue
        if not S.row_has_data(f):
            continue
        row = f.save(commit=False)
        for k, v in vals.items():
            setattr(row, k, v)
        for k, fn in s.line_store.items():
            setattr(row, k, fn(row))
        row.save()
        first = first or row
    if old:                                   # header changed: move the untouched lines of the group too
        s.model.objects.filter(**old).update(**vals)
    attn = {s.model._meta.get_field(f).attname for f in s.group_keys}
    return s.model.objects.filter(**{k: v for k, v in vals.items() if k in attn}).order_by("pk").first() or first
