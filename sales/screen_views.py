"""Views that serve every Screen of sales/screen_defs.py (see sales/screens.py)."""
from urllib.parse import urlencode

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.core.exceptions import PermissionDenied
from django.core.paginator import Paginator
from django.db import IntegrityError, transaction
from django.db.models.deletion import ProtectedError
from django.db.models import Count, Min, Q, Sum
from django.http import Http404, JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.views.decorators.http import require_POST

from . import master_defs, screen_defs  # noqa: F401  (register the screens)
from factory import screen_defs as _factory_screens  # noqa: F401,E402
from procurement import screen_defs as _procurement_screens  # noqa: F401,E402
from django.apps import apps as _apps  # noqa: E402
if _apps.is_installed("hrm"):          # HRM forms / lists (hrm in INSTALLED_APPS)
    from hrm import screen_defs as _hrm_screens  # noqa: F401,E402
from masterdata import screen_defs as _masterdata_screens  # noqa: F401,E402  (last: single master forms)
from . import screens as S


def _screen(key, mode=None):
    s = S.get(key)
    if not s or (mode and s.mode != mode):
        raise Http404("Unknown screen")
    return s


def _tpl(s, name):
    """HRM screens have their own look (hrm/templates/hrm/screen_*.html)."""
    return f"hrm/{name}" if s.model._meta.app_label == "hrm" else f"sales/{name}"


def _show(v):
    """12.0000 -> 12 for numeric keys."""
    from decimal import Decimal
    if isinstance(v, Decimal) and v == v.to_integral_value():
        return str(int(v))
    return "" if v is None else str(v)


def _own_emp(request, s):
    """an employee's own login (not Staff / Superuser) with only View on this HRM screen: (field, his emp_id);
    he sees and picks only himself. None = no limit (admin, HR, Add / Edit on the screen, not an HRM screen)."""
    user = request.user
    if user.is_superuser or user.is_staff or s.model._meta.app_label != "hrm":
        return None
    fields = {f.name for f in s.model._meta.get_fields()}
    field = next((f for f in ("emp_id", "emp_code_code") if f in fields), None)
    from core import rights
    key = rights.key_for("screen_list", [], {"key": s.key})
    if key and (rights.allowed(user, key, "edit") or rights.allowed(user, key, "add")):
        return None
    try:
        from hrm import leave as L
        if L.is_hr(user):
            return None
        me = L.employee_of(user)
    except Exception:
        me = None
    return (field, me.emp_id if me is not None else -1)


def _qs(request, s):
    """records of the screen this user may see (see _own_emp)"""
    qs = s.queryset()
    own = _own_emp(request, s)
    if own is None or own[0] is None:
        return qs
    return qs.filter(**{own[0]: own[1]})


def _scoped(view):
    """sets S.OWN_EMP for the request, so the employee lists of the form offer only the employee himself"""
    import functools

    @functools.wraps(view)
    def wrap(request, key, *args, **kwargs):
        s = S.get(key)
        own = _own_emp(request, s) if s is not None and request.user.is_authenticated else None
        token = S.OWN_EMP.set(own[1] if own is not None else None)
        try:
            return view(request, key, *args, **kwargs)
        finally:
            S.OWN_EMP.reset(token)
    return wrap


