"""Leave Application / Approval (web-only flow on top of the Oracle LEAVE_REGISTER).

An employee applies (HrmLeaveApplication). If a reliever is given, the reliever approves first (status W -> P),
then the supervisor (EMPLOYEE.MGR, "Reports To") approves (P -> A) or rejects (J). On approval a LEAVE_REGISTER
row is made, so the salary process and the leave reports see the leave exactly as before.
The checks are those of LEAVE_REGISTER.fmb (screen_defs._leave_checks): holiday, present day, overlap,
maternity, max times, gap, service, balance; pending applications count against the balance too.
"""
import datetime as dt
from decimal import Decimal

from django.db import transaction
from django.utils import timezone

from sales.screens import dec, next_number

from . import models as H
from . import screen_defs as D

OPEN = ("W", "P")            # still waiting


# ---------------------------------------------------------------- who is who

def employee_of(user):
    """the employee this user is: HRM > Setup > User - Employee, else username = card no"""
    if not user.is_authenticated:
        return None
    link = H.HrmUserEmployee.objects.filter(user=user).first()
    if link:
        return H.HrmEmployee.objects.filter(emp_id=link.emp_id).first()
    from django.db.models import Q
    return H.HrmEmployee.objects.filter(Q(barcode_no=user.username) | Q(emp_display_id__iexact=user.username),
                                        active="Y").first()


def is_hr(user):
    """HR staff: may apply for any employee and approve any application"""
    from core import rights
    if user.is_superuser:
        return True
    if rights.checking(user):      # role right Edit on Leave Register
        return rights.allowed(user, "screen:hrm_leave_register", "edit")
    return user.has_perm("hrm.change_hrmleaveregister")


def emp_label(emp_id):
    e = D._emp(emp_id)
    return D.E.label(e) if e else ("" if emp_id in (None, "") else str(emp_id))


def supervisor_id(emp):
    return int(emp.mgr) if emp is not None and emp.mgr not in (None, "") else None


# ---------------------------------------------------------------- years, types, days

def fiscal_years():
    return list(H.HrmFiscalYear.objects.exclude(start_date=None).order_by("-start_date"))


def current_fiscal_year(day=None):
    day = day or dt.date.today()
    return (H.HrmFiscalYear.objects.filter(start_date__lte=day, end_date__gte=day).first()
            or H.HrmFiscalYear.objects.exclude(start_date=None).order_by("-start_date").first())


def fiscal_year_for(day):
    return H.HrmFiscalYear.objects.filter(start_date__lte=day, end_date__gte=day).first()


def rules():
    """[(lv_rule_id, leave name)] - one per LEAVE_RULE"""
    names = dict(H.HrmLeaveType.objects.values_list("leave_type_id", "leave_name"))
    out = []
    for r in H.HrmLeaveRule.objects.order_by("lv_rule_id"):
        out.append((r.lv_rule_id, names.get(r.leave_type_id) or f"Leave rule {r.lv_rule_id}"))
    seen = {}
    for _, n in out:
        seen[n] = seen.get(n, 0) + 1
    return [(i, n if seen[n] == 1 else f"{n} (rule {i})") for i, n in out]


def days_between(start, end):
    return Decimal((end - start).days + 1) if start and end else Decimal(0)


def pending_days(emp_id, lv_rule_id, fiscal_year_id, exclude=None):
    qs = H.HrmLeaveApplication.objects.filter(emp_id=emp_id, lv_rule_id=lv_rule_id, status__in=OPEN)
    if fiscal_year_id:
        qs = qs.filter(fiscal_year_id=fiscal_year_id)
    if exclude:
        qs = qs.exclude(pk=exclude)
    return sum((dec(x) for x in qs.values_list("days", flat=True)), Decimal(0))


def balance_table(emp_id, fiscal_year_id):
    """Leave Balance panel: type, entitlement, balance, utilized, pending approval"""
    out = []
    if not emp_id:
        return out
    for rid, name in rules():
        ent = D._leave_entitled(emp_id, rid, fiscal_year_id)
        if ent is None:
            continue
        used = D._leave_taken(emp_id, rid, fiscal_year_id)
        pend = pending_days(emp_id, rid, fiscal_year_id)
        out.append({"rule": rid, "name": name, "ent": _n(ent), "used": _n(used), "pending": _n(pend),
                    "balance": _n(ent - used)})
    return out


def _n(v):
    v = dec(v)
    return int(v) if v == v.to_integral_value() else float(v)


# ---------------------------------------------------------------- checks

