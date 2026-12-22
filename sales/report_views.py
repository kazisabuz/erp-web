"""Report pages: parameter form -> Show (on screen) / Print / Excel (CSV)."""
import csv
import datetime as dt
import re

from django.contrib.auth.decorators import login_required
from django.db import DatabaseError
from django.http import Http404, HttpResponse
from django.shortcuts import render

from core.models import CompanyInfo, Employee

from . import reports as R
from .screens import lov_choices
from factory import screen_defs as _factory_lovs  # noqa: F401,E402  (factory lists of values)
from procurement import screen_defs as _procurement_lovs  # noqa: F401,E402
from django.apps import apps as _apps  # noqa: E402
if _apps.is_installed("hrm"):          # HRM forms / lists (hrm in INSTALLED_APPS)
    from hrm import screen_defs as _hrm_lovs  # noqa: F401,E402
from masterdata import screen_defs as _masterdata_lovs  # noqa: F401,E402


def _company(values, variant):
    """COMPANY_INFO of the company chosen in the parameters, else the first company."""
    for p in variant["params"]:
        if p.get("lov") == "company" and values.get(p["name"]):
            c = CompanyInfo.objects.filter(comp_sort__iexact=values[p["name"]]).first()
            if c:
                return c
    return CompanyInfo.objects.first()


def _options(p):
    if p.get("lov") == "employee_name":
        names = sorted({(e or "").strip() for e in Employee.objects.values_list("emp_name", flat=True) if e})
        return [("", "")] + [(n, n) for n in names]
    if p.get("lov"):
        try:
            return lov_choices(p["lov"])
        except KeyError:
            return None
    return None


def _fields(variant, data, submitted):
    out = []
    for p in variant["params"]:
        v = data.get(p["name"]) if submitted else None
        if v is None:
            d = R.default_value(p)
            v = d.isoformat() if isinstance(d, dt.date) else d
        out.append({**p, "value": v, "options": _options(p),
                    "required": p["type"] == "date",
                    "hint": "leave empty for all" if p.get("optional") else ""})
    return out


@login_required
def report_page(request, key):
    rep = R.get(key)
    if not rep:
        raise Http404("Unknown report")
    try:
        vi = max(0, min(int(request.GET.get("v", 0)), len(rep["variants"]) - 1))
    except ValueError:
        vi = 0
    variant = rep["variants"][vi]
    action = "print" if "print" in request.GET else "csv" if "csv" in request.GET else \
        "run" if "run" in request.GET else None
    values, errors, sections, error = {}, [], None, ""
    if action:
        values, errors = R.clean_params(variant, request.GET)
        for p in variant["params"]:
            if p["type"] == "date" and values.get(p["name"]) is None and not any(e.startswith(p["label"]) for e in errors):
                errors.append(f"{p['label']}: required")
        if not errors:
            try:
                sections = R.run(variant, values)
            except DatabaseError as e:
                error = str(e).splitlines()[0]
                if 'schema "rpt" does not exist' in error or "function rpt." in error:
                    error = ("The report functions are not installed in the database. In D:\\erp run: "
                             "python manage.py install_report_sql  (or python manage.py migrate), then try again.")
    unavailable = [s for s in variant["sections"] if not s.get("ok")]
    group_col = request.GET.get("group", "")
    if not key.startswith("f_hr_"):                # HRM keeps its own code columns (no head office names)
        group_col = R.shown_column(group_col)
    if sections:
        for s in sections:
            names = [c["name"] for c in s["columns"]]
            s["grouped"] = R.group_rows(s, names.index(group_col)) if group_col in names and not s.get("groups") else None
            s["formatted"] = _formatted(s)
    stats = []
    if sections:
        main = sections[0]
        stats.append(("Rows", f"{sum(len(x['rows']) for x in sections):,}"))
        for c, (v, _) in zip(main["columns"], main["formatted"]["totals"]):
            if c["sum"] and v:
                stats.append((c["label"], v))
        stats = stats[:6]
    params_text = [(p["label"], _param_text(p, values.get(p["name"]))) for p in variant["params"]] if action else []
    ctx = {"rep": rep, "variant": variant, "vi": vi, "fields": _fields(variant, request.GET, bool(action)),
           "sections": sections, "errors": errors, "error": error, "unavailable": unavailable,
           "group_col": group_col, "group_label": R.label(group_col) if group_col else "", "params_text": params_text, "query": request.GET.urlencode(),
           "group_options": _group_options(variant), "now": dt.datetime.now(), "stats": stats}
    if action == "csv" and sections is not None:
        return _csv(rep, variant, sections, params_text)
    if action == "print" and sections is not None:
        ctx["company"] = _company(values, variant)
        ctx["landscape"] = any(len(s["columns"]) > 8 for s in sections)
        return render(request, "sales/report_print.html", ctx)
    return render(request, "sales/report_page.html", ctx)