def _perm(request, s, action):
    """rights checking on (core/rights.py): the role right of this screen; off: the Django model permission"""
    from core import rights
    if rights.checking(request.user):
        rights.need(request.user, f"screen:{s.key}", {"change": "edit"}.get(action, action))
    elif not request.user.has_perm(f"{s.model._meta.app_label}.{action}_{s.model._meta.model_name}"):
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
@_scoped
def screen_list(request, key):
    s = _screen(key)
    if s.mode == "grid":
        return redirect("sales:screen_grid", key=key)
    q = request.GET.get("q", "").strip()
    parent = request.GET.get("parent", "").strip()
    if s.blank_open and not q and not parent and "find" not in request.GET and s.menu_new:
        return redirect("sales:screen_new", key=key)          # entry screen: the menu opens an empty form
    qs = _qs(request, s)
    show_all = bool(request.GET.get("all"))
    if s.blank_open and not q and not parent and not show_all:
        qs = qs.none()                                         # saved records only after a search (or "Show all")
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
        emp_cols = {f for _, f in s.list_columns if isinstance(f, str) and s.lov.get(f) == "hrm_emp"}
        names = {}
        if emp_cols:                     # employee columns: "Name (Employee ID)" as in the form, not the number
            ids = {S.resolve(o, f) for o in page.object_list for f in emp_cols} - {None, ""}
            if ids:
                names = {str(v): lbl for v, lbl in S.LOVS["hrm_emp"]() if v in {str(int(i)) for i in ids
                                                                                    if str(i).replace(".", "").isdigit()}}
        page.object_list = [{"pk": o.pk, "cells": [
            names.get(str(int(S.resolve(o, f))) if str(S.resolve(o, f) or "").replace(".", "").isdigit() else "",
                      None) or _cell(S.resolve(o, f)) if f in emp_cols else _cell(S.resolve(o, f))
            for _, f in s.list_columns]} for o in page.object_list]
        headers = [c[0] for c in s.list_columns]
    return render(request, _tpl(s, "screen_list.html"), {
        "s": s, "page": page, "q": q, "headers": headers, "parent": parent, "show_all": show_all,
        "parent_info": _parent_info(s, parent_value=parent) if parent else None,
        "keep": urlencode({k: v for k, v in (("q", q), ("parent", parent), ("all", "1" if show_all else "")) if v})})


def _cell(v):
    from decimal import Decimal
    if isinstance(v, Decimal):
        return _show(v) if v == v.to_integral_value() else f"{v:,.2f}"
    return v


# --------------------------------------------------------------------------- master + details

def _child_errors(child, fs):
    errs = []
    if child.readonly:
        return errs
    for f in fs.forms:
        if not hasattr(f, "cleaned_data") or f.cleaned_data.get("DELETE") or not S.row_has_data(f):
            continue
        for r in child.required:
            if f.cleaned_data.get(r) in (None, ""):
                f.add_error(r, "Required")
                errs.append(r)
    return errs


