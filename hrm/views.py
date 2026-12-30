"""HRM process pages (the Oracle forms that run a procedure instead of entering rows):
Salary Process (SALARY_PROCESS.fmb), Bonus (BONUS.fmb, PB_TYPE_GIVE), Shift Transfer (SHIFT_TRANSFER.fmb),
Data Download (DOWNLOAD.fmb)."""
import datetime as dt

from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.shortcuts import redirect, render

from sales.screens import lov_choices

from . import payroll as P
from . import screen_defs as _lovs  # noqa: F401  (the HRM lists of values)

MONTHS = [(f"{i:02d}", dt.date(2000, i, 1).strftime("%B")) for i in range(1, 13)]


def _years():
    y = dt.date.today().year
    return [(str(x), str(x)) for x in range(y + 1, y - 8, -1)]


def _perm(request):
    """run a process: role right Edit of the page (rights checking on), else HR permission / staff"""
    from core.rights import key_for, staff_or_right
    key = key_for(request.resolver_match.url_name if request.resolver_match else "")
    if not staff_or_right(request.user, "hrm.change_hrmsalarysheet", key, "edit"):
        messages.error(request, "You have no right to run HRM processes.")
        return False
    return True


def _page(request, title, icon, oracle, fields, button, note=""):
    return render(request, "hrm/process.html", {"title": title, "icon": icon, "oracle": oracle,
                                                "fields": fields, "button": button, "note": note})


def _sel(name, label, options, value="", required=False):
    options = list(options)
    if not options or options[0][0] != "":
        options = [("", "")] + options
    return {"name": name, "label": label, "kind": "select", "options": options,
            "value": value, "required": required}


@login_required
def salary_process(request):
    today = dt.date.today()
    if request.method == "POST" and _perm(request):
        g = request.POST
        if not (g.get("fiscal") and g.get("month") and g.get("year") and g.get("active")):
            messages.error(request, "Please select required field")              # the Oracle form's message
        else:
            done, errors = P.run_salary(int(g["month"]), int(g["year"]), int(g["fiscal"]),
                                        emp_id=g.get("emp") or None, desig_code=g.get("desig") or None,
                                        udsl_id=g.get("place") or None, active=g.get("active"))
            messages.success(request, f"Salary processed for {g['month']}-{g['year']}: {done['new']} new, "
                                      f"{done['updated']} recalculated, {done['paid']} already paid (not changed).")
            for e in errors[:20]:
                messages.error(request, e)
        return redirect("hrm:salary_process")
    return _page(request, "Salary Process", "fas fa-cogs", "SALARY_PROCESS.fmx", [
        _sel("fiscal", "Fiscal Year", lov_choices("hrm_fiscal"), required=True),
        _sel("month", "Month", MONTHS, f"{today.month:02d}", True),
        _sel("year", "Year", _years(), str(today.year), True),
        _sel("active", "Employee Status", [("Y", "Active"), ("N", "Inactive")], "Y", True),
        _sel("place", "Unit / Dept / Section / Line", lov_choices("hrm_udsl")),
        _sel("desig", "Designation", lov_choices("hrm_desig")),
        _sel("emp", "Employee", lov_choices("hrm_emp")),
    ], "Process", "Runs PROC_SALARY_PROCESS for every employee of the group who joined before the month end. "
                  "A sheet already marked paid is not changed; an unpaid sheet is calculated again.")


@login_required
def bonus_process(request):
    if request.method == "POST" and _perm(request):
        g = request.POST
        if not (g.get("bonus") and g.get("date")):
            messages.error(request, "Give the bonus type and the bonus date.")
        else:
            n = P.bonus_process(int(g["bonus"]), dt.date.fromisoformat(g["date"]))
            messages.success(request, f"Bonus given: {n} employee(s). See Payroll > Bonus.")
        return redirect("hrm:bonus_process")
    return _page(request, "Bonus Process", "fas fa-gift", "BONUS.fmx", [
        _sel("bonus", "Bonus Type", lov_choices("hrm_bonus_type"), required=True),
        {"name": "date", "label": "Bonus Date", "kind": "date", "value": dt.date.today().isoformat(), "required": True},
    ], "Give Bonus", "PROC_BONUS: every active employee of the designations in the bonus rules with enough "
                     "service gets Gross or Basic x Bonus %. Employees who already have it are skipped.")


