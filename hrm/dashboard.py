"""Employee self-service dashboard (HRM > My Dashboard): what an employee sees after logging in.

Panels: profile, internal vacancies (ADVETISEMENT_MST), performance (EVALUA_MST / EVALUA_DTL), my payslip
(SALARY_SHEET), absences (leave balance, apply for today / tomorrow / dates, next and previous leave, who is on
leave today), my workflow items (leave applications waiting for me) and the assessment summary.
An employee sees only himself; HR may open another employee's dashboard with ?emp=<emp_id>.
"""
import datetime as dt
from decimal import Decimal

from django.contrib.auth.decorators import login_required
from django.db import connection, transaction
from django.http import Http404, HttpResponse
from django.shortcuts import render
from django.urls import reverse

from . import leave as L
from . import models as H
from . import screen_defs as D
from sales.screens import lov_choices

MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October",
          "November", "December"]


def _d(v):
    return Decimal(str(v)) if v not in (None, "") else Decimal(0)


def _who(request):
    """(employee shown, the user's own employee, is HR)"""
    me, hr = L.employee_of(request.user), L.is_hr(request.user)
    emp = me
    if hr and request.GET.get("emp"):
        emp = D._emp(request.GET.get("emp")) or me
    return emp, me, hr


# ------------------------------------------------------------------ panels

def _profile(emp, user):
    desig = H.HrmDesig.objects.filter(desig_code=emp.curr_desig_code or emp.desig_code).first()
    place = D._udsl_names().get(emp.curr_unit_dept_sec_line_id or emp.unit_dept_sec_line_id, "")
    join = emp.join_date
    service = ""
    if join:
        t = dt.date.today()
        m = (t.year - join.year) * 12 + t.month - join.month - (1 if t.day < join.day else 0)
        service = f"{m // 12} yr {m % 12} mon" if m >= 0 else ""
    has_photo = H.HrmEmpPicture.objects.filter(emp_id=emp.emp_id).exclude(picture=None).exists() or \
        H.HrmEmpPic.objects.filter(emp_code_code=emp.emp_id).exclude(photo=None).exists()
    return {"name": (emp.ename or "").strip(), "desig": desig.desig_name if desig else "", "place": place,
            "emp_no": emp.emp_display_id or emp.barcode_no or emp.emp_id, "card": emp.barcode_no or "",
            "mobile": emp.phone1 or emp.phone2 or "", "email": user.email if user and user.email else "",
            "address": emp.pre_add or emp.per_add or "", "join": join, "service": service,
            "photo": reverse("hrm:emp_photo", args=[emp.emp_id]) if has_photo else "",
            "initials": "".join(w[0] for w in (emp.ename or "?").split()[:2]).upper()}


def _vacancies():
    today = dt.date.today()
    desig = dict(H.HrmDesigInfo.objects.values_list("desig_code", "name"))
    out = []
    for a in H.HrmAdvetisementMst.objects.order_by("-ad_date"):
        if a.app_last_date and a.app_last_date < today:
            continue
        if not a.app_last_date and (not a.ad_date or (today - a.ad_date).days > 60):
            continue
        out.append({"post": desig.get(a.desig_code_code) or f"Post {a.desig_code_code or ''}".strip(),
                    "vacancy": a.vacancy, "salary": a.salary, "ad_date": a.ad_date, "last": a.app_last_date})
    return out[:6]