def _param_text(p, value):
    """Parameter as shown on the page / print / Excel: names instead of codes (Buyer: Abir Fashions.)."""
    if value in (None, ""):
        return "All"
    if p.get("lov"):
        for v, lbl in (_options(p) or []):
            if str(v) == str(value) and lbl:
                return re.sub(r"\s*\(" + re.escape(str(v)) + r"\)\s*$", "", str(lbl)) or str(lbl)
    return R.fmt(value, p["type"])


def _group_options(variant):
    cols = []
    for s in variant["sections"]:
        if s.get("ok") and not s.get("header"):
            for c, t in s["columns"]:
                shown = c if s["func"].startswith("f_hr_") else R.shown_column(c)
                if (t in ("text", "date") or shown != c) and shown not in cols:
                    cols.append(shown)
    return [(c, R.label(c)) for c in cols]


def _formatted(s):
    """Rows as display strings (+ right align flag) so the templates stay simple."""
    def line(r):
        return [(R.fmt(v, c["type"], c["name"]), c["num"]) for v, c in zip(r, s["columns"])]
    out = {"rows": [line(r) for r in s["rows"]],
           "totals": [(R.fmt(t, "numeric", c["name"]) if t is not None else "", True) for t, c in zip(s["totals"], s["columns"])]}
    if s.get("groups"):
        out["groups"] = [(h, [line(r) for r in g["rows"]],
                          [(R.fmt(t, "numeric", c["name"]) if t is not None else "", True) for t, c in zip(g["totals"], g["columns"])],
                          g["has_totals"]) for h, g in s["groups"]]
    if s.get("grouped"):
        out["grouped"] = [(R.fmt(g["key"], None, ""), [line(r) for r in g["rows"]],
                           [(R.fmt(t, "numeric", c["name"]) if t is not None else "", True) for t, c in zip(g["totals"], s["columns"])])
                          for g in s["grouped"]]
    return out


def _csv(rep, variant, sections, params_text):
    resp = HttpResponse(content_type="text/csv; charset=utf-8")
    name = "".join(ch if ch.isalnum() else "_" for ch in rep["label"]).strip("_")
    resp["Content-Disposition"] = f'attachment; filename="{name}_{dt.date.today():%Y%m%d}.csv"'
    resp.write("\ufeff")                      # Excel opens UTF-8 correctly
    w = csv.writer(resp)
    w.writerow([rep["label"]])
    for lbl, v in params_text:
        w.writerow([lbl, v])
    for i, s in enumerate(sections, 1):
        w.writerow([])
        if len(sections) > 1:
            w.writerow([f"Part {i}"])
        w.writerow([c["label"] for c in s["columns"]])
        for r in s["rows"]:
            w.writerow(["" if v is None else (v.strftime("%d-%m-%Y") if isinstance(v, (dt.date, dt.datetime)) else v) for v in r])
        if s["has_totals"]:
            w.writerow(["Total" if t is None and k == 0 else ("" if t is None else t) for k, t in enumerate(s["totals"])])
    return resp