@login_required
def shift_transfer(request):
    if request.method == "POST" and _perm(request):
        g = request.POST
        if not (g.get("date") and g.get("to_shift")):
            messages.error(request, "Give the date and the new shift.")
        else:
            n = P.shift_transfer(dt.date.fromisoformat(g["date"]), int(g["to_shift"]),
                                 from_shift=g.get("from_shift") or None, udsl_id=g.get("place") or None,
                                 emp_id=g.get("emp") or None)
            messages.success(request, f"Transfer Complete: {n} attendance row(s) moved to the new shift.")
        return redirect("hrm:shift_transfer")
    return _page(request, "Shift Transfer (Attendance)", "fas fa-random", "SHIFT_TRANSFER.fmx", [
        {"name": "date", "label": "Attendance Date", "kind": "date", "value": dt.date.today().isoformat(), "required": True},
        _sel("place", "Unit / Dept / Section / Line", lov_choices("hrm_udsl")),
        _sel("emp", "Employee", lov_choices("hrm_emp")),
        _sel("from_shift", "From Shift", lov_choices("hrm_shift")),
        _sel("to_shift", "To Shift", lov_choices("hrm_shift"), required=True),
    ], "Transfer", "The attendance of that day (of the group / from shift) gets the new shift.")


@login_required
def data_download(request):
    if request.method == "POST" and _perm(request):
        f = request.FILES.get("file")
        if not f:
            messages.error(request, "Choose the attendance data file (*.txt).")
        else:
            text = f.read().decode("latin-1")
            new, upd, unknown = P.load_attendance_file(text)
            messages.success(request, f"Download Complete: {new} new attendance row(s), {upd} out time(s) updated."
                                      + (f" {unknown} card(s) not found in Employee." if unknown else ""))
        return redirect("hrm:data_download")
    return _page(request, "Data Download", "fas fa-download", "DOWNLOAD.fmx", [
        {"name": "file", "label": "Attendance data file (*.txt)", "kind": "file", "required": True},
    ], "Upload Data", "The machine file (CODE#CARD#YYYY/MM/DD#HH:MI:SS per line) goes into ATTND_LOG; the first and "
                      "last punch of each card and day become the in / out time in Attendance.")


# =============================================================================== Leave Application / Approval
from django import forms  # noqa: E402
from django.core.paginator import Paginator  # noqa: E402
from django.http import Http404, HttpResponse, JsonResponse  # noqa: E402
from django.shortcuts import get_object_or_404  # noqa: E402

from . import leave as L  # noqa: E402
from . import models as H  # noqa: E402

MAX_ATTACH = 5 * 1024 * 1024
STATUS_CSS = {"W": "warn", "P": "warn", "A": "ok", "J": "bad", "C": ""}