def _evaluations(emp, ev_id):
    """[{id, label, date, pct, lines}] oldest first, and the chosen one (latest by default)"""
    crit = {c.eval_code: c for c in H.HrmEvalutionCrt.objects.all()}
    evs = list(H.HrmEvaluaMst.objects.filter(emp_code_code=emp.emp_id).order_by("tran_date", "tran_mst_id"))
    out = []
    for e in evs:
        lines, got, top = [], Decimal(0), Decimal(0)
        for d in H.HrmEvaluaDtl.objects.filter(tran_mst_id_id=e.tran_mst_id).order_by("eval_code_code"):
            c = crit.get(d.eval_code_code)
            mx = _d(c.max_val if c else None)
            got += _d(d.score)
            top += mx
            lines.append({"name": c.name if c else d.eval_code_code, "score": d.score, "max": c.max_val if c else None,
                          "pct": round(_d(d.score) * 100 / mx) if mx else None, "comments": d.comments or ""})
        period = " to ".join(x.strftime("%d/%m/%Y") for x in (e.ev_sdate, e.ev_endate) if x)
        out.append({"id": e.tran_mst_id, "date": e.tran_date, "period": period, "lines": lines,
                    "pct": int(round(got * 100 / top)) if top else 0,
                    "label": f"Evaluation {e.tran_date:%d/%m/%Y}" if e.tran_date else f"Evaluation {e.tran_mst_id}"})
    chosen = next((x for x in out if str(x["id"]) == str(ev_id)), out[-1] if out else None)
    return out, chosen


def _chart(evs, w=560, h=170):
    """achievement % per evaluation as a small SVG line chart (no script library needed)"""
    if not evs:
        return ""
    pad, n = 30, len(evs)
    xs = [pad + (w - 2 * pad) * (i / (n - 1) if n > 1 else .5) for i in range(n)]
    ys = [h - pad - (h - 2 * pad) * min(e["pct"], 100) / 100 for e in evs]
    grid = "".join(f'<line x1="{pad}" x2="{w - pad}" y1="{h - pad - (h - 2 * pad) * g / 100}" '
                   f'y2="{h - pad - (h - 2 * pad) * g / 100}" class="g"/>'
                   f'<text x="{pad - 6}" y="{h - pad - (h - 2 * pad) * g / 100 + 3}" class="t" text-anchor="end">{g}</text>'
                   for g in (0, 25, 50, 75, 100))
    line = " ".join(f"{x:.1f},{y:.1f}" for x, y in zip(xs, ys))
    dots = "".join(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="3.5"><title>{e["label"]}: {e["pct"]}%</title></circle>'
                   f'<text x="{x:.1f}" y="{h - 10}" class="t" text-anchor="middle">'
                   f'{e["date"].strftime("%b %y") if e["date"] else e["id"]}</text>'
                   for x, y, e in zip(xs, ys, evs))
    return (f'<svg viewBox="0 0 {w} {h}" class="ed-chart" role="img" aria-label="Achievement trend">{grid}'
            f'<polyline points="{line}"/>{dots}</svg>')


def _payslip_months(emp):
    months = H.HrmSalarySheet.objects.filter(emp_id=emp.emp_id).values_list("month_of_pay", flat=True)
    out = sorted({m.strip() for m in months if m and len(m.strip()) == 7},
                 key=lambda m: (m[3:], m[:2]), reverse=True)
    return out


def _payslip(emp, month):
    """one employee's pay slip of one month (MM-YYYY): the lines that have an amount, as the Pay Slip page shows them"""
    s = H.HrmSalarySheet.objects.filter(emp_id=emp.emp_id, month_of_pay=month).first()
    if not s:
        return None
    f = lambda *names: sum((_d(getattr(s, n, None)) for n in names), Decimal(0))  # noqa: E731
    earn = [("Basic Salary", s.basic), ("House Rent Allowance", s.hrent), ("Medical Allowance", s.med_allow),
            ("Dearness Allowance", s.dearness), ("Overtime", s.ot_amount), ("Extra Overtime", s.ex_ot_amount),
            ("Attendance Bonus", s.attendance_bonus), ("Production Bonus", s.prod_bonus), ("Other Allowance", s.other_pay),
            ("Earned Leave Encashment", s.el_amount), ("Brought Forward", s.bf)]
    ded = [("Absent / No Pay Deduction", s.no_pay_amount), ("Late / Early Out Deduction", f("late_time_amount", "early_out_amount")),
           ("Provident Fund", s.pf), ("Income Tax", s.tax), ("Conveyance", s.conveyance), ("Other Deduction", s.other_ded),
           ("Carried Forward", s.cf)]
    earn = [(k, v) for k, v in earn if _d(v)]
    ded = [(k, v) for k, v in ded if _d(v)]
    mm, yy = month[:2], month[3:]
    title, start, end = month, s.from_process_date, s.to_process_date
    if mm.isdigit() and yy.isdigit() and 1 <= int(mm) <= 12:
        title = f"{MONTHS[int(mm) - 1]} {yy}"
        first = dt.date(int(yy), int(mm), 1)
        start = start or first
        end = end or (first.replace(day=28) + dt.timedelta(days=4)).replace(day=1) - dt.timedelta(days=1)
    total_earn = sum((_d(v) for _, v in earn), Decimal(0))
    total_ded = sum((_d(v) for _, v in ded), Decimal(0))
    net = _d(s.net_wages) if s.net_wages is not None else total_earn - total_ded
    paid = (s.paid or "").upper().startswith("Y")
    return {"s": s, "month": month, "title": title, "start": start, "end": end,
            "earn": earn, "ded": ded, "gross": s.gross, "total_earn": total_earn, "total_ded": total_ded,
            "net": net, "paid": paid, "cash": net if paid else None,
            "days": [(k, v) for k, v in (("Working days", s.working_day), ("Present", s.tot_pre_days),
                                         ("Leave", s.tot_leave_days), ("Holiday", s.tot_hol_days),
                                         ("No pay days", s.no_pay_days), ("OT hours", s.ot_hour)) if v is not None]}


