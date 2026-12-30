"""Report pages: parameter form -> Show (on screen) / Print / Excel (CSV)."""
import csv
import datetime as dt
import re

from django.contrib.auth.decorators import login_required
from django.db import DatabaseError
from django.http import Http404, HttpResponse
from django.shortcuts import render
from django.utils.html import conditional_escape
from django.utils.safestring import mark_safe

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
            s["formatted"] = _formatted(s, SCREEN_ROWS if action == "run" else None)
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
    if key.startswith("f_hr_"):
        ctx.update(_hrm_layout(ctx["fields"], variant, values if action else {}, request, sections))
    if action == "csv" and sections is not None:
        return _csv(rep, variant, sections, params_text)
    if action == "print" and sections is not None:
        ctx["company"] = _company(values, variant)
        ctx["landscape"] = any(len(s["columns"]) > 8 for s in sections)
        return render(request, "sales/report_print.html", ctx)
    return render(request, "sales/report_page_hrm.html" if key.startswith("f_hr_") else "sales/report_page.html", ctx)


PERIOD_LOVS = {"hrm_dd": "day", "hrm_mm": "month", "hrm_yyyy": "year"}
ALL_TEXT = {"hrm_unit": "All units", "hrm_dept": "All departments", "hrm_section": "All sections", "hrm_line": "All lines",
            "hrm_desig": "All designations", "hrm_emp": "All employees", "hrm_fiscal": "All fiscal years",
            "hrm_active": "Active and inactive", "hrm_leave_rule": "All leaves", "hrm_bonus_rule": "All bonuses",
            "hrm_recruit": "All types", "hrm_destination": "All destinations", "hrm_yn": "All"}
MAIN_LOVS = ("hrm_unit", "hrm_dept", "hrm_section", "hrm_line", "hrm_emp")


def _hrm_layout(fields, variant, values, request, sections):
    """HRM report page (toolbar layout): period boxes, the main filters, more filters, chips, status counts"""
    from urllib.parse import urlencode
    period, main, more = [], [], []
    for f in fields:
        f = dict(f)
        f["kind"] = PERIOD_LOVS.get(f.get("lov"))
        f["all_text"] = ALL_TEXT.get(f.get("lov"), "All")
        f["set"] = f.get("optional") and f.get("value") not in (None, "")
        if f["kind"]:
            period.append(f)
        elif f.get("lov") in MAIN_LOVS and len(main) < 5:
            main.append(f)
        else:
            more.append(f)
    if len(main) < 5:                                    # fill the row with the next filters
        while more and len(main) < 5 and more[0].get("options"):
            main.append(more.pop(0))
    # month / year pairs that the "This month / Last month" buttons set (and their from / to days)
    month = next((f["name"] for f in period if f["kind"] == "month"), "")
    year = next((f["name"] for f in period if f["kind"] == "year"), "")
    days = [f["name"] for f in period if f["kind"] == "day"]
    chips = []
    if values:
        base = {k: v for k, v in request.GET.items() if k not in ("print", "csv")}
        for f in fields:
            v = values.get(f["name"])
            if f.get("optional") and v not in (None, ""):
                q = dict(base)
                q.pop(f["name"], None)
                q["run"] = "1"
                chips.append((f["label"], _param_text(f, v), "?" + urlencode(q)))
    counts = []
    if sections:
        s = sections[0]
        names = [c["name"] for c in s["columns"]]
        for col in ("status", "att_status", "day_status"):
            if col in names:
                i = names.index(col)
                tally = {}
                for r in s["rows"]:
                    k = (str(r[i]).strip() if r[i] not in (None, "") else "") or "-"
                    tally[k] = tally.get(k, 0) + 1
                counts = sorted(tally.items(), key=lambda kv: -kv[1])[:6]
                break
    period_text = ""
    if values and month and year and values.get(month) and values.get(year):
        import calendar
        try:
            period_text = f"{calendar.month_name[int(values[month])]} {values[year]}"
        except (ValueError, IndexError):
            period_text = ""
    return {"period": period, "main": main, "more": more, "chips": chips, "status_counts": counts,
            "month_field": month, "year_field": year, "day_fields": days, "period_text": period_text,
            "month_fields": [f["name"] for f in period if f["kind"] == "month"],
            "year_fields": [f["name"] for f in period if f["kind"] == "year"],
            "more_open": any(f["set"] for f in more) or bool(request.GET.get("group"))}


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


SCREEN_ROWS = 3000          # rows drawn on the page; Print and Excel give all rows


class Rows(list):
    """Display rows [(text, is_num)]; .html is the <tr> markup made in Python (much faster than a template loop)."""
    @property
    def html(self):
        out = []
        for r in self:
            out.append("<tr>" + "".join(('<td class="r">' if num else "<td>") + conditional_escape(v) + "</td>"
                                        for v, num in r) + "</tr>")
        return mark_safe("\n".join(out))


def _formatted(s, limit=None):
    """Rows as display strings (+ right align flag) so the templates stay simple."""
    def line(r):
        return [(R.fmt(v, c["type"], c["name"]), c["num"]) for v, c in zip(r, s["columns"])]
    rows = s["rows"] if not limit else s["rows"][:limit]
    out = {"rows": Rows(line(r) for r in rows),
           "cut": len(s["rows"]) if limit and len(s["rows"]) > limit else 0, "limit": limit,
           "totals": [(R.fmt(t, "numeric", c["name"]) if t is not None else "", True) for t, c in zip(s["totals"], s["columns"])]}
    if s.get("groups"):
        out["groups"] = [(h, Rows(line(r) for r in g["rows"]),
                          [(R.fmt(t, "numeric", c["name"]) if t is not None else "", True) for t, c in zip(g["totals"], g["columns"])],
                          g["has_totals"]) for h, g in s["groups"]]
    if s.get("grouped"):
        out["grouped"] = [(R.fmt(g["key"], None, ""), Rows(line(r) for r in g["rows"]),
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