class LeaveForm(forms.Form):
    emp_id = forms.TypedChoiceField(label="Employee", coerce=int, required=False)
    fiscal_year_id = forms.TypedChoiceField(label="Leave Year", coerce=int)
    lv_rule_id = forms.TypedChoiceField(label="Leave Type", coerce=int)
    leave_start_date = forms.DateField(label="From Date", widget=forms.DateInput(attrs={"type": "date"}))
    leave_end_date = forms.DateField(label="To Date", required=False, widget=forms.DateInput(attrs={"type": "date"}))
    auto_end = forms.BooleanField(label="Auto Calculate End Date", required=False)
    days = forms.IntegerField(label="Number of Days", required=False, min_value=1, max_value=365)
    attachment = forms.FileField(label="Attachment", required=False)
    reason = forms.CharField(label="Reason", max_length=500, widget=forms.Textarea(attrs={"rows": 2}))
    leave_address = forms.CharField(label="Address", max_length=150, required=False, widget=forms.Textarea(attrs={"rows": 2}))
    leave_contract_no = forms.CharField(label="Telephone Number", max_length=20, required=False)
    reliever_emp_id = forms.TypedChoiceField(label="Reliever", coerce=int, required=False, empty_value=None)

    def __init__(self, *a, hr=False, **kw):
        super().__init__(*a, **kw)
        emps = lov_choices("hrm_emp")
        self.fields["emp_id"].choices = emps
        self.fields["emp_id"].required = hr
        self.fields["reliever_emp_id"].choices = emps
        self.fields["fiscal_year_id"].choices = [(f.fiscal_year_id, _fy_label(f)) for f in L.fiscal_years()]
        self.fields["lv_rule_id"].choices = [("", "")] + L.rules()
        for n, f in self.fields.items():
            css = "custom-select" if isinstance(f.widget, forms.Select) else "form-control"
            f.widget.attrs.setdefault("class", css)
            if n in ("emp_id", "reliever_emp_id"):
                f.widget.attrs["data-lov"] = "1"
        self.fields["auto_end"].widget.attrs["class"] = "custom-control-input"
        self.fields["attachment"].widget.attrs["class"] = "form-control-file"

    def clean(self):
        cd = super().clean()
        s, e = cd.get("leave_start_date"), cd.get("leave_end_date")
        if cd.get("auto_end"):
            if not cd.get("days"):
                self.add_error("days", "Give the number of days.")
            elif s:
                cd["leave_end_date"] = e = s + dt.timedelta(days=cd["days"] - 1)
        elif not e:
            self.add_error("leave_end_date", "Give the to date (or tick Auto Calculate End Date).")
        if s and e and e < s:
            self.add_error("leave_end_date", "Leave end date cannot be less then Leave start date.")
        fy = H.HrmFiscalYear.objects.filter(fiscal_year_id=cd.get("fiscal_year_id")).first()
        if fy and s and fy.start_date and fy.end_date and not (fy.start_date <= s <= fy.end_date and (not e or e <= fy.end_date)):
            self.add_error("leave_start_date", f"The dates must be inside the leave year ({_fy_label(fy)}).")
        f = cd.get("attachment")
        if f and f.size > MAX_ATTACH:
            self.add_error("attachment", "The file is larger than 5 MB.")
        return cd


def _fy_label(fy):
    if not (fy.start_date and fy.end_date):
        return str(fy.fiscal_year_id)
    y = fy.start_date.year if fy.start_date.year == fy.end_date.year else f"{fy.start_date.year}-{fy.end_date.year}"
    return str(y)


def _fy_period(fy):
    return f"{fy.start_date:%d/%m/%Y} - {fy.end_date:%d/%m/%Y}" if fy and fy.start_date and fy.end_date else ""


def _leave_nav(request, me):
    n = L.waiting_for(request.user, me).count()
    return [("hrm:leave_apply", "Leave Application", 0), ("hrm:leave_my", "Leave History and Cancellation", 0),
            ("hrm:leave_approvals", "Leave Approval", n)]


