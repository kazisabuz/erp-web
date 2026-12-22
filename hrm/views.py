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
    if not request.user.has_perm("hrm.change_hrmsalarysheet") and not request.user.is_superuser:
        if not request.user.is_staff:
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