class _Row:
    """what _leave_checks reads from a grid row"""
    def __init__(self, cd, pk=None):
        self.cleaned_data = cd
        self.instance = type("I", (), {"pk": pk})()


def check(emp_id, lv_rule_id, fiscal_year_id, start, end, exclude_app=None, register_pk=None):
    """the LEAVE_REGISTER.fmb checks + pending applications (overlap and balance)"""
    cd = {"emp_id": emp_id, "lv_rule_id": lv_rule_id, "fiscal_year_id": fiscal_year_id,
          "leave_start_date": start, "leave_end_date": end, "leave_start_half_day": "N", "leave_end_half_day": "N"}
    errs = [e.split(": ", 1)[-1] for e in D._leave_checks(None, {"rows": type("FS", (), {"forms": [_Row(cd, register_pk)]})()}, None)]
    if errs:
        return errs
    if start and end:
        other = H.HrmLeaveApplication.objects.filter(emp_id=emp_id, status__in=OPEN,
                                                     leave_start_date__lte=end, leave_end_date__gte=start)
        if exclude_app:
            other = other.exclude(pk=exclude_app)
        o = other.first()
        if o:
            errs.append(f"You already applied for leave from {o.leave_start_date:%d-%m-%Y} to "
                        f"{o.leave_end_date:%d-%m-%Y} (waiting for approval).")
        ent = D._leave_entitled(emp_id, lv_rule_id, fiscal_year_id)
        if ent is not None:
            left = ent - D._leave_taken(emp_id, lv_rule_id, fiscal_year_id) - pending_days(
                emp_id, lv_rule_id, fiscal_year_id, exclude_app)
            if left - days_between(start, end) < 0:
                errs.append(f"Sorry!!! No leave balance: {_n(max(left, 0))} day(s) left after the pending applications.")
    return errs


# ---------------------------------------------------------------- approval

@transaction.atomic
def approve(app, user, note=""):
    """reliever step (W -> P) or final approval (P -> A + LEAVE_REGISTER row). Returns a list of errors."""
    now = timezone.now()
    if app.status == "W":
        app.status, app.reliever_on, app.reliever_note = "P", now, note[:200]
        app.save(update_fields=["status", "reliever_on", "reliever_note"])
        return []
    if app.status != "P":
        return ["This application is not waiting for approval."]
    errs = check(app.emp_id, app.lv_rule_id, app.fiscal_year_id, app.leave_start_date, app.leave_end_date,
                 exclude_app=app.pk)
    if errs:
        return errs
    rule = H.HrmLeaveRule.objects.filter(lv_rule_id=app.lv_rule_id).first()
    reg = H.HrmLeaveRegister.objects.create(
        lv_sl_no=next_number(H.HrmLeaveRegister, "lv_sl_no"), lv_rule_id=app.lv_rule_id, emp_id=app.emp_id,
        fiscal_year_id=app.fiscal_year_id, leave_start_date=app.leave_start_date, leave_end_date=app.leave_end_date,
        leave_start_half_day="N", leave_end_half_day="N", leave_address=app.leave_address[:150],
        leave_contract_no=app.leave_contract_no[:20], remarks=(app.reason or "")[:100],
        pay=(rule.lv_with_pay if rule and rule.lv_with_pay else "Y"))
    app.status, app.decided_on, app.decided_by, app.decision_note, app.lv_sl_no = "A", now, user, note[:200], reg.lv_sl_no
    app.save(update_fields=["status", "decided_on", "decided_by", "decision_note", "lv_sl_no"])
    return []


def reject(app, user, note=""):
    if app.status not in OPEN:
        return ["This application is not waiting for approval."]
    app.status, app.decided_on, app.decided_by, app.decision_note = "J", timezone.now(), user, note[:200]
    app.save(update_fields=["status", "decided_on", "decided_by", "decision_note"])
    return []


def can_act(app, user, me):
    """who may approve / reject now: the reliever (W), the supervisor (P), or HR (both)"""
    if app.status not in OPEN:
        return False
    if is_hr(user):
        return True
    if me is None:
        return False
    return (app.status == "W" and app.reliever_emp_id == me.emp_id) or \
           (app.status == "P" and app.approver_emp_id == me.emp_id)


def waiting_for(user, me):
    """applications this user has to act on"""
    qs = H.HrmLeaveApplication.objects.filter(status__in=OPEN)
    if is_hr(user):
        return qs
    if me is None:
        return qs.none()
    from django.db.models import Q
    return qs.filter(Q(status="W", reliever_emp_id=me.emp_id) | Q(status="P", approver_emp_id=me.emp_id))