@login_required
def leave_apply(request):
    me, hr = L.employee_of(request.user), L.is_hr(request.user)
    if me is None and not hr:
        messages.error(request, "Your user is not linked to an employee. Ask HR to link it "
                                "(HRM > Setup > User - Employee) or log in with your card no.")
    fy = L.current_fiscal_year()
    initial = {"fiscal_year_id": fy.fiscal_year_id if fy else None, "emp_id": me.emp_id if me else None,
               "leave_address": me.pre_add if me else "", "leave_contract_no": me.phone1 if me else ""}
    for k, f in (("start", "leave_start_date"), ("end", "leave_end_date")):   # Today / Tomorrow / From-To of My Dashboard
        try:
            initial[f] = dt.date.fromisoformat(request.GET.get(k, ""))
        except ValueError:
            pass
    if initial.get("leave_start_date"):
        fy_d = L.fiscal_year_for(initial["leave_start_date"])
        if fy_d:
            initial["fiscal_year_id"] = fy_d.fiscal_year_id
    form = LeaveForm(request.POST or None, request.FILES or None, hr=hr, initial=initial)
    if request.method == "POST" and form.is_valid() and (me or hr):
        cd = form.cleaned_data
        emp = L.D._emp(cd["emp_id"]) if hr and cd.get("emp_id") else me
        errs = []
        if emp is None:
            errs.append("Select the employee.")
        elif cd.get("reliever_emp_id") == emp.emp_id:
            errs.append("The reliever cannot be the employee himself.")
        else:
            errs = L.check(emp.emp_id, cd["lv_rule_id"], cd["fiscal_year_id"], cd["leave_start_date"], cd["leave_end_date"])
        if errs:
            for e in errs:
                form.add_error(None, e)
        else:
            f = cd.get("attachment")
            app = H.HrmLeaveApplication.objects.create(
                emp_id=emp.emp_id, fiscal_year_id=cd["fiscal_year_id"], lv_rule_id=cd["lv_rule_id"],
                leave_start_date=cd["leave_start_date"], leave_end_date=cd["leave_end_date"],
                days=L.days_between(cd["leave_start_date"], cd["leave_end_date"]), reason=cd["reason"],
                leave_address=cd.get("leave_address") or "", leave_contract_no=cd.get("leave_contract_no") or "",
                attachment=f.read() if f else None, attachment_name=(f.name[:150] if f else ""),
                attachment_type=(getattr(f, "content_type", "") or "")[:100] if f else "",
                reliever_emp_id=cd.get("reliever_emp_id"), approver_emp_id=L.supervisor_id(emp),
                status="W" if cd.get("reliever_emp_id") else "P", applied_by=request.user)
            who = L.emp_label(app.reliever_emp_id) if app.status == "W" else (L.emp_label(app.approver_emp_id) or "HR")
            messages.success(request, f"Leave applied: {app.days:g} day(s), {app.leave_start_date:%d-%m-%Y} to "
                                      f"{app.leave_end_date:%d-%m-%Y}. Waiting for {who}.")
            return redirect("hrm:leave_my")
    emp_now = me
    if hr and form.data.get("emp_id"):
        emp_now = L.D._emp(form.data.get("emp_id")) or me
    fy_now = H.HrmFiscalYear.objects.filter(fiscal_year_id=form.data.get("fiscal_year_id") or (fy.fiscal_year_id if fy else None)).first()
    return render(request, "hrm/leave_apply.html", {
        "form": form, "hr": hr, "me": me, "nav": _leave_nav(request, me), "active": "hrm:leave_apply",
        "period": _fy_period(fy_now), "balance": L.balance_table(emp_now.emp_id if emp_now else None,
                                                                    fy_now.fiscal_year_id if fy_now else None),
        "approver": L.emp_label(L.supervisor_id(emp_now)) if emp_now else "",
        "emp_name": L.emp_label(emp_now.emp_id) if emp_now else ""})


@login_required
def leave_info(request):
    """JSON for the apply page when the leave year or (HR) the employee changes"""
    me, hr = L.employee_of(request.user), L.is_hr(request.user)
    emp = L.D._emp(request.GET.get("emp")) if hr and request.GET.get("emp") else me
    fy = H.HrmFiscalYear.objects.filter(fiscal_year_id=request.GET.get("fy") or 0).first()
    return JsonResponse({
        "period": _fy_period(fy),
        "approver": L.emp_label(L.supervisor_id(emp)) if emp else "",
        "balance": L.balance_table(emp.emp_id if emp else None, fy.fiscal_year_id if fy else None),
        "address": emp.pre_add if emp else "", "phone": emp.phone1 if emp else ""})


def _rows(qs):
    rules = dict(L.rules())
    out = []
    for a in qs:
        out.append({"a": a, "emp": L.emp_label(a.emp_id), "type": rules.get(a.lv_rule_id, a.lv_rule_id),
                    "reliever": L.emp_label(a.reliever_emp_id), "approver": L.emp_label(a.approver_emp_id) or "HR",
                    "status": a.get_status_display(), "css": STATUS_CSS.get(a.status, "")})
    return out