def _absences(emp):
    today = dt.date.today()
    fy = L.current_fiscal_year()
    bal = L.balance_table(emp.emp_id, fy.fiscal_year_id if fy else None)
    for b in bal:
        ent = b["ent"] or 0
        b["pct"] = round(min(b["balance"], ent) * 100 / ent) if ent else 0
    regs = H.HrmLeaveRegister.objects.filter(emp_id=emp.emp_id)
    nxt = regs.filter(leave_start_date__gte=today).order_by("leave_start_date").first()
    prev = regs.filter(leave_start_date__lt=today).order_by("-leave_start_date").first()
    names = dict(L.rules())

    def card(r, kind):
        if not r:
            return None
        days = abs((r.leave_start_date - today).days)
        return {"kind": kind, "days": days, "start": r.leave_start_date, "end": r.leave_end_date,
                "name": names.get(r.lv_rule_id, "Leave")}
    on_leave_now = regs.filter(leave_start_date__lte=today, leave_end_date__gte=today).exists()
    pending = H.HrmLeaveApplication.objects.filter(emp_id=emp.emp_id, status__in=L.OPEN).count()
    return {"fy": fy, "balance": bal, "next": card(nxt, "Next vacation"), "prev": card(prev, "Previous vacation"),
            "on_leave": on_leave_now, "pending": pending, "who": _who_on_leave(emp, today),
            "today": today, "tomorrow": today + dt.timedelta(days=1)}


def _who_on_leave(emp, day):
    """colleagues of the same department on leave today (same line when the place names are not installed)"""
    udsl = emp.curr_unit_dept_sec_line_id or emp.unit_dept_sec_line_id
    ids = None
    try:
        with transaction.atomic(), connection.cursor() as cur:
            cur.execute("SELECT b.unit_dept_sec_line_id FROM hrmv.v_unit_dept_sec_line a "
                        "JOIN hrmv.v_unit_dept_sec_line b ON b.unit_dept_no = a.unit_dept_no "
                        "WHERE a.unit_dept_sec_line_id = %s", [udsl])
            ids = [r[0] for r in cur.fetchall()]
    except Exception:                    # the report views not installed yet
        ids = None
    ids = ids or ([udsl] if udsl else [])
    from django.db.models import Q
    emps = H.HrmEmployee.objects.filter(Q(curr_unit_dept_sec_line_id__in=ids) |
                                        Q(curr_unit_dept_sec_line_id=None, unit_dept_sec_line_id__in=ids),
                                        active="Y").exclude(emp_id=emp.emp_id)
    emp_ids = list(emps.values_list("emp_id", flat=True))
    names = dict(L.rules())
    out = []
    for r in H.HrmLeaveRegister.objects.filter(emp_id__in=emp_ids, leave_start_date__lte=day,
                                               leave_end_date__gte=day).order_by("leave_end_date")[:12]:
        out.append({"name": L.emp_label(r.emp_id), "leave": names.get(r.lv_rule_id, "Leave"), "back": r.leave_end_date})
    return out