@login_required
@_scoped
def screen_edit(request, key, pk=None):
    s = _screen(key)
    if s.mode == "group":
        return group_edit(request, key, pk)
    if s.mode != "master":
        raise Http404
    obj = get_object_or_404(_qs(request, s), pk=pk) if pk else None
    is_new = obj is None
    if is_new and not s.menu_new and s.mode == "master":       # e.g. approval screens: only existing records
        messages.info(request, f"{s.title}: pick a record from the list.")
        return redirect("sales:screen_list", key=key)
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
            shown = s.badge or s.key_field
            messages.success(request, f"{s.title}: saved{(' ' + _show(getattr(obj, shown))) if shown else ''}.")
            return redirect("sales:screen_edit", key=key, pk=obj.pk)

    blocks = _blocks(sets)                   # hidden line fields (Oracle items not on a canvas) get no column
    if s.model._meta.app_label == "hrm":
        return render(request, "hrm/screen_form.html", {
            "s": s, "form": form, "obj": obj, "blocks": blocks,
            "panels": _hrm_sections(s, form), "icon": _screen_icon(s), "filled": _filled(s, obj),
            "heading": (s.heading(obj) if s.heading else str(obj)) if obj else "",
            "readonly": [(lbl, fn(obj) if obj else "") for lbl, fn in s.readonly],
            "key_value": _show(getattr(obj, s.badge or s.key_field)) if (obj and (s.badge or s.key_field)) else "",
            "badge_label": s.badge_label or s.key_label, "show_key": bool(s.key_field and not s.key_hidden),
            "mcalc": [(k, v[0], v[1]) for k, v in s.calc.items()],
            "fill_fields": list(s.fill.keys()),
            "has_errors": bool(form.errors) or any(fs.total_error_count() for _, fs in sets),
            "parent_value": parent_value, "parent_info": _parent_info(s, obj, parent_value)})
    if s.layout:
        return render(request, "sales/screen_modern.html", {
            "s": s, "form": form, "obj": obj, "blocks": _blocks(sets),
            "sections": _modern_sections(s, form),
            "key_value": _show(getattr(obj, s.badge or s.key_field)) if (obj and (s.badge or s.key_field)) else "",
        "badge_label": s.badge_label or s.key_label, "show_key": bool(s.key_field and not s.key_hidden),
            "summary": s.summary(obj) if (obj and s.summary) else [],
            "heading": (s.heading(obj) if s.heading else str(obj)) if obj else "",
            "fill_fields": list(s.fill.keys()), "mcalc": [],
            "parent_value": parent_value, "parent_info": _parent_info(s, obj, parent_value)})
    return render(request, "sales/screen_form.html", {
        "s": s, "form": form, "obj": obj, "blocks": blocks,
        "fields": _grid_fields(form, s.fields), "icon": _screen_icon(s),
        "readonly": [(lbl, fn(obj) if obj else "") for lbl, fn in s.readonly],
        "key_value": _show(getattr(obj, s.badge or s.key_field)) if (obj and (s.badge or s.key_field)) else "",
        "badge_label": s.badge_label or s.key_label, "show_key": bool(s.key_field and not s.key_hidden),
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
    for f, v in s.base_filter.items():
        if "__" not in f:                      # e.g. tran_type__in lists records, the form's store sets the type
            setattr(obj, f, v)
    for f, fn in s.store.items():
        setattr(obj, f, fn(obj))
    obj.save()
    for c, fs in sets:
        if c.readonly:
            continue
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
@_scoped
def screen_action(request, key, pk, name):
    """A button of a saved record (the Oracle WHEN-BUTTON-PRESSED triggers that change data)."""
    s = _screen(key)
    _perm(request, s, "change")
    obj = get_object_or_404(_qs(request, s), pk=pk)
    act = next((a for a in s.actions if a[0] == name), None)
    if not act:
        raise Http404
    try:
        with transaction.atomic():
            msg = act[4](obj, request)
        messages.success(request, msg or f"{act[1]}: done.")
    except ValueError as e:
        messages.error(request, str(e))
    return redirect("sales:screen_edit", key=key, pk=pk)


@login_required
@require_POST
@_scoped
def screen_delete(request, key, pk):
    s = _screen(key)
    _perm(request, s, "delete")
    obj = get_object_or_404(_qs(request, s), pk=pk)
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
    try:
        with transaction.atomic():
            _delete_master(s, obj)
    except (ProtectedError, IntegrityError):
        messages.error(request, f"{s.title}: cannot delete, this record is used in other records.")
        return redirect("sales:screen_edit", key=key, pk=pk)
    parent = _parent_info(s, obj)
    messages.success(request, f"{s.title}: deleted.")
    if parent and parent["url"]:
        return redirect(parent["url"])
    return redirect("sales:screen_list", key=key)


def _delete_master(s, obj):
    for c in s.children:
        rows = c.model.objects.filter(**{c.link: getattr(obj, c.parent_key)})
        if c.on_delete:
            for r in rows:
                c.on_delete(r)
        rows.delete()
    if s.after_delete:
        s.after_delete(obj)
    obj.delete()


@login_required
@_scoped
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

def _grid_queryset(s, params, request=None):
    qs = _qs(request, s) if request is not None else s.queryset()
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
@_scoped
def screen_grid(request, key):
    s = _screen(key, "grid")
    if request.method == "POST":
        ids = [v for k, v in request.POST.items() if k.startswith("rows-") and k.endswith("-id") and v]
        fs = S.grid_formset(s, request.POST, _qs(request, s).filter(pk__in=ids))
        ok = fs.is_valid()
        if ok:
            for f in fs.forms:                       # required columns of rows that have data
                if f.cleaned_data.get("DELETE") or not S.row_has_data(f):
                    continue
                for r in s.required:
                    if f.cleaned_data.get(r) in (None, ""):
                        f.add_error(r, "Required"); ok = False
        if ok:                                       # user rights per row (core/rights.py)
            from core import rights
            rk = f"screen:{s.key}"
            for f in fs.forms:
                if f.cleaned_data.get("DELETE") and f.instance.pk:
                    act = "delete"
                elif not f.instance.pk and S.row_has_data(f):
                    act = "add"
                elif f.instance.pk and f.has_changed():
                    act = "edit"
                else:
                    continue
                if not rights.allowed(request.user, rk, act):
                    messages.error(request, f"You have no right to {act} rows on {s.title}."); ok = False
                    break
        if ok and s.clean:                           # the form's own checks (duplicates ...)
            for e in s.clean(None, {"rows": fs}, None) or []:
                messages.error(request, e); ok = False
        if ok:
            n, blocked = 0, []
            try:
                with transaction.atomic():
                    for f in fs.forms:
                        if f.cleaned_data.get("DELETE") and f.instance.pk:
                            try:
                                with transaction.atomic():
                                    if s.after_delete:          # POST-DELETE of the Oracle block
                                        s.after_delete(f.instance)
                                    f.instance.delete(); n += 1
                            except (ProtectedError, IntegrityError):
                                blocked.append(str(f.instance))
                        elif f.has_changed() and S.row_has_data(f):
                            row = f.save(commit=False)
                            if not row.pk:               # PRE-INSERT: generated codes
                                for fld, v in s.base_filter.items():
                                    if "__" not in fld:
                                        setattr(row, fld, v)
                                for fld, fn in s.numbers.items():
                                    if getattr(row, fld) in (None, ""):
                                        setattr(row, fld, fn(row))
                            for fld, fn in s.store.items():
                                setattr(row, fld, fn(row))
                            row.save(); n += 1
                            if s.after_save:                 # POST-INSERT / POST-UPDATE of the Oracle block
                                s.after_save(row, request, False)
            except IntegrityError as e:
                messages.error(request, f"Not saved: {str(e).splitlines()[0]}")
                return redirect(f"{reverse('sales:screen_grid', args=[key])}?{request.POST.get('_query', '')}")
            if blocked:
                messages.error(request, "Cannot delete (used in other records): " + ", ".join(blocked[:10]))
            messages.success(request, f"{s.title}: {n} row(s) saved.")
            return redirect(f"{reverse('sales:screen_grid', args=[key])}?{request.POST.get('_query', '')}")
    else:
        fs = None
    qs, used = _grid_queryset(s, request.GET, request)
    if s.blank_open and request.GET.get("saved") and not used:
        used = {"saved": "1"}                          # "Show saved" with no search value: all saved rows
    blank = s.blank_open and not used               # entry screen: only empty rows until a search is made
    if blank:
        qs = qs.none()
    page = Paginator(qs, 50).get_page(request.GET.get("page"))
    if fs is None:
        fs = S.grid_formset(s, None, s.model.objects.filter(pk__in=[o.pk for o in page.object_list]).order_by(*(s.order or ["-pk"])))
    rows = [{"form": f, "ro": [fn(f.instance) if f.instance.pk else "" for _, fn in s.grid_readonly]} for f in fs.forms]
    return render(request, _tpl(s, "screen_grid.html"), {
        "s": s, "fs": fs, "rows": rows, "page": page, "used": used, "blank": blank,
        "filters": [(n, l, k, request.GET.get(n, ""),
                     S.lov_choices(k[4:]) if k.startswith("lov:") else None) for n, l, _, k in s.grid_filters],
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
        "fields": _grid_fields(header, s.group_fields), "icon": _screen_icon(s),
        "labels": [lines.empty_form[n].label for n in s.fields],
        "calc": [(k, v[0], v[1]) for k, v in s.line_calc.items()], "foot": _foot(s.fields, s.line_calc, s.line_totals),
        "rows": [{"form": f, "drill": ""} for f in lines.forms],
        "fill_fields": list(s.fill.keys()), "mcalc": []})


ICONS = [("email", "fas fa-envelope"), ("phone", "fas fa-phone"), ("tel", "fas fa-phone"), ("fax", "fas fa-fax"),
         ("addr", "fas fa-map-marker-alt"), ("swift", "fas fa-globe"), ("person", "fas fa-user"), ("preson", "fas fa-user"),
         ("empname", "fas fa-user-tie"), ("bank", "fas fa-university"), ("hs_code", "fas fa-barcode")]


SCREEN_ICONS = {"challan": "fas fa-truck", "challan_bill": "fas fa-receipt", "bill": "fas fa-file-invoice",
                "exchange": "fas fa-exchange-alt", "buyer_docs": "fas fa-file-export", "bank_docs": "fas fa-university",
                "realised": "fas fa-hand-holding-usd", "pi_audit": "fas fa-clipboard-check", "lc_audit": "fas fa-clipboard-check",
                "pi_status": "fas fa-toggle-on", "prod_day": "fas fa-industry"}


def _screen_icon(s):
    return s.icon or SCREEN_ICONS.get(s.key) or "fas fa-cogs"


def _grid_fields(form, names):
    """Fields for the compact grid: 4 per row; long text takes half a row."""
    out = []
    for n in names:
        bf = form[n]
        w = bf.field.widget
        wide = w.__class__.__name__ == "Textarea" or any(k in n for k in ("remark", "comment", "addr", "note", "descr"))
        if w.__class__.__name__ == "Textarea":
            w.attrs["rows"] = 1
        out.append({"bf": bf, "width": 6 if wide else 3, "icon": _icon_for(n)})
    return out


def _icon_for(name):
    for k, icon in ICONS:
        if k in name:
            return icon
    return ""


def _hrm_sections(s, form):
    """HRM layout: master fields in panels.
    s.sections items: (title, [fields]) or {"title", "fields" | "tabs": [(title, [fields])], "cols": 1|2, "side": bool}.
    Fields not named go to a 'Details' panel. Each field: label on the left, input on the right (compact rows)."""
    specs = [sec if isinstance(sec, dict) else {"title": sec[0], "fields": sec[1]} for sec in s.sections]
    named = {f for sp in specs for f in (sp.get("fields") or []) + [x for _, fs in sp.get("tabs", []) for x in fs]}
    rest = [f for f in s.fields if f not in named and f in form.fields]
    if rest:
        specs.append({"title": "Details" if specs else s.title, "fields": rest})

    def items(names):
        out = []
        for n in names:
            if n not in form.fields:
                continue
            bf = form[n]
            w = bf.field.widget
            wide = w.__class__.__name__ == "Textarea" or any(k in n for k in ("remark", "comment", "addr", "_add", "note", "descr"))
            if w.__class__.__name__ == "Textarea":
                w.attrs["rows"] = 2
            out.append({"bf": bf, "wide": wide})
        return out

    panels = []
    for i, sp in enumerate(specs):
        pid = f"sec-{i + 1}"
        if sp.get("tabs"):
            tabs = [{"id": f"{pid}-{j + 1}", "title": tt, "fields": items(fs),
                     "errors": any(form[n].errors for n in fs if n in form.fields)} for j, (tt, fs) in enumerate(sp["tabs"])]
            tabs = [tb for tb in tabs if tb["fields"]]
            if not tabs:
                continue
            panels.append({"id": pid, "title": sp["title"], "tabs": tabs, "cols": sp.get("cols", 2),
                           "side": sp.get("side", False), "errors": any(tb["errors"] for tb in tabs)})
        else:
            fl = items(sp.get("fields") or [])
            if fl:
                panels.append({"id": pid, "title": sp["title"], "fields": fl, "cols": sp.get("cols", 1 if sp.get("side") else 2),
                               "side": sp.get("side", False), "errors": any(f["bf"].errors for f in fl)})
    return panels


def _filled(s, obj):
    """share of the master fields with a value (the 'profile completeness' bar)"""
    if not obj or not s.fields:
        return 0
    n = sum(1 for f in s.fields if getattr(obj, s.model._meta.get_field(f).attname, None) not in (None, ""))
    return round(100 * n / len(s.fields))


def _modern_sections(s, form):
    out = []
    for sec in s.layout:
        fields = []
        for item in sec["fields"]:
            name, width = (item, 6) if isinstance(item, str) else item
            bf = form[name]
            if bf.field.widget.__class__.__name__ == "Textarea":
                bf.field.widget.attrs["rows"] = 2
            fields.append({"bf": bf, "width": width, "icon": _icon_for(name),
                           "select": bf.field.widget.__class__.__name__ == "Select"})
        out.append({**sec, "fields": fields})
    return out


def _blocks(sets):
    blocks = []
    for c, fs in sets:
        rows = [{"form": f, "drill": (reverse("sales:screen_edit", args=[c.drill, f.instance.pk])
                                      if c.drill and f.instance.pk else "")} for f in fs.forms]
        shown = [n for n in c.fields if n not in c.hide]
        blocks.append({"c": c, "fs": fs, "rows": rows, "labels": [fs.empty_form[n].label for n in shown],
                       "calc": [(k, v[0], v[1]) for k, v in c.calc.items()],
                       "foot": _foot(shown, c.calc, [t for t in c.totals if t not in c.hide])})
    return blocks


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