@login_required
def leave_my(request):
    me, hr = L.employee_of(request.user), L.is_hr(request.user)
    if request.method == "POST":
        app = get_object_or_404(H.HrmLeaveApplication, pk=request.POST.get("id"))
        if not (hr or (me and app.emp_id == me.emp_id)):
            raise Http404
        if app.status in L.OPEN:
            app.status = "C"
            app.save(update_fields=["status"])
            messages.success(request, "Leave application cancelled.")
        else:
            messages.error(request, "Only an application that is still waiting can be cancelled. "
                                    "An approved leave is changed by HR in the Leave Register.")
        return redirect("hrm:leave_my")
    qs = H.HrmLeaveApplication.objects.defer("attachment")
    emp_filter = request.GET.get("emp", "")
    if hr and emp_filter:
        qs = qs.filter(emp_id=emp_filter)
    elif hr and request.GET.get("all"):
        pass
    else:
        qs = qs.filter(emp_id=me.emp_id if me else -1)
    page = Paginator(qs, 30).get_page(request.GET.get("page"))
    return render(request, "hrm/leave_list.html", {
        "mode": "my", "rows": _rows(page.object_list), "page": page, "hr": hr, "me": me,
        "nav": _leave_nav(request, me), "active": "hrm:leave_my", "title": "Leave History and Cancellation",
        "emps": lov_choices("hrm_emp") if hr else [], "emp_filter": emp_filter, "all": request.GET.get("all", "")})


@login_required
def leave_approvals(request):
    me, hr = L.employee_of(request.user), L.is_hr(request.user)
    if request.method == "POST":
        app = get_object_or_404(H.HrmLeaveApplication, pk=request.POST.get("id"))
        if not L.can_act(app, request.user, me):
            messages.error(request, "You cannot approve this application.")
            return redirect("hrm:leave_approvals")
        note = request.POST.get("note", "").strip()
        step = app.status
        if request.POST.get("do") == "approve":
            errs = L.approve(app, request.user, note)
            ok = ("Approved by the reliever; now waiting for " + (L.emp_label(app.approver_emp_id) or "HR") + "."
                  if step == "W" else f"Leave approved and entered in the Leave Register (No {app.lv_sl_no}).")
        else:
            errs, ok = L.reject(app, request.user, note), "Leave application rejected."
        for e in errs:
            messages.error(request, f"{L.emp_label(app.emp_id)}: {e}")
        if not errs:
            messages.success(request, f"{L.emp_label(app.emp_id)}: {ok}")
        return redirect("hrm:leave_approvals")
    qs = L.waiting_for(request.user, me).defer("attachment").order_by("leave_start_date")
    rows = _rows(qs)
    for r in rows:
        a = r["a"]
        r["balance"] = next((b["balance"] for b in L.balance_table(a.emp_id, a.fiscal_year_id) if b["rule"] == a.lv_rule_id), "")
    done = H.HrmLeaveApplication.objects.defer("attachment").filter(decided_by=request.user).order_by("-decided_on")[:15]
    return render(request, "hrm/leave_list.html", {
        "mode": "approve", "rows": rows, "done": _rows(done), "hr": hr, "me": me,
        "nav": _leave_nav(request, me), "active": "hrm:leave_approvals", "title": "Leave Approval"})


@login_required
def leave_attachment(request, pk):
    app = get_object_or_404(H.HrmLeaveApplication, pk=pk)
    me = L.employee_of(request.user)
    mine = me and me.emp_id in (app.emp_id, app.reliever_emp_id, app.approver_emp_id)
    if not app.attachment or not (mine or L.is_hr(request.user)):
        raise Http404
    resp = HttpResponse(bytes(app.attachment), content_type=app.attachment_type or "application/octet-stream")
    resp["Content-Disposition"] = f'inline; filename="{app.attachment_name or "attachment"}"'
    return resp


# =============================================================================== Employee ID setting
from . import empid as EID  # noqa: E402