def _workflow(user, me):
    rules = dict(L.rules())
    qs = L.waiting_for(user, me).defer("attachment").order_by("leave_start_date")
    items = [{"emp": L.emp_label(a.emp_id), "type": rules.get(a.lv_rule_id, "Leave"), "start": a.leave_start_date,
              "end": a.leave_end_date, "days": a.days, "step": "as reliever" if a.status == "W" else "for approval"}
             for a in qs[:6]]
    return {"count": qs.count(), "items": items}


# ------------------------------------------------------------------ pages

@login_required
def my_dashboard(request):
    emp, me, hr = _who(request)
    ctx = {"emp": emp, "me": me, "hr": hr, "viewing_other": emp is not None and me is not None and emp.emp_id != me.emp_id}
    if emp is None:
        ctx["vacancies"] = _vacancies()
        ctx["workflow"] = _workflow(request.user, me)
        return render(request, "hrm/my_dashboard.html", ctx)
    evs, chosen = _evaluations(emp, request.GET.get("ev"))
    months = _payslip_months(emp)
    years = sorted({m[3:] for m in months}, reverse=True)
    py = request.GET.get("py") or (years[0] if years else "")
    ym = [m for m in months if m[3:] == py]
    pm = request.GET.get("pm") if request.GET.get("pm") in ym else ""     # salary shown only after a period is picked
    user = request.user if emp == me else None
    ctx.update({
        "p": _profile(emp, user), "vacancies": _vacancies(),
        "evs": evs, "ev": chosen, "chart": _chart(evs),
        "years": years, "py": py, "pay_months": [(m, f"{MONTHS[int(m[:2]) - 1]} {m[3:]}") for m in ym if m[:2].isdigit()],
        "pm": pm, "slip": _payslip(emp, pm) if pm else None,
        "print_url": (reverse("hrm:my_payslip") + f"?m={pm}" + (f"&emp={emp.emp_id}" if me is None or emp.emp_id != me.emp_id else ""))
                     if pm else "",
        "abs": _absences(emp), "workflow": _workflow(request.user, me),
        "emps": lov_choices("hrm_emp") if hr else [],
    })
    return render(request, "hrm/my_dashboard.html", ctx)


@login_required
def my_payslip(request):
    """printable pay slip of one month (the employee's own; HR: any employee with ?emp=)"""
    emp, me, hr = _who(request)
    if emp is None:
        raise Http404("Your user is not linked to an employee.")
    month = request.GET.get("m", "")
    slip = _payslip(emp, month)
    if slip is None:
        raise Http404("No salary sheet for that month.")
    from core.models import CompanyInfo
    return render(request, "hrm/my_payslip.html", {"emp": emp, "p": _profile(emp, None), "slip": slip,
                                                    "company": CompanyInfo.objects.first(), "now": dt.datetime.now()})


@login_required
def emp_photo(request, emp_id):
    me = L.employee_of(request.user)
    if not (me is not None and me.emp_id == emp_id) and not L.is_hr(request.user):
        from core import rights as R
        if not R.allowed(request.user, R.key_for("screen_list", [], {"key": "hrm_employee"}), "view"):
            raise Http404                     # an employee sees only his own photo
    pic = H.HrmEmpPicture.objects.filter(emp_id=emp_id).exclude(picture=None).values_list("picture", flat=True).first()
    if pic is None:
        pic = H.HrmEmpPic.objects.filter(emp_code_code=emp_id).exclude(photo=None).values_list("photo", flat=True).first()
    if pic is None:
        raise Http404
    data = bytes(pic)
    kind = "image/png" if data[:4] == b"\x89PNG" else "image/gif" if data[:3] == b"GIF" else "image/jpeg"
    resp = HttpResponse(data, content_type=kind)
    resp["Cache-Control"] = "private, max-age=3600"
    return resp