@login_required
def employee_id_setting(request):
    """HRM > Setup > Employee ID Setting: prefix + digits (IPDC-0001), and IDs for employees that have none"""
    from core.rights import checking
    if not (request.user.is_superuser or checking(request.user) or request.user.has_perm("hrm.change_hrmemployee")):
        messages.error(request, "You have no right to change the Employee ID setting.")
        return render(request, "hrm/empid_setting.html", {"denied": True})
    if request.method == "POST":
        prefix = request.POST.get("prefix", "").strip()
        digits = request.POST.get("digits", "").strip()
        if not digits.isdigit() or not 1 <= int(digits) <= 10:
            messages.error(request, "Digits must be a number from 1 to 10.")
        elif len(prefix) + int(digits) > 30:
            messages.error(request, "Prefix + digits must be at most 30 characters.")
        else:
            old_prefix, _ = EID.fmt()
            renamed = 0
            if request.POST.get("rename") and old_prefix != prefix:
                try:
                    renamed = EID.rename_prefix(old_prefix, prefix, int(digits))
                except ValueError as e:
                    messages.error(request, f"Existing IDs not changed: {e}")
                    return redirect("hrm:employee_id_setting")
            EID.set_setting("EMP_ID_PREFIX", prefix)
            EID.set_setting("EMP_ID_DIGITS", digits)
            msg = f"Saved. Next Employee ID: {EID.next_id()}."
            if renamed:
                msg += f" {renamed} existing ID(s) changed from {old_prefix}… to {prefix}…."
            if request.POST.get("fill"):
                n = EID.fill_missing()
                msg += f" {n} employee(s) got an ID."
            messages.success(request, msg)
            return redirect("hrm:employee_id_setting")
    prefix, digits = EID.fmt()
    return render(request, "hrm/empid_setting.html", {
        "prefix": prefix, "digits": digits, "next": EID.next_id(),
        "missing": H.HrmEmployee.objects.filter(emp_display_id=None).count(),
        "total": H.HrmEmployee.objects.count()})


# =============================================================================== Users from employees
from django.contrib.auth import get_user_model  # noqa: E402
from django.contrib.auth.models import Group  # noqa: E402
from django.contrib.auth.password_validation import validate_password  # noqa: E402
from django.core.exceptions import ValidationError  # noqa: E402
from django.db import transaction  # noqa: E402
from django.db.models import Q  # noqa: E402

User = get_user_model()


def _can_manage_users(user):
    """rights checking on: the middleware checked the 'Users' right already"""
    from core.rights import checking
    return user.is_superuser or checking(user) or (user.has_perm("auth.add_user") and user.has_perm("auth.change_user"))


class UserForm(forms.Form):
    emp_id = forms.TypedChoiceField(label="Employee", coerce=int)
    username = forms.CharField(label="User Name", max_length=150,
                               help_text="Default: the Employee ID. Letters, digits and @ . + - _ only.")
    email = forms.EmailField(label="Email", required=False)
    password1 = forms.CharField(label="Password", required=False, widget=forms.PasswordInput(render_value=False),
                                strip=False)
    password2 = forms.CharField(label="Confirm Password", required=False, widget=forms.PasswordInput(render_value=False),
                                strip=False)
    groups = forms.ModelMultipleChoiceField(label="Roles", queryset=Group.objects.order_by("name"), required=False,
                                            widget=forms.CheckboxSelectMultiple)
    is_active = forms.BooleanField(label="Active (can log in)", required=False, initial=True)
    is_staff = forms.BooleanField(label="Can open the Administration pages", required=False)
    is_superuser = forms.BooleanField(label="Superuser (all rights)", required=False)

    def __init__(self, *a, instance=None, me=None, **kw):
        super().__init__(*a, **kw)
        self.instance = instance
        self.fields["emp_id"].choices = lov_choices("hrm_emp")
        self.fields["emp_id"].widget.attrs.update({"class": "custom-select", "data-lov": "1"})
        for n in ("username", "email", "password1", "password2"):
            self.fields[n].widget.attrs["class"] = "form-control"
        self.fields["password1"].widget.attrs["autocomplete"] = "new-password"
        self.fields["password2"].widget.attrs["autocomplete"] = "new-password"
        if instance is None:
            self.fields["password1"].required = self.fields["password2"].required = True
        if not (me and me.is_superuser):
            del self.fields["is_superuser"]

    def clean_username(self):
        u = self.cleaned_data["username"].strip()
        qs = User.objects.filter(username__iexact=u)
        if self.instance:
            qs = qs.exclude(pk=self.instance.pk)
        if qs.exists():
            raise ValidationError("This user name is already used.")
        return u

    def clean_emp_id(self):
        e = self.cleaned_data["emp_id"]
        qs = H.HrmUserEmployee.objects.filter(emp_id=e)
        if self.instance:
            qs = qs.exclude(user=self.instance)
        other = qs.select_related("user").first()
        if other:
            raise ValidationError(f"This employee already has the user {other.user.username}.")
        return e

    def clean(self):
        cd = super().clean()
        p1, p2 = cd.get("password1"), cd.get("password2")
        if p1 or p2:
            if p1 != p2:
                self.add_error("password2", "The two passwords are not the same.")
            else:
                try:
                    validate_password(p1, self.instance)
                except ValidationError as e:
                    self.add_error("password1", e)
        return cd


@login_required
def users(request):
    """Administration > Users: every user with the employee it belongs to"""
    if not _can_manage_users(request.user):
        messages.error(request, "You have no right to manage users.")
        return redirect("/")
    q = request.GET.get("q", "").strip()
    links = dict(H.HrmUserEmployee.objects.values_list("user_id", "emp_id"))
    emps = {e.emp_id: e for e in H.HrmEmployee.objects.filter(emp_id__in=set(links.values()))}
    qs = User.objects.prefetch_related("groups").order_by("username")
    if q:
        hit = H.HrmEmployee.objects.filter(Q(ename__icontains=q) | Q(emp_display_id__icontains=q)).values_list("emp_id", flat=True)
        ids = [u for u, e in links.items() if e in set(hit)]
        qs = qs.filter(Q(username__icontains=q) | Q(first_name__icontains=q) | Q(pk__in=ids))
    page = Paginator(qs, 40).get_page(request.GET.get("page"))
    rows = [{"u": u, "emp": EID.label(emps.get(links.get(u.pk))) if links.get(u.pk) else "",
             "groups": ", ".join(g.name for g in u.groups.all())} for u in page.object_list]
    return render(request, "hrm/users.html", {"rows": rows, "page": page, "q": q})


@login_required
def user_edit(request, pk=None):
    """create a user for an employee (user name = Employee ID) or change one"""
    if not _can_manage_users(request.user):
        messages.error(request, "You have no right to manage users.")
        return redirect("/")
    inst = get_object_or_404(User, pk=pk) if pk else None
    if inst and inst.is_superuser and not request.user.is_superuser:
        messages.error(request, "Only a superuser can change a superuser.")
        return redirect("hrm:users")
    link = H.HrmUserEmployee.objects.filter(user=inst).first() if inst else None
    initial = {"is_active": True}
    if inst:
        initial = {"emp_id": link.emp_id if link else None, "username": inst.username, "email": inst.email,
                   "groups": inst.groups.all(), "is_active": inst.is_active, "is_staff": inst.is_staff,
                   "is_superuser": inst.is_superuser}
    form = UserForm(request.POST or None, instance=inst, me=request.user, initial=initial)
    if request.method == "POST" and form.is_valid():
        cd = form.cleaned_data
        emp = H.HrmEmployee.objects.filter(emp_id=cd["emp_id"]).first()
        with transaction.atomic():
            u = inst or User(username=cd["username"])
            u.username, u.email = cd["username"], cd.get("email") or ""
            if emp:
                u.first_name = (emp.ename or "")[:150]
            u.is_active, u.is_staff = cd.get("is_active", False), cd.get("is_staff", False)
            if "is_superuser" in cd:
                u.is_superuser = cd["is_superuser"]
            if cd.get("password1"):
                u.set_password(cd["password1"])
            u.save()
            u.groups.set(cd.get("groups") or [])
            H.HrmUserEmployee.objects.update_or_create(user=u, defaults={"emp_id": cd["emp_id"]})
        messages.success(request, f"User {u.username} saved for {EID.label(emp)}.")
        return redirect("hrm:users")
    return render(request, "hrm/user_form.html", {"form": form, "inst": inst})
