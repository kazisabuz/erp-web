"""
HRM (Oracle schema HRM): the HR_Management_System payroll forms (menu MENU.mmb) first, then the older HRM forms
(menu_HRM.mmb) that the payroll system does not have.

The tables are the current Oracle HRM schema (HRM_TABLE.sql, hrm/models.py). The .fmb files in
HR_Management_System\\FORM are older than that schema (2006-07: EMPLOYEE had FIRST_NAME/LAST_NAME, DESIGNATION,
LINE_INFO, BANK, FLOOR ...), so every form here is built on the table the current schema has for it, in the menu
order of MENU.mmb. Menu items whose table no longer exists in the HRM schema are listed in PROJECT_NOTES.md.

Logic carried over (Oracle triggers / procedures):
  * PRE-INSERT: id := NVL(MAX(id),0)+1 on every table with a numeric key (ATTND_SEQ, SAL_SEQ ... for the rest)
  * EMPLOYEE: the current designation / gross / shift / unit-dept-section-line start as the joining values
  * TRANSFER: the "from" values are taken from the employee; the employee gets the "to" values (new transfers)
  * INCREAMENT: old gross from the employee, new gross = old + increment; the employee gets the new gross
  * ATTENDANCE: barcode and shift from the employee (PROC_INSERT_ATTENDANCE)
  * LEAVE_REGISTER: days (half days count 0.5, FUNC_TOTAL_LEAVE)
  * old HRM: training history, evaluation totals, loan balance, promotion previous designation
Setup forms are in the HRM menu > Setup.
"""
import datetime as dt
from decimal import Decimal

from django.db.models import Max, Q

from factory.screen_defs import _lov, _name
from sales import screens as S
from sales.screens import Child, Screen, dec, next_code, next_number, register

from . import empid as E
from . import models as H

G = "HRM"
MD = "HRM · Setup"
YN = [("Y", "Yes"), ("N", "No")]
ON = [("G", "Gross"), ("B", "Basic")]
WEEK = ["SAT", "SUN", "MON", "TUE", "WED", "THU", "FRI"]
MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October",
          "November", "December"]


def _mon_years():
    """MONTH_YEAR / MON_YEAR / MONTH_OF_PAY values as the procedures write them: MM-YYYY (36 months back)."""
    t = dt.date.today().replace(day=1)
    out = []
    for i in range(-2, 36):
        y, m = divmod(t.year * 12 + t.month - 1 - i, 12)
        out.append((f"{m + 1:02d}-{y}", f"{m + 1:02d}-{y}"))
    return out


def _udsl_names():
    """UNIT_DEPT_SECTION_LINE id -> 'Unit / Department / Section / Line'."""
    unit = dict(H.HrmUnit.objects.values_list("unit_no", "name"))
    dept = dict(H.HrmDept.objects.values_list("dept_no", "dname"))
    sec = dict(H.HrmSection.objects.values_list("section_id", "section_name"))
    line = dict(H.HrmLine.objects.values_list("line_id", "line_name"))
    ud = {r[0]: (r[1], r[2]) for r in H.HrmUnitDept.objects.values_list("unit_dept_no", "unit_no", "dept_no")}
    uds = {r[0]: (r[1], r[2]) for r in H.HrmUnitDeptSection.objects.values_list("unit_dept_sec_id", "unit_dept_no", "section_id")}
    out = {}
    for i, s_id, l_id in H.HrmUnitDeptSectionLine.objects.values_list("unit_dept_sec_line_id", "unit_dept_sec_id", "line_id"):
        u_d, sec_id = uds.get(s_id, (None, None))
        u, d = ud.get(u_d, (None, None))
        out[i] = " / ".join(x or "-" for x in (unit.get(u), dept.get(d), sec.get(sec_id), line.get(l_id)))
    return out


def _uds_names():
    unit = dict(H.HrmUnit.objects.values_list("unit_no", "name"))
    dept = dict(H.HrmDept.objects.values_list("dept_no", "dname"))
    sec = dict(H.HrmSection.objects.values_list("section_id", "section_name"))
    ud = {r[0]: (r[1], r[2]) for r in H.HrmUnitDept.objects.values_list("unit_dept_no", "unit_no", "dept_no")}
    out = {}
    for i, u_d, s in H.HrmUnitDeptSection.objects.values_list("unit_dept_sec_id", "unit_dept_no", "section_id"):
        u, d = ud.get(u_d, (None, None))
        out[i] = " / ".join(x or "-" for x in (unit.get(u), dept.get(d), sec.get(s)))
    return out


def _emp_label(e):
    """Name (Employee ID) - see hrm/empid.py"""
    return E.label(e)


# --------------------------------------------------------------------------- lists of values
S.LOVS.update({
    # payroll (HR_Management_System)
    "hrm_emp": lambda: [(str(i), E.label_values(n, d, b, i)) for i, n, d, b in
                        H.HrmEmployee.objects.order_by("ename").values_list("emp_id", "ename", "emp_display_id", "barcode_no")],
    "hrm_desig": lambda: _lov(H.HrmDesig.objects.order_by("desig_name"), "desig_code", "desig_name"),
    "hrm_dept": lambda: _lov(H.HrmDept.objects.order_by("dname"), "dept_no", "dname"),
    "hrm_section": lambda: _lov(H.HrmSection.objects.order_by("section_name"), "section_id", "section_name"),
    "hrm_line": lambda: _lov(H.HrmLine.objects.order_by("line_name"), "line_id", "line_name"),
    "hrm_unit": lambda: _lov(H.HrmUnit.objects.order_by("name"), "unit_no", "name"),
    "hrm_unit_dept": lambda: [(str(i), f"{u} / {d} ({i})") for i, u, d in (
        (r.unit_dept_no, _name(H.HrmUnit, "unit_no", r.unit_no, "name"), _name(H.HrmDept, "dept_no", r.dept_no, "dname"))
        for r in H.HrmUnitDept.objects.order_by("unit_dept_no"))],
    "hrm_uds": lambda: sorted(((str(k), f"{v} ({k})") for k, v in _uds_names().items()), key=lambda x: x[1]),
    "hrm_udsl": lambda: sorted(((str(k), f"{v} ({k})") for k, v in _udsl_names().items()), key=lambda x: x[1]),
    "hrm_shift": lambda: _lov(H.HrmShift.objects.order_by("shift_no"), "shift_no", "shift"),
    "hrm_fiscal": lambda: _lov(H.HrmFiscalYear.objects.order_by("-start_date"), "fiscal_year_id",
                               lambda o: f"{o.start_date:%d-%m-%Y} to {o.end_date:%d-%m-%Y}" if o.start_date and o.end_date else ""),
    "hrm_holiday_type": lambda: _lov(H.HrmHolidayType.objects.order_by("type_name"), "holiday_type_id", "type_name"),
    "hrm_leave_type": lambda: _lov(H.HrmLeaveType.objects.order_by("leave_name"), "leave_type_id", "leave_name"),
    "hrm_leave_rule": lambda: _lov(H.HrmLeaveRule.objects.order_by("lv_rule_id"), "lv_rule_id",
                                   lambda o: _name(H.HrmLeaveType, "leave_type_id", o.leave_type_id, "leave_name")),
    "hrm_salary_rule": lambda: _lov(H.HrmSalaryRule.objects.order_by("rule_id"), "rule_id",
                                    lambda o: " ".join(x for x in (
                                        _name(H.HrmRecruitType, "rec_type_id", o.rec_type_id, "type_name"),
                                        _name(H.HrmRuleType, "type_rule_id", o.type_rule_id, "type_name"),
                                        f"from {o.effective_date:%d-%m-%Y}" if o.effective_date else "") if x)),
    "hrm_rule_type": lambda: _lov(H.HrmRuleType.objects.order_by("type_name"), "type_rule_id", "type_name"),
    "hrm_recruit": lambda: _lov(H.HrmRecruitType.objects.order_by("type_name"), "rec_type_id", "type_name"),
    "hrm_bonus_type": lambda: _lov(H.HrmBonus.objects.order_by("bonus_name"), "bonus_id", "bonus_name"),
    "hrm_bonus_cat": lambda: _lov(H.HrmBonusCategory.objects.order_by("name"), "bonus_category_id", "name"),
    "hrm_bonus_rule": lambda: _lov(H.HrmBonusRule.objects.order_by("-effective_date"), "bonus_rule_id",
                                   lambda o: f"{_name(H.HrmBonus, 'bonus_id', o.bonus_id, 'bonus_name')} {o.bonus_per or ''}%"),
    "hrm_incr_type": lambda: _lov(H.HrmIncreamentType.objects.order_by("type_name"), "incr_type_id", "type_name"),
    "hrm_district": lambda: _lov(H.HrmDistrict.objects.order_by("name"), "dis_id", "name"),
    "hrm_religion": lambda: _lov(H.HrmReligion.objects.order_by("rel_name"), "rel_id", "rel_name"),
    "hrm_destination": lambda: _lov(H.HrmDestination.objects.order_by("destination"), "des_id",
                                    lambda o: f"{o.destination or ''} {o.bus_name or ''}"),
    "hrm_level": lambda: _lov(H.HrmEmpLevel.objects.order_by("lvl_name"), "lvl_id", "lvl_name"),
    "hrm_response": lambda: _lov(H.HrmJobResponse.objects.order_by("res_name"), "response_id", "res_name"),
    "hrm_item": lambda: _lov(H.HrmItem.objects.order_by("item_name"), "item_id", "item_name"),
    "hrm_allow_setup": lambda: _lov(H.HrmAllowanceSetup.objects.order_by("allowance_name"), "allowance_id", "allowance_name"),
    "hrm_qual_type": lambda: _lov(H.HrmQualificationType.objects.order_by("qual_type_name"), "qual_type_id", "qual_type_name"),
    "hrm_qual": lambda: _lov(H.HrmQualification.objects.order_by("name"), "qual_id", "name"),
    "hrm_del_type": lambda: _lov(H.HrmDeleteType.objects.order_by("del_type_name"), "del_type_id", "del_type_name"),
    "hrm_desig_master": lambda: _lov(H.HrmDesigMaster.objects.order_by("dg_name"), "dg_id", "dg_name"),
    "hrm_leave_reg": lambda: _lov(H.HrmLeaveRegister.objects.order_by("-lv_sl_no")[:2000], "lv_sl_no",
                                  lambda o: f"{_name(H.HrmEmployee, 'emp_id', o.emp_id, 'ename')} "
                                            f"{o.leave_start_date:%d-%m-%Y}" if o.leave_start_date else ""),
    "hrm_mon_year": _mon_years,
    "hrm_month": lambda: [(m, m) for m in MONTHS],
    # older HRM tables (menu_HRM.mmb)
    "hrm_dept_info": lambda: _lov(H.HrmDeptInfo.objects.order_by("name"), "dept_code", "name"),
    "hrm_sec_info": lambda: _lov(H.HrmSecInfo.objects.order_by("name"), "sec_code", "name"),
    "hrm_unit_info": lambda: _lov(H.HrmUnitInfo.objects.order_by("name"), "unit_code", "name"),
    "hrm_desig_info": lambda: _lov(H.HrmDesigInfo.objects.order_by("name"), "desig_code", "name"),
    "hrm_leave": lambda: _lov(H.HrmLeaveInfo.objects.order_by("name"), "lv_code", "name"),
    "hrm_bonus": lambda: _lov(H.HrmBonusInfo.objects.order_by("name"), "bons_code", "name"),
    "hrm_allow": lambda: _lov(H.HrmAllownce.objects.order_by("name"), "alwnc_code", "name"),
    "hrm_eval": lambda: _lov(H.HrmEvalutionCrt.objects.order_by("name"), "eval_code", "name"),
    "hrm_holiday": lambda: _lov(H.HrmHolydayInfo.objects.order_by("hd_name"), "hd_code", "hd_name"),
    "hrm_train": lambda: _lov(H.HrmTrainType.objects.order_by("name"), "trn_code", "name"),
    "hrm_card": lambda: [(c, c) for c in H.HrmCardInfo.objects.order_by("card_no").values_list("card_no", flat=True) if c],
    "hrm_med_para": lambda: _lov(H.HrmMedicaleParamtr.objects.order_by("name"), "para_code", "name"),
    "hrm_eq_group": lambda: _lov(H.HrmEquipmentGroup.objects.order_by("name"), "group_code", "name"),
    "hrm_equipment": lambda: _lov(H.HrmOfficEquipment.objects.order_by("name"), "item_code", "name"),
    "hrm_exam": lambda: [(e, e) for e in sorted({x for x in H.HrmExamination.objects.values_list("exam", flat=True) if x})],
    "hrm_board": lambda: [(b, b) for b in sorted({x for x in H.HrmBoard.objects.values_list("bord_name", flat=True) if x})],
})
S.LOV_PARENT.update({   # older HRM: department -> its sections / designations, section -> its units
    "hrm_sec_info": ("hrm_dept_info", lambda: {str(c): str(d or "") for c, d in H.HrmSecInfo.objects.values_list("sec_code", "dept_code_code")}),
    "hrm_desig_info": ("hrm_dept_info", lambda: {str(c): str(d or "") for c, d in H.HrmDesigInfo.objects.values_list("desig_code", "dept_code_code")}),
    "hrm_unit_info": ("hrm_sec_info", lambda: {str(c): str(s or "") for c, s in H.HrmUnitInfo.objects.values_list("unit_code", "sec_code_code")}),
    "hrm_equipment": ("hrm_eq_group", lambda: {str(c): str(g or "") for c, g in H.HrmOfficEquipment.objects.values_list("item_code", "group_code_code")}),
})


def _eval_list():
    names = dict(H.HrmEmployee.objects.values_list("emp_id", "ename"))
    return [(e.tran_mst_id, f"{e.tran_mst_id} - {names.get(e.emp_code_code) or ''} "
             f"{e.tran_date.strftime('%d-%m-%Y') if e.tran_date else ''}".strip())
            for e in H.HrmEvaluaMst.objects.order_by("-tran_mst_id")]


def _advert_list():
    desig = dict(H.HrmDesigInfo.objects.values_list("desig_code", "name"))
    return [(a.tran_mst_id, f"{a.tran_mst_id} - {desig.get(a.desig_code_code) or ''} "
             f"{a.ad_date.strftime('%d-%m-%Y') if a.ad_date else ''}".strip())
            for a in H.HrmAdvetisementMst.objects.order_by("-tran_mst_id")]


S.LOVS.update({"hrm_evaluation": _eval_list, "hrm_advert": _advert_list})
# report parameters of the payroll / attendance reports: day, month (MM), year, active, yes/no
S.LOVS.update({
    "hrm_dd": lambda: [(f"{d:02d}", f"{d:02d}") for d in range(1, 32)],
    "hrm_mm": lambda: [(f"{i:02d}", f"{i:02d} - {m}") for i, m in enumerate(MONTHS, 1)],
    "hrm_yyyy": lambda: [(str(y), str(y)) for y in range(dt.date.today().year + 1, 1999, -1)],
    "hrm_active": lambda: [("Y", "Active"), ("N", "Inactive")],
    "hrm_yn": lambda: [("Y", "Yes"), ("N", "No")],
})

# column name -> list of values (payroll tables); EMP_CODE_CODE of the older HRM tables is the EMP_ID too
LOV_BY_FIELD = {
    "emp_id": "hrm_emp", "emp_code_code": "hrm_emp", "mgr": "hrm_emp",
    "desig_code": "hrm_desig", "curr_desig_code": "hrm_desig", "from_desig_code": "hrm_desig",
    "to_desig_code": "hrm_desig", "desig_id": "hrm_desig",
    "dept_no": "hrm_dept", "section_id": "hrm_section", "line_id": "hrm_line", "unit_no": "hrm_unit",
    "unit_dept_no": "hrm_unit_dept", "unit_dept_sec_id": "hrm_uds",
    "unit_dept_sec_line_id": "hrm_udsl", "curr_unit_dept_sec_line_id": "hrm_udsl",
    "from_unit_dept_sec_line_id": "hrm_udsl", "to_unit_dept_sec_line_id": "hrm_udsl", "curr_unit_dept_sec_line": "hrm_udsl",
    "shift_no": "hrm_shift", "curr_shift_no": "hrm_shift", "from_shift": "hrm_shift", "to_shift": "hrm_shift",
    "fiscal_year_id": "hrm_fiscal", "holiday_type_id": "hrm_holiday_type", "leave_type_id": "hrm_leave_type",
    "lv_rule_id": "hrm_leave_rule", "rule_id": "hrm_salary_rule", "type_rule_id": "hrm_rule_type",
    "rec_type_id": "hrm_recruit", "bonus_id": "hrm_bonus_type", "bonus_category_id": "hrm_bonus_cat",
    "bonus_rule_id": "hrm_bonus_rule", "incr_type_id": "hrm_incr_type", "dis_id": "hrm_district",
    "rel_id": "hrm_religion", "des_id": "hrm_destination", "lvl_id": "hrm_level", "curr_lvl_id": "hrm_level",
    "snr_lvl_id": "hrm_level", "response_id": "hrm_response", "item_id": "hrm_item",
    "allowance_id": "hrm_allow_setup", "qual_type_id": "hrm_qual_type", "qual_id": "hrm_qual",
    "del_type_id": "hrm_del_type", "dg_id": "hrm_desig_master", "lv_sl_no": "hrm_leave_reg",
    "month_year": "hrm_mon_year", "mon_year": "hrm_mon_year", "ex_ot_mon_year": "hrm_mon_year",
    "month_of_pay": "hrm_mon_year",
}
CHOICES_BY_FIELD = {
    "active": YN, "paid": YN, "pay": YN, "married": YN, "leave_start_half_day": YN, "leave_end_half_day": YN,
    "day_lock": YN, "work_in_all_unit": YN, "no_pay_for_pf": YN, "get_pf": YN, "get_ot": YN, "get_ex_ot": YN,
    "get_dearness": YN, "get_attnd_bonus": YN, "lv_with_pay": YN, "get_service_benefit": YN,
    "get_walfare_benefit": YN, "deduction": YN, "status": YN,
    "basic_on": ON, "hrent_per_on": ON, "bonus_on": ON, "deduction_on": ON, "week_day": WEEK,
}
LABELS = {
    "emp_id": "Employee", "emp_code_code": "Employee", "ename": "Name", "barcode_no": "Card / Barcode No",
    "desig_code": "Designation", "curr_desig_code": "Current Designation", "dept_no": "Department",
    "dname": "Department", "section_id": "Section", "line_id": "Line", "unit_no": "Unit",
    "unit_dept_sec_line_id": "Unit / Dept / Section / Line", "curr_unit_dept_sec_line_id": "Current Unit / Dept / Section / Line",
    "shift_no": "Shift", "curr_shift_no": "Current Shift", "fiscal_year_id": "Fiscal Year",
    "lv_rule_id": "Leave", "rule_id": "Salary Rule", "rec_type_id": "Employee Type", "bonus_id": "Bonus Type",
    "bonus_category_id": "Attendance Bonus Category", "incr_type_id": "Increment Type", "dis_id": "District",
    "rel_id": "Religion", "des_id": "Destination (Conveyance)", "lvl_id": "Level", "curr_lvl_id": "Current Level",
    "gross_sal": "Joining Gross", "curr_gross_sal": "Current Gross", "join_date": "Joining Date", "dob": "Date of Birth",
    "pre_add": "Present Address", "per_add": "Permanent Address", "month_year": "Month (MM-YYYY)",
    "mon_year": "Month (MM-YYYY)", "month_of_pay": "Month (MM-YYYY)", "ex_ot_mon_year": "Month (MM-YYYY)",
    "attendance_date": "Date", "in_time": "In Time", "out_time": "Out Time", "hrent": "House Rent",
    "med_allow": "Medical Allowance", "pf": "PF", "pf_per": "PF %", "bf": "B/F", "cf": "C/F",
    "ot_rate_per_hour": "OT Rate / Hour", "max_ot_rate_hr": "Max OT Rate / Hour", "ex_ot": "Extra OT",
    "bepza_code": "BEPZA Code", "dg_id": "Designation Group", "type_rule_id": "Rule Type", "des_id_": "",
}


def _label(f):
    return LABELS.get(f) or f.replace("_", " ").strip().title().replace("Id", "ID")


def _cols(model, exclude=()):
    """the table's columns for a grid: not id, pictures or the audit columns (created_on / created_by /
    ip_address, filled by core/audit.py) - only fields a form can change"""
    return [f.name for f in model._meta.concrete_fields if f.name != "id" and f.name not in exclude
            and f.get_internal_type() != "BinaryField" and getattr(f, "editable", True)]


def _key_number(model, key):
    f = model._meta.get_field(key)
    return (lambda o: next_code(model, key)) if f.get_internal_type() == "CharField" else (lambda o: next_number(model, key))


def _emp(emp_id):
    return H.HrmEmployee.objects.filter(emp_id=emp_id).first() if emp_id not in (None, "") else None


def _emp_name(field="emp_id"):
    return lambda o: E.label(_emp(getattr(o, field)))


def _emp_info(field="emp_id"):
    """the employee's designation and unit / department / section / line (POST-QUERY of the forms)"""
    def desig(o):
        e = _emp(getattr(o, field))
        return _name(H.HrmDesig, "desig_code", e.curr_desig_code, "desig_name") if e else ""

    def place(o):
        e = _emp(getattr(o, field))
        return _udsl_names().get(e.curr_unit_dept_sec_line_id, "") if e and e.curr_unit_dept_sec_line_id else ""
    return [("Designation", desig), ("Unit / Dept / Section / Line", place)]


def _grid(key, title, oracle, model, fields=None, exclude=(), labels=None, number=None, required=None, emp=None,
          order=None, icon="fas fa-list", group=G, readonly=None, lov=None, choices=None, filters=None, store=None):
    """an Oracle tabular block / table as an editable grid (number = key column, MAX+1 on save)"""
    fields = fields or _cols(model, exclude=set(exclude) | ({number} if number else set()))
    lab = {f: _label(f) for f in fields}
    lab.update(labels or {})
    s = Screen(
        key=key, title=title, oracle=oracle, model=model, mode="grid", fields=fields, labels=lab,
        required=required if required is not None else fields[:1],
        numbers={number: _key_number(model, number)} if number else {},
        grid_readonly=([("No", (lambda o, n=number: getattr(o, n)))] if number else [])
        + (readonly or []),          # the Employee box already shows card no + name
        grid_extra=5, order=order or ([f"-{number}"] if number else ["-pk"]), icon=icon, group=group,
        note="the number is given on save" if number else "")
    s.lov = {f: LOV_BY_FIELD[f] for f in fields if f in LOV_BY_FIELD}
    s.lov.update(lov or {})
    s.choices = {f: CHOICES_BY_FIELD[f] for f in fields if f in CHOICES_BY_FIELD and f not in s.lov}
    s.choices.update(choices or {})
    flt = list(filters or [])
    if emp:
        flt.append(("emp", "Employee", f"{emp}", "lov:hrm_emp"))
    if not flt:
        names = [f for f in fields if model._meta.get_field(f).get_internal_type() == "CharField"][:2]
        if names:
            flt.append(("q", "Search", [f"{n}__icontains" for n in names], "search"))
    s.grid_filters = flt
    s.store = store or {}
    return s


def _master(key, title, oracle, model, fields, labels=None, children=(), key_field=None, required=None, emp=None,
            icon="fas fa-file-alt", readonly=None, lov=None, choices=None, list_fields=None, group=G, **kw):
    lab = {f: _label(f) for f in fields}
    lab.update(labels or {})
    s = Screen(
        key=key, title=title, oracle=oracle, model=model, fields=fields, labels=lab,
        lov={**{f: LOV_BY_FIELD[f] for f in fields if f in LOV_BY_FIELD}, **(lov or {})},
        required=required or [], key_field=key_field, key_label="No",
        children=list(children), icon=icon, group=group, badge=key_field, badge_label="No",
        readonly=(_emp_info(emp) if emp else []) + (readonly or []),
        list_columns=([("No", key_field)] if key_field else []) + [(lab.get(f, f), f) for f in (list_fields or fields[:3])]
        + ([("Employee", _emp_name(emp))] if emp else []),
        order=[f"-{key_field}"] if key_field else ["-pk"], **kw)
    s.choices = {**{f: CHOICES_BY_FIELD[f] for f in fields if f in CHOICES_BY_FIELD and f not in s.lov}, **(choices or {})}
    if key_field:
        s.new_key = _key_number(model, key_field)
    return s


def _child(model, prefix, title, link="emp_id", parent_key="emp_id", fields=None, exclude=(), auto_id=None,
           labels=None, lov=None, choices=None):
    fields = fields or _cols(model, exclude=set(exclude) | {link} | ({auto_id} if auto_id else set()))
    lab = {f: _label(f) for f in fields}
    lab.update(labels or {})
    c = Child(model, prefix, title, parent_key=parent_key, link=link, fields=fields, labels=lab,
              lov={**{f: LOV_BY_FIELD[f] for f in fields if f in LOV_BY_FIELD}, **(lov or {})},
              choices={**{f: CHOICES_BY_FIELD[f] for f in fields if f in CHOICES_BY_FIELD}, **(choices or {})})
    if auto_id:
        c.auto_id = auto_id
    return c


# =========================================================================== Setup (-> Master Data, 13. HRM Setup)
register(
    _grid("hrm_bonus_type", "Bonus Type", "BONUS_TYPE.fmx", H.HrmBonus, number="bonus_id", group=MD, icon="fas fa-gift"),
    _grid("hrm_company", "Company", "COMPANY.fmx", H.HrmCompanyInfo,
          ["name", "comp_sort", "address", "phone", "fax", "email", "fac_addr", "fac_phone", "fac_email", "com_id"],
          labels={"name": "Company Name", "comp_sort": "Short Name (PI / L/C)", "fac_addr": "Factory Address",
                  "fac_phone": "Factory Phone", "fac_email": "Factory Email", "com_id": "Company ID"},
          required=["name"], group=MD, icon="fas fa-building"),
    _grid("hrm_dept", "Department", "DEPT.fmx", H.HrmDept, number="dept_no", required=["dname"], group=MD,
          icon="fas fa-sitemap"),
    _grid("hrm_desig", "Designation", "DESIG.fmx", H.HrmDesig, ["desig_code", "desig_name", "short_name", "dg_id",
          "rule_id", "min_amount", "max_amount"], required=["desig_code", "desig_name"], group=MD, icon="fas fa-id-badge",
          labels={"desig_code": "Code", "desig_name": "Designation", "min_amount": "Min Gross", "max_amount": "Max Gross"}),
    _grid("hrm_district", "District", "DISTRICT.fmx", H.HrmDistrict, number="dis_id", required=["name"], group=MD,
          icon="fas fa-map-marker-alt"),
    _grid("hrm_emp_type", "Employee Type", "EMP_TYPE.fmx", H.HrmRecruitType, number="rec_type_id", group=MD,
          icon="fas fa-user-tag", labels={"type_name": "Employee Type"}),
    _grid("hrm_fiscal_year", "Fiscal Year", "FISCAL_YEAR.fmx", H.HrmFiscalYear, number="fiscal_year_id",
          required=["start_date", "end_date"], group=MD, icon="fas fa-calendar"),
    _grid("hrm_holiday_type", "Holiday Type", "HOLIDAY_TYPE.fmx", H.HrmHolidayType, number="holiday_type_id",
          group=MD, icon="fas fa-calendar-day"),
    _grid("hrm_holiday", "Holiday Setup", "HOLIDAY.fmx", H.HrmHoliday, number="holiday_sl_no",
          required=["fiscal_year_id", "holiday_type_id", "holiday_from_date", "holiday_end_date"], group=MD,
          icon="fas fa-umbrella-beach", order=["-holiday_from_date"],
          readonly=[("Days", lambda o: ((o.holiday_end_date - o.holiday_from_date).days + 1)
                     if o.holiday_from_date and o.holiday_end_date else "")],
          store={"month": lambda o: o.month or (o.holiday_from_date.strftime("%b").upper() if o.holiday_from_date else "")}),
    _grid("hrm_incr_type", "Increment Type", "INCREMENT_TYPE.fmx", H.HrmIncreamentType, number="incr_type_id",
          group=MD, icon="fas fa-arrow-up"),
    _grid("hrm_leave_type", "Leave Type", "LEAVE_TYPE.fmx", H.HrmLeaveType, number="leave_type_id", group=MD,
          icon="fas fa-plane-departure"),
    _grid("hrm_religion", "Religion", "RELIGION.fmx", H.HrmReligion, number="rel_id", group=MD, icon="fas fa-pray"),
    _grid("hrm_section", "Section", "SECTION.fmx", H.HrmSection, number="section_id", group=MD, icon="fas fa-stream"),
    _grid("hrm_line", "Line", "LINE.fmx", H.HrmLine, number="line_id", group=MD, icon="fas fa-grip-lines"),
    _grid("hrm_unit", "Unit", "MASTER.fmx", H.HrmUnit, number="unit_no", group=MD, icon="fas fa-industry"),
    _grid("hrm_unit_dept", "Unit - Department", "MASTER.fmx", H.HrmUnitDept, number="unit_dept_no",
          required=["unit_no", "dept_no"], group=MD, icon="fas fa-project-diagram"),
    _grid("hrm_unit_dept_sec", "Unit - Department - Section", "MASTER.fmx", H.HrmUnitDeptSection,
          number="unit_dept_sec_id", required=["unit_dept_no", "section_id"], group=MD, icon="fas fa-project-diagram"),
    _grid("hrm_unit_dept_sec_line", "Unit - Department - Section - Line", "MASTER.fmx", H.HrmUnitDeptSectionLine,
          number="unit_dept_sec_line_id", required=["unit_dept_sec_id", "line_id"], group=MD,
          icon="fas fa-project-diagram"),
    _grid("hrm_shift", "Shift", "SHIFT.fmx", H.HrmShift, number="shift_no", required=["shift"], group=MD,
          icon="fas fa-clock",
          labels={"shift_start_time": "Shift Start", "shift_end_time": "Shift End", "ot_time_start": "OT Start",
                  "ot_time_end": "OT End (Extra OT after)", "extra_ot_end_time": "Extra OT End",
                  "max_ot": "Max OT (hours)", "gap_time": "Grace (minutes)", "morning_ot": "Morning OT Before"}),
    _grid("hrm_desig_master", "Designation Group", "MASTER.fmx", H.HrmDesigMaster, number="dg_id", group=MD,
          icon="fas fa-layer-group"),
    _grid("hrm_qual_type", "Qualification Type", "MASTER.fmx", H.HrmQualificationType, number="qual_type_id",
          group=MD, icon="fas fa-graduation-cap"),
    _grid("hrm_qualification", "Qualification", "MASTER.fmx", H.HrmQualification, number="qual_id", group=MD,
          icon="fas fa-graduation-cap"),
    _grid("hrm_destination", "Destination (Conveyance)", "MASTER.fmx", H.HrmDestination, number="des_id",
          group=MD, icon="fas fa-bus"),
    _grid("hrm_level", "Employee Level", "MASTER.fmx", H.HrmEmpLevel, number="lvl_id", group=MD,
          icon="fas fa-signal"),
    _grid("hrm_job_response", "Job Responsibility", "MASTER.fmx", H.HrmJobResponse, number="response_id",
          group=MD, icon="fas fa-tasks"),
    _grid("hrm_item", "Item", "MASTER.fmx", H.HrmItem, number="item_id", group=MD, icon="fas fa-box"),
    _grid("hrm_allow_setup", "Allowance Setup", "MASTER.fmx", H.HrmAllowanceSetup, number="allowance_id",
          group=MD, icon="fas fa-plus-circle"),
    _grid("hrm_ded_setup", "Deduction Setup", "MASTER.fmx", H.HrmDeductionSetup, number="deduction_id",
          group=MD, icon="fas fa-minus-circle"),
    _grid("hrm_bonus_cat", "Attendance Bonus Category", "MASTER.fmx", H.HrmBonusCategory,
          number="bonus_category_id", group=MD, icon="fas fa-award"),
    _grid("hrm_delete_type", "Separation (Delete) Type", "MASTER.fmx", H.HrmDeleteType, number="del_type_id",
          group=MD, icon="fas fa-user-slash"),
    _grid("hrm_service_benefit", "Service Benefit", "MASTER.fmx", H.HrmServiceBenefit, number="sb_id",
          group=MD, icon="fas fa-hand-holding-heart"),
    _grid("hrm_walfare_benefit", "Welfare Benefit", "MASTER.fmx", H.HrmWalfareBenefit, number="wb_id",
          group=MD, icon="fas fa-hands-helping"),
    _grid("hrm_rule_type", "Rule Type", "LEAVE_RULE.fmx", H.HrmRuleType, number="type_rule_id", group=MD,
          icon="fas fa-list-ol"),
)

# =========================================================================== Rule setup
register(
    _master("hrm_salary_rule", "Salary Rule", "SALARY_RULE.fmx", H.HrmSalaryRule,
            _cols(H.HrmSalaryRule, exclude={"rule_id"}), key_field="rule_id", required=["basic_per", "effective_date"],
            labels={"basic_per": "Basic % of Gross", "hrent_per": "House Rent %", "hrent_per_on": "House Rent On",
                    "working_hour": "Working Hours / Day", "working_days": "Working Days / Month",
                    "attnd_bon_ded_amt_one": "Attendance Bonus Cut (1 day)",
                    "attnd_bon_ded_amt_two": "Attendance Bonus Cut (2 days)",
                    "consider_attnd_days": "Attendance Bonus: Present Days", "prod_hour": "Production Hour",
                    "absent_adjust_days": "Absent Adjust Days", "no_pay_for_pf": "PF on Basic less Absent"},
            list_fields=["rec_type_id", "basic_per", "effective_date"], icon="fas fa-balance-scale", group=G),
    _grid("hrm_bonus_rule", "Bonus Rule", "BONUS_RULE.fmx", H.HrmBonusRule, number="bonus_rule_id",
          required=["bonus_id", "bonus_per", "bonus_on"], icon="fas fa-gift",
          labels={"bonus_per": "Bonus %", "max_service_perion": "Min Service (months)"}),
    _grid("hrm_leave_rule", "Leave Rule", "LEAVE_RULE.fmx", H.HrmLeaveRule, number="lv_rule_id",
          required=["leave_type_id"], icon="fas fa-book"),
)


# =========================================================================== Employee
def _emp_store_curr(o):
    """new employee: the current designation / gross / shift / place start as the joining values"""
    o.curr_desig_code = o.curr_desig_code or o.desig_code
    o.curr_gross_sal = o.curr_gross_sal if o.curr_gross_sal is not None else o.gross_sal
    o.curr_shift_no = o.curr_shift_no or o.shift_no
    o.curr_unit_dept_sec_line_id = o.curr_unit_dept_sec_line_id or o.unit_dept_sec_line_id
    o.curr_lvl_id = o.curr_lvl_id or o.lvl_id
    o.curr_desig_date = o.curr_desig_date or o.join_date
    o.curr_unit_trns_date = o.curr_unit_trns_date or o.join_date
    o.curr_shift_trans_date = o.curr_shift_trans_date or o.join_date
    return o.active or "Y"


def _barcode_check(form, sets, obj):
    """UK_BARCODE_ACTIVE: one active employee per card / barcode"""
    cd = getattr(form, "cleaned_data", {}) or {}
    bc, active = (cd.get("barcode_no") or "").strip(), cd.get("active") or "Y"
    if bc and active == "Y":
        qs = H.HrmEmployee.objects.filter(barcode_no=bc, active="Y")
        if obj is not None and obj.pk:
            qs = qs.exclude(pk=obj.pk)
        if qs.exists():
            return [f"Card / barcode {bc} is already used by an active employee."]
    return []


def _age(o):
    if not getattr(o, "dob", None):
        return ""
    t, b = dt.date.today(), o.dob
    y, m, d = t.year - b.year, t.month - b.month, t.day - b.day
    if d < 0:
        m, d = m - 1, d + 30
    if m < 0:
        y, m = y - 1, m + 12
    return f"{y} Y {m} M {d} D"


def _old_child(model, prefix, title, fields, labels, lov=None):
    """older HRM personal tables (EMP_CODE_CODE = EMP_ID)"""
    return Child(model, prefix, title, parent_key="emp_id", link="emp_code_code", fields=fields, labels=labels,
                 lov=lov or {})


EMP_FIELDS = ["emp_display_id", "barcode_no", "ename", "nick_name", "father_name", "mother_name", "gender", "married", "dob",
              "nationality", "rel_id", "dis_id", "pre_add", "per_add", "phone1", "phone2", "proximiry_card",
              "bepza_code", "rec_type_id", "emp_type_id", "join_date", "job_confirm_date", "tmp_period",
              "desig_code", "gross_sal", "shift_no", "unit_dept_sec_line_id", "lvl_id",
              "curr_desig_code", "curr_desig_date", "curr_gross_sal", "curr_shift_no", "curr_shift_trans_date",
              "curr_unit_dept_sec_line_id", "curr_unit_trns_date", "curr_lvl_id", "mgr", "week_day",
              "get_ot", "get_ex_ot", "get_pf", "opening_pf", "bonus_category_id", "allowance_id", "allow_amount",
              "des_id", "work_in_all_unit", "active", "inactive_date"]

register(Screen(
    key="hrm_employee", title="Employee Information", oracle="EMPLOYEE.fmx / EMPLOYEE_HR.fmx", model=H.HrmEmployee,
    fields=EMP_FIELDS, labels={**{f: _label(f) for f in EMP_FIELDS},
                               "tmp_period": "Probation (months)", "emp_type_id": "Employee Type No",
                               "week_day": "Weekly Holiday", "proximiry_card": "Proximity Card",
                               "allow_amount": "Regular Allowance", "mgr": "Reports To", "nick_name": "Nick Name"},
    lov={f: LOV_BY_FIELD[f] for f in EMP_FIELDS if f in LOV_BY_FIELD},
    choices={f: CHOICES_BY_FIELD[f] for f in EMP_FIELDS if f in CHOICES_BY_FIELD},
    required=["ename", "barcode_no", "join_date", "desig_code", "gross_sal"],
    key_field="emp_id", key_label="Emp No", badge="emp_display_id", badge_label="ID",
    display=["emp_display_id"],        # Employee ID is given on save (Employee ID Setting), never typed
    new_key=lambda o: next_number(H.HrmEmployee, "emp_id"),
    store={"active": _emp_store_curr, "emp_display_id": lambda o: (o.emp_display_id or "").strip() or E.next_id()},
    clean=_barcode_check,
    readonly=[("Age", _age),
              ("Current Place", lambda o: _udsl_names().get(o.curr_unit_dept_sec_line_id, "") if o.curr_unit_dept_sec_line_id else "")],
    children=[
        _child(H.HrmEmpQualification, "qual", "Qualification"),
        _child(H.HrmEmpExperience, "exp", "Experience", auto_id="exp_id"),
        _child(H.HrmOpeningLeave, "opleave", "Opening Leave"),
        _child(H.HrmEmpInactive, "inactive", "Inactive Periods", auto_id="inactive_id"),
        _child(H.HrmEmpResponse, "resp", "Responsibilities"),
        _child(H.HrmItemDetail, "items", "Items Given", auto_id="item_det_id"),
        _old_child(H.HrmFamilyInfo, "family", "Family", ["father_name", "mother_name", "husbnd_wf", "number_sp"],
                   {"father_name": "Father", "mother_name": "Mother", "husbnd_wf": "Husband / Wife", "number_sp": "Children"}),
        _old_child(H.HrmNomenee, "nominee", "Nominee", ["name", "relation", "phone"],
                   {"name": "Name", "relation": "Relation", "phone": "Phone"}),
        _old_child(H.HrmEduQualification, "edu", "Education (HR)",
                   ["name_of_exam", "speciality", "board", "result", "pass_yr", "out_of"],
                   {"name_of_exam": "Examination", "speciality": "Speciality", "board": "Board / University",
                    "result": "Result", "pass_yr": "Passing Year", "out_of": "Out Of"},
                   lov={"name_of_exam": "hrm_exam", "board": "hrm_board"}),
        _old_child(H.HrmTraining, "training", "Training History", ["name", "type", "category"],
                   {"name": "Training", "type": "Type", "category": "Category"}),
        _old_child(H.HrmMadicale, "medical", "Medical", ["para_code_code", "value"],
                   {"para_code_code": "Parameter", "value": "Value"}, lov={"para_code_code": "hrm_med_para"}),
    ],
    list_columns=[("Employee ID", "emp_display_id"), ("Name", "ename"), ("Card No", "barcode_no"),
                  ("Designation", lambda o: _name(H.HrmDesig, "desig_code", o.curr_desig_code, "desig_name")),
                  ("Joining Date", "join_date"), ("Gross", "curr_gross_sal"), ("Active", "active")],
    search=["ename__icontains", "emp_display_id__icontains", "barcode_no__icontains", "phone1__icontains"],
    order=["emp_id"],
    icon="fas fa-user-tie", group=G,
))


# =========================================================================== Payroll menu
def _attendance_store(o):
    """PROC_INSERT_ATTENDANCE: barcode and shift of the employee"""
    e = _emp(o.emp_id)
    if e:
        o.shift_no = o.shift_no or e.curr_shift_no or e.shift_no
    return (e.barcode_no if e else None) or o.barcode_no


def _attn_dup(form, sets, obj):
    errs, seen = [], set()
    for f in getattr(sets.get("rows"), "forms", []):
        cd = getattr(f, "cleaned_data", None) or {}
        if cd.get("DELETE") or not cd.get("emp_id") or not cd.get("attendance_date"):
            continue
        k = (cd["emp_id"], cd["attendance_date"])
        if k in seen:
            errs.append(f"Employee {cd['emp_id']} twice on {cd['attendance_date']:%d-%m-%Y}.")
        seen.add(k)
        qs = H.HrmAttendance.objects.filter(emp_id=k[0], attendance_date=k[1])
        if f.instance.pk:
            qs = qs.exclude(pk=f.instance.pk)
        if qs.exists():
            errs.append(f"Attendance of employee {k[0]} on {k[1]:%d-%m-%Y} is already entered.")
    return errs


def _transfer_store(o):
    """TRANSFER: 'from' values from the employee; a new transfer moves the employee"""
    e = _emp(o.emp_id)
    if e and o.pk is None:
        o.from_desig_code = o.from_desig_code or e.curr_desig_code
        o.from_shift = o.from_shift or e.curr_shift_no
        o.from_unit_dept_sec_line_id = o.from_unit_dept_sec_line_id or e.curr_unit_dept_sec_line_id
        o.old_gross_sal = o.old_gross_sal if o.old_gross_sal is not None else e.curr_gross_sal
        o.old_desig_date, o.old_unit_trns_date = e.curr_desig_date, e.curr_unit_trns_date
        o.old_shift_trans_date = e.curr_shift_trans_date
        upd = {}
        if o.to_desig_code:
            upd.update(curr_desig_code=o.to_desig_code, curr_desig_date=o.transfer_date)
        if o.to_shift:
            upd.update(curr_shift_no=o.to_shift, curr_shift_trans_date=o.transfer_date)
        if o.to_unit_dept_sec_line_id:
            upd.update(curr_unit_dept_sec_line_id=o.to_unit_dept_sec_line_id, curr_unit_trns_date=o.transfer_date)
        if o.new_gross_sal is not None:
            upd.update(curr_gross_sal=o.new_gross_sal)
        if upd:
            H.HrmEmployee.objects.filter(pk=e.pk).update(**upd)
    return o.from_desig_code


def _increment_store(o):
    """INCREAMENT: old gross = employee's current gross, new = old + increment; the employee gets the new gross"""
    e = _emp(o.emp_id)
    if e and o.pk is None:
        if o.old_gross is None:
            o.old_gross = e.curr_gross_sal
        if o.new_gross is None and o.incr_amount is not None:
            o.new_gross = dec(o.old_gross) + dec(o.incr_amount)
        if o.actual_incr_amount is None and o.new_gross is not None:
            o.actual_incr_amount = dec(o.new_gross) - dec(o.old_gross)
        o.unit_dept_sec_line_id = o.unit_dept_sec_line_id or e.curr_unit_dept_sec_line_id
        if o.new_gross is not None:
            H.HrmEmployee.objects.filter(pk=e.pk).update(curr_gross_sal=o.new_gross)
    return o.old_gross


def _leave_days(o):
    """FUNC_TOTAL_LEAVE: days from start to end, a half day at either end counts 0.5"""
    if not (o.leave_start_date and o.leave_end_date):
        return ""
    d = Decimal((o.leave_end_date - o.leave_start_date).days + 1)
    if o.leave_start_half_day == "Y":
        d -= Decimal("0.5")
    if o.leave_end_half_day == "Y" and o.leave_end_date != o.leave_start_date:
        d -= Decimal("0.5")
    return d


EMPF = [("emp", "Employee", "emp_id", "lov:hrm_emp")]
MONF = [("mon", "Month", "month_year", "lov:hrm_mon_year")]

register(
    _grid("hrm_daily_attendance", "Daily Attendance", "DAILY_ATTENDANCE.fmx", H.HrmAttendance,
          ["attendance_date", "emp_id", "in_time", "out_time", "shift_no", "day_lock"], number="attendance_no",
          required=["attendance_date", "emp_id"], icon="fas fa-user-clock", order=["-attendance_date", "emp_id"],
          filters=[("date", "Date", "attendance_date", "date")] + EMPF,
          readonly=[("Card No", lambda o: o.barcode_no)], store={"barcode_no": _attendance_store}),
    _grid("hrm_increment", "Increment", "INCREAMENT.fmx", H.HrmIncreament,
          ["incr_date", "emp_id", "incr_type_id", "incr_amount", "old_gross", "new_gross", "actual_incr_amount"],
          number="incr_id", required=["incr_date", "emp_id", "incr_amount"], emp="emp_id", icon="fas fa-arrow-up",
          order=["-incr_date"], store={"old_gross": _increment_store}),
    _grid("hrm_monthly_attendance", "Monthly Attendance", "MONTHLY_ATTENDANCE.fmx", H.HrmAttendance,
          ["emp_id", "attendance_date", "in_time", "out_time", "shift_no", "day_lock"], number="attendance_no",
          required=["attendance_date", "emp_id"], icon="fas fa-calendar-alt", order=["emp_id", "attendance_date"],
          filters=EMPF + [("from", "From", "attendance_date__gte", "date"), ("to", "To", "attendance_date__lte", "date")],
          store={"barcode_no": _attendance_store}),
    _grid("hrm_ml_info", "Info To HR before ML", "ML_INFO.fmx", H.HrmMlInfo, ["emp_id", "info_date", "remarks", "leave_id"],
          number="ml_info_id", required=["emp_id", "info_date"], emp="emp_id", icon="fas fa-baby",
          labels={"leave_id": "Leave No"}),
    _grid("hrm_paid_salary", "Paid Salary", "UPDATE_SALARY.fmx", H.HrmSalarySheet, ["paid"], required=[],
          icon="fas fa-check-double", order=["-sheet_id"],
          filters=[("mon", "Month", "month_of_pay", "lov:hrm_mon_year"), ("emp", "Employee", "emp_id", "lov:hrm_emp")],
          readonly=[("Month", lambda o: o.month_of_pay), ("Employee", _emp_name("emp_id")),
                    ("Net Wages", lambda o: o.net_wages), ("Total Payment", lambda o: o.total_payment)]),
    _grid("hrm_other_allowance", "Other Allowance", "OTHER_ALLOWANCE.fmx", H.HrmOtherAllowance,
          ["month_year", "emp_id", "amount", "remarks"], required=["month_year", "emp_id", "amount"],
          icon="fas fa-plus-circle", filters=MONF + EMPF, order=["-month_year", "emp_id"]),
    _grid("hrm_responsibility", "Responsibility", "EMP_RESPONSE.fmx", H.HrmEmpResponse,
          ["emp_id", "response_id", "res_date"], required=["emp_id", "response_id"], emp="emp_id",
          icon="fas fa-tasks"),
    _grid("hrm_transfer", "Transfer", "TRANSFER.fmx", H.HrmTransfer,
          ["transfer_date", "emp_id", "transfer_type", "to_desig_code", "to_unit_dept_sec_line_id", "to_shift",
           "new_gross_sal", "from_desig_code", "from_unit_dept_sec_line_id", "from_shift", "old_gross_sal"],
          number="transfer_id", required=["transfer_date", "emp_id"], emp="emp_id", icon="fas fa-exchange-alt",
          order=["-transfer_date"], choices={"transfer_type": ["Designation", "Department", "Section", "Line",
                                                              "Shift", "Unit", "Promotion"]},
          store={"from_desig_code": _transfer_store}),
    _grid("hrm_shift_transfer", "Employee Current Shift", "SHIFT_TRANSFER.fmx", H.HrmEmployee,
          ["curr_shift_no", "curr_shift_trans_date"], required=[], icon="fas fa-random", order=["emp_id"],
          filters=[("q", "Name / Card", ["ename__icontains", "emp_display_id__icontains", "barcode_no__icontains"], "search"),
                   ("shift", "Shift", "curr_shift_no", "lov:hrm_shift"),
                   ("place", "Unit / Dept / Section / Line", "curr_unit_dept_sec_line_id", "lov:hrm_udsl")],
          readonly=[("Employee", E.label), ("Card No", lambda o: o.barcode_no)]),
    _grid("hrm_other_deduction", "Other Deduction", "OTHER_DEDUCTION.fmx", H.HrmOtherDeduction,
          ["month_year", "emp_id", "amount", "remarks"], required=["month_year", "emp_id", "amount"],
          icon="fas fa-minus-circle", filters=MONF + EMPF, order=["-month_year", "emp_id"]),
    _grid("hrm_conveyance", "Conveyance", "CONVEYANCE.fmx", H.HrmConveyance, ["mon_year", "emp_id", "amount", "remarks"],
          required=["mon_year", "emp_id", "amount"], icon="fas fa-bus",
          filters=[("mon", "Month", "mon_year", "lov:hrm_mon_year")] + EMPF, order=["-mon_year", "emp_id"]),
    _grid("hrm_prod_bonus", "Production Bonus", "PROD_BONUS.fmx", H.HrmProductionBonus,
          ["mon_year", "prod_date", "emp_id", "prod_hour", "amount"], number="prod_bon_id",
          required=["mon_year", "emp_id"], icon="fas fa-industry",
          filters=[("mon", "Month", "mon_year", "lov:hrm_mon_year")] + EMPF, order=["-mon_year", "emp_id"]),
    _grid("hrm_bonus_sheet", "Bonus", "BONUS.fmx", H.HrmBonusDetail, ["bonus_date", "bonus_rule_id", "emp_id", "amount"],
          required=["bonus_date", "bonus_rule_id", "emp_id"], emp="emp_id", icon="fas fa-gift",
          order=["-bonus_date", "emp_id"]),
    _grid("hrm_delete_sheet", "Separation (Delete Sheet)", "DELETE_SHEET.fmx", H.HrmDeleteSheet, number="del_sheet_id",
          required=["emp_id", "del_type_id"], emp="emp_id", icon="fas fa-user-slash"),
    _grid("hrm_item_detail", "Item Given to Employee", "ITEM_DETAIL.fmx", H.HrmItemDetail,
          ["emp_id", "item_id", "assign_date"], number="item_det_id", required=["emp_id", "item_id"], emp="emp_id",
          icon="fas fa-box-open"),
    _grid("hrm_leave_register", "Leave Register", "LEAVE_REGISTER.fmx", H.HrmLeaveRegister,
          ["emp_id", "lv_rule_id", "fiscal_year_id", "leave_start_date", "leave_start_half_day", "leave_end_date",
           "leave_end_half_day", "pay", "leave_address", "leave_contract_no", "remarks"], number="lv_sl_no",
          required=["emp_id", "lv_rule_id", "leave_start_date", "leave_end_date"], emp="emp_id",
          icon="fas fa-plane-departure", order=["-leave_start_date"], readonly=[("Days", _leave_days)],
          labels={"leave_start_half_day": "Start Half Day", "leave_end_half_day": "End Half Day",
                  "pay": "With Pay", "leave_contract_no": "Contact No"}),
)
S.get("hrm_daily_attendance").clean = _attn_dup
S.get("hrm_monthly_attendance").clean = _attn_dup

# Payroll > utilities (PAYROLL_SUB of the menu)
register(
    _grid("hrm_ex_ot", "OT Assign (Extra OT)", "EXTRA_OT.fmx", H.HrmExOt,
          ["ex_ot_mon_year", "emp_id", "ex_ot", "ot_rate_per_hour", "amount", "basic_per_day", "bf", "cf",
           "curr_unit_dept_sec_line"], number="ex_ot_id", required=["ex_ot_mon_year", "emp_id"], icon="fas fa-business-time",
          filters=[("mon", "Month", "ex_ot_mon_year", "lov:hrm_mon_year")] + EMPF, order=["-ex_ot_id"]),
    _grid("hrm_rep_dept", "Report Group - Department", "REP_GROUP_ATTND.fmx", H.HrmRepDept, ["dept_no"],
          icon="fas fa-object-group"),
    _grid("hrm_rep_section", "Report Group - Section", "REP_GROUP_ATTND.fmx", H.HrmRepSection, ["section_id"],
          icon="fas fa-object-group"),
    _grid("hrm_rep_line", "Report Group - Line", "REP_GROUP_ATTND.fmx", H.HrmRepLine, ["line_id"],
          icon="fas fa-object-group"),
    _grid("hrm_rep_group_payroll", "Report Group - Payroll", "REP_GROUP_ATTND.fmx", H.HrmRepGroupPayroll,
          ["dept_no", "section_id", "line_id"], icon="fas fa-object-group"),
    _grid("hrm_job_allowance", "Job Allowance", "JOB_ALLOW.fmx", H.HrmEmployee, ["allowance_id", "allow_amount"],
          required=[], icon="fas fa-hand-holding-usd", order=["emp_id"],
          filters=[("q", "Name / Card", ["ename__icontains", "emp_display_id__icontains", "barcode_no__icontains"], "search"),
                   ("place", "Unit / Dept / Section / Line", "curr_unit_dept_sec_line_id", "lov:hrm_udsl")],
          readonly=[("Employee", E.label), ("Card No", lambda o: o.barcode_no)]),
    _grid("hrm_update_gross", "Update Gross / Employee with Gross", "EMPLOYEE_GROSS.fmx", H.HrmEmployee,
          ["curr_gross_sal"], required=[], icon="fas fa-money-bill", order=["emp_id"],
          filters=[("q", "Name / Card", ["ename__icontains", "emp_display_id__icontains", "barcode_no__icontains"], "search"),
                   ("place", "Unit / Dept / Section / Line", "curr_unit_dept_sec_line_id", "lov:hrm_udsl")],
          readonly=[("Employee", E.label), ("Card No", lambda o: o.barcode_no),
                    ("Joining Gross", lambda o: o.gross_sal)]),
    _grid("hrm_absent_adjust", "Absent Adjustment", "LV_ADJUST.fmx", H.HrmAbsentHeld, ["emp_id", "held_date"],
          required=["emp_id", "held_date"], emp="emp_id", icon="fas fa-user-check", order=["-held_date"]),
    _grid("hrm_tax_ded", "Tax Deduction", "TAX_DED.fmx", H.HrmTax, ["t_date", "amount"], required=["t_date", "amount"],
          icon="fas fa-percent", order=["-t_date"]),
    _grid("hrm_attendance_balance", "Attendance Balance", "ATTENDANCE_BALANCE.fmx", H.HrmAttendanceBalance,
          ["mon_year", "emp_id", "balance", "abs", "lv"], required=["mon_year", "emp_id"], icon="fas fa-balance-scale",
          filters=[("mon", "Month", "mon_year", "lov:hrm_mon_year")] + EMPF,
          labels={"balance": "Present", "abs": "Absent", "lv": "Leave"}),
    _grid("hrm_el_balance", "EL Opening Balance", "EL_BALANCE.fmx", H.HrmOpeningLeave,
          ["fiscal_year_id", "emp_id", "leave_type_id", "op_balance", "op_leave_date"],
          required=["fiscal_year_id", "emp_id", "leave_type_id"], emp="emp_id", icon="fas fa-book-open"),
    _grid("hrm_el_payment", "EL Payment", "EL_PAYMENT", H.HrmElPayment,
          ["mon_year", "fiscal_year_id", "emp_id", "op_balance", "earn", "consume", "basic_per_day", "curr_gross",
           "payment_date", "unit_dept_sec_line_id"], required=["mon_year", "emp_id"], icon="fas fa-coins",
          filters=[("mon", "Month", "mon_year", "lov:hrm_mon_year")] + EMPF),
    _grid("hrm_weekday", "Weekly Holiday (Day Off)", "WEEKDAY", H.HrmWeekday,
          ["fiscal_year_id", "emp_id", "week_day"], number="day_id", required=["emp_id", "week_day"], emp="emp_id",
          icon="fas fa-calendar-week", order=["-week_day"], labels={"week_day": "Day Off (date)"}),
)

# Salary sheet (Salary Sheet Update): one sheet line per employee and month
SAL_FIELDS = _cols(H.HrmSalarySheet, exclude={"sheet_id"})
register(_master(
    "hrm_salary_sheet", "Salary Sheet Update", "SAL_SHEET.fmx", H.HrmSalarySheet, SAL_FIELDS, key_field="sheet_id",
    required=["emp_id", "month_of_pay", "fiscal_year_id"], emp="emp_id",
    list_fields=["month_of_pay", "emp_id", "net_wages"], icon="fas fa-file-invoice-dollar",
    search=["month_of_pay__icontains"]))
register(_master(
    "hrm_balance_salary_sheet", "Balance Salary Sheet", "SALARY_PROCESS.fmx", H.HrmBalanceSalarySheet,
    _cols(H.HrmBalanceSalarySheet, exclude={"sheet_id"}), key_field="sheet_id",
    required=["emp_id", "month_of_pay"], emp="emp_id", list_fields=["month_of_pay", "emp_id", "net_wages"],
    icon="fas fa-file-invoice", search=["month_of_pay__icontains"]))


# =========================================================================== older HRM forms (menu_HRM.mmb)
def _old_grid(key, title, oracle, model, fields, labels, **kw):
    kw.setdefault("emp", "emp_code_code" if "emp_code_code" in fields else None)
    return _grid(key, title, oracle, model, fields, labels=labels, **kw)


def _old_master(key, title, oracle, model, fields, labels, children=(), lov=None, choices=None, required=None,
                emp=None, key_field="tran_mst_id", icon="fas fa-file-alt", readonly=None, **kw):
    return _master(key, title, oracle, model, fields, labels=labels, children=children, key_field=key_field,
                   required=required, emp=emp, icon=icon, readonly=readonly, lov=lov, choices=choices, **kw)


register(   # setup of the older HRM forms (-> Master Data)
    _old_grid("hrm_dept_info", "Department (HR)", "company_organogram.fmx", H.HrmDeptInfo,
              ["name", "description"], {"name": "Department", "description": "Description"}, number="dept_code",
              required=["name"], icon="fas fa-sitemap", group=MD),
    _old_grid("hrm_sec_info", "Section (HR)", "company_organogram.fmx", H.HrmSecInfo,
              ["dept_code_code", "name", "description"], {"dept_code_code": "Department", "name": "Section"},
              lov={"dept_code_code": "hrm_dept_info"}, number="sec_code", required=["name"], icon="fas fa-stream",
              group=MD),
    _old_grid("hrm_unit_info", "Unit (HR)", "company_organogram.fmx", H.HrmUnitInfo,
              ["sec_code_code", "name", "description"], {"sec_code_code": "Section", "name": "Unit"},
              lov={"sec_code_code": "hrm_sec_info"}, number="unit_code", required=["name"], icon="fas fa-th-large",
              group=MD),
    _old_grid("hrm_desig_info", "Designation (HR)", "company_organogram.fmx", H.HrmDesigInfo,
              ["dept_code_code", "name", "descrpt"], {"dept_code_code": "Department", "name": "Designation",
                                                     "descrpt": "Description"},
              lov={"dept_code_code": "hrm_dept_info"}, number="desig_code", required=["name"], icon="fas fa-id-badge",
              group=MD),
    _old_grid("hrm_train_type", "Training Type", "training_type_information.fmx", H.HrmTrainType,
              ["name", "duration"], {"name": "Training Type", "duration": "Duration"}, number="trn_code",
              icon="fas fa-chalkboard-teacher", group=MD),
    _old_grid("hrm_med_para", "Medical Parameter", "Medical_para_info.fmx", H.HrmMedicaleParamtr,
              ["name"], {"name": "Parameter"}, number="para_code", icon="fas fa-notes-medical", group=MD),
    _old_grid("hrm_bonus_info", "Bonus Type (HR)", "bonus_type_information.fmx", H.HrmBonusInfo,
              ["name"], {"name": "Bonus Type"}, number="bons_code", icon="fas fa-gift", group=MD),
    _old_grid("hrm_allowance", "Allowance Information", "allownce_information.fmx", H.HrmAllownce,
              ["name"], {"name": "Allowance"}, number="alwnc_code", icon="fas fa-hand-holding-usd", group=MD),
    _old_grid("hrm_leave_info", "Leave Type (HR)", "leave_type_information.fmx", H.HrmLeaveInfo,
              ["name", "lv_qty"], {"name": "Leave Type", "lv_qty": "Days"}, number="lv_code",
              icon="fas fa-umbrella-beach", group=MD),
    _old_grid("hrm_eq_group", "Equipment Group", "equipment_group_info.fmx", H.HrmEquipmentGroup,
              ["name"], {"name": "Group"}, number="group_code", icon="fas fa-boxes", group=MD),
    _old_grid("hrm_equipment", "Office Equipment", "equipment_group_info.fmx", H.HrmOfficEquipment,
              ["group_code_code", "name"], {"group_code_code": "Group", "name": "Equipment"},
              lov={"group_code_code": "hrm_eq_group"}, number="item_code", required=["name"], icon="fas fa-desktop",
              group=MD),
    _old_grid("hrm_eval_crt", "Evaluation Criteria", "Evaluation_criteria.fmx", H.HrmEvalutionCrt,
              ["name", "max_val"], {"name": "Criteria", "max_val": "Max Score"}, number="eval_code",
              icon="fas fa-tasks", group=MD),
    _old_grid("hrm_office_holiday", "Office Holiday Type", "HolyDay.fmx", H.HrmHolydayInfo,
              ["hd_name"], {"hd_name": "Holiday"}, number="hd_code", icon="fas fa-calendar-day", group=MD),
    _old_grid("hrm_card", "Card Information", "Card_Info.fmx", H.HrmCardInfo,
              ["card_no", "activ_date"], {"card_no": "Card No", "activ_date": "Active From"}, required=["card_no"],
              icon="fas fa-id-card", group=MD),
    _old_grid("hrm_exam", "Examination Names", "employee_info.fmx", H.HrmExamination,
              ["exam"], {"exam": "Examination"}, icon="fas fa-graduation-cap", group=MD),
    _old_grid("hrm_board", "Board / University", "employee_info.fmx", H.HrmBoard,
              ["bord_name"], {"bord_name": "Board / University"}, icon="fas fa-university", group=MD),
)
S.get("hrm_exam").numbers = {"oracle_id": lambda o: next_number(H.HrmExamination, "oracle_id")}
S.get("hrm_board").numbers = {"bd_id": lambda o: next_number(H.HrmBoard, "bd_id")}

# recruitment
register(
    _old_master("hrm_requisition", "Employee Requisition", "Requisition_information.fmx", H.HrmReqsitionMst,
                ["tran_date", "autho_code_code"], {"tran_date": "Date", "autho_code_code": "Authorized By"},
                lov={"autho_code_code": "hrm_emp"}, required=["tran_date"],
                children=[Child(H.HrmReqsitionDtl, "lines", "Required Posts", parent_key="tran_mst_id",
                                link="tran_mst_id_id", fields=["desig_code_code", "qnty"],
                                labels={"desig_code_code": "Designation", "qnty": "Quantity"},
                                lov={"desig_code_code": "hrm_desig_info"}, totals=["qnty"],
                                required=["desig_code_code"])],
                icon="fas fa-user-plus"),
    _old_master("hrm_advertisement", "Advertisement", "advertisement.fmx", H.HrmAdvetisementMst,
                ["ad_date", "desig_code_code", "salary", "vacancy", "app_last_date"],
                {"ad_date": "Date", "desig_code_code": "Designation", "salary": "Salary", "vacancy": "Vacancy",
                 "app_last_date": "Last Date of Application"},
                lov={"desig_code_code": "hrm_desig_info"}, required=["ad_date", "desig_code_code"],
                children=[Child(H.HrmAdvetisementDtl, "lines", "Requirements", parent_key="tran_mst_id",
                                link="tran_mst_id_id", fields=["requerment"], labels={"requerment": "Requirement"},
                                store={"serial": lambda r: r.serial or next_number(
                                    H.HrmAdvetisementDtl, "serial", tran_mst_id_id=r.tran_mst_id_id)})],
                icon="fas fa-bullhorn"),
    _old_master("hrm_short_list", "Sorting (Short) List", "short_info.fmx", H.HrmShortListMst,
                ["desig_code_code"], {"desig_code_code": "Designation"}, lov={"desig_code_code": "hrm_desig_info"},
                required=["desig_code_code"],
                children=[Child(H.HrmShortListDtl, "lines", "Applicants", parent_key="tran_mst_id",
                                link="tran_mst_id_id", fields=["app_code_code"],
                                labels={"app_code_code": "Applicant No"})],
                icon="fas fa-list-ol"),
    _old_master("hrm_selected", "Selected Applicant List", "select_application_list.fmx", H.HrmSelAppListMst,
                ["desig_code_code"], {"desig_code_code": "Designation"}, lov={"desig_code_code": "hrm_desig_info"},
                required=["desig_code_code"],
                children=[Child(H.HrmSelAppListDtl, "lines", "Applicants", parent_key="tran_mst_id",
                                link="tran_mst_id_id", fields=["app_code_code", "status", "scor", "appoin_stat"],
                                labels={"app_code_code": "Applicant No", "status": "Status", "scor": "Score",
                                        "appoin_stat": "Appointment"},
                                store={"tran_ms_id": lambda r: r.tran_ms_id or next_number(H.HrmSelAppListDtl, "tran_ms_id")})],
                icon="fas fa-user-check"),
    _old_master("hrm_job_resp", "Job Description & Responsibilities", "JOB_RESPONSIBILITIES_FORM.fmx",
                H.HrmJobDescRespon, ["desig_code_code"], {"desig_code_code": "Designation"},
                lov={"desig_code_code": "hrm_desig_info"}, required=["desig_code_code"],
                children=[
                    Child(H.HrmJobDescr, "descr", "Job Description", parent_key="tran_mst_id", link="tran_mst_id_id",
                          fields=["descr"], labels={"descr": "Description"},
                          store={"tran_id": lambda r: r.tran_id or next_number(H.HrmJobDescr, "tran_id")}),
                    Child(H.HrmJobRespon, "respon", "Job Responsibilities", parent_key="tran_mst_id",
                          link="tran_mst_id_id", fields=["descr"], labels={"descr": "Responsibility"},
                          store={"tran_id_id": lambda r: r.tran_id_id or next_number(H.HrmJobRespon, "tran_id_id")}),
                ], icon="fas fa-clipboard-list"),
)


def _training_history(row):
    """PRE-INSERT TRAN_DTL: INSERT INTO TRAINING VALUES (emp, training name, type, category)"""
    mst = H.HrmTrainingMngMst.objects.filter(tran_mst_id=row.tran_mst_id_id).first()
    if not mst or not row.emp_code_code:
        return
    name = _name(H.HrmTrainType, "trn_code", mst.trn_code_code, "name")
    H.HrmTraining.objects.get_or_create(emp_code_code=row.emp_code_code, name=name[:120],
                                        type=(mst.training_type or "")[:50], category=(mst.category or "")[:50])


def _promotion_prev(o):
    """the employee's designation before the promotion (HR designation list)"""
    if o.pre_desig_code_code is None:
        last = H.HrmPromosson.objects.filter(emp_code_code=o.emp_code_code).exclude(pk=o.pk).order_by("-tran_date").first()
        if last:
            o.pre_desig_code_code = last.cur_desig_code_code
    return o.pre_desig_code_code


def _eval_max(row):
    return H.HrmEvalutionCrt.objects.filter(eval_code=row.eval_code_code).values_list("max_val", flat=True).first()


def _eval_totals(o):
    lines = H.HrmEvaluaDtl.objects.filter(tran_mst_id_id=o.tran_mst_id)
    score = sum((dec(x.score) for x in lines), Decimal(0))
    mx = sum((dec(_eval_max(x)) for x in lines), Decimal(0))
    return score, mx


EMP = {"emp_code_code": "Employee"}
register(
    _old_master("hrm_training", "Employee Training", "EMPLY_TRANING_FORM.fmx", H.HrmTrainingMngMst,
                ["trn_code_code", "training_type", "category", "capcity", "s_date", "e_date"],
                {"trn_code_code": "Training", "training_type": "Training Type", "category": "Category",
                 "capcity": "Capacity", "s_date": "Start Date", "e_date": "End Date"},
                lov={"trn_code_code": "hrm_train"}, required=["trn_code_code", "s_date"],
                children=[Child(H.HrmTranDtl, "lines", "Trainees", parent_key="tran_mst_id", link="tran_mst_id_id",
                                fields=["emp_code_code"], labels=EMP, lov={"emp_code_code": "hrm_emp"},
                                required=["emp_code_code"],
                                store={"tran_ms_id": lambda r: r.tran_ms_id or next_number(H.HrmTranDtl, "tran_ms_id")},
                                on_save=_training_history)],
                icon="fas fa-chalkboard-teacher"),
    _old_master("hrm_equipment_tran", "Equipment Issue and Return", "equipment_issue_return.fmx", H.HrmEqupmntTranMst,
                ["tran_date", "tran_type", "emp_code_code"],
                {"tran_date": "Date", "tran_type": "Issue / Return", "emp_code_code": "Employee"},
                lov={"emp_code_code": "hrm_emp"}, choices={"tran_type": ["Issue", "Return"]},
                required=["tran_date", "tran_type", "emp_code_code"], emp="emp_code_code",
                store={"emp_name": lambda o: _name(H.HrmEmployee, "emp_id", o.emp_code_code, "ename")},
                children=[Child(H.HrmEqupmntTranDtl, "lines", "Equipment", parent_key="tran_mst_id",
                                link="tran_mst_id_id", fields=["group_code_code", "item_code_code", "qnty"],
                                labels={"group_code_code": "Group", "item_code_code": "Equipment", "qnty": "Qty"},
                                lov={"group_code_code": "hrm_eq_group", "item_code_code": "hrm_equipment"},
                                totals=["qnty"], required=["item_code_code"],
                                store={"item_name": lambda r: _name(H.HrmOfficEquipment, "item_code", r.item_code_code, "name")})],
                icon="fas fa-dolly"),
    _old_master("hrm_evaluation", "Evaluation Information", "Evaluation_information.fmx", H.HrmEvaluaMst,
                ["emp_code_code", "tran_date", "ev_sdate", "ev_endate", "freqnc", "authrs_emp_code"],
                {"emp_code_code": "Employee", "tran_date": "Date", "ev_sdate": "Evaluation From", "ev_endate": "To",
                 "freqnc": "Frequency", "authrs_emp_code": "Authorised By"},
                lov={"emp_code_code": "hrm_emp", "authrs_emp_code": "hrm_emp"},
                required=["emp_code_code", "tran_date"], emp="emp_code_code",
                readonly=[("Total Score", lambda o: _eval_totals(o)[0]), ("Total Max Score", lambda o: _eval_totals(o)[1]),
                          ("Percentage", lambda o: (lambda s, m: f"{s * 100 / m:.2f}%" if m else "")(*_eval_totals(o)))],
                children=[Child(H.HrmEvaluaDtl, "lines", "Evaluation", parent_key="tran_mst_id", link="tran_mst_id_id",
                                fields=["eval_code_code", "score", "comments"],
                                labels={"eval_code_code": "Criteria", "score": "Score", "comments": "Comments"},
                                lov={"eval_code_code": "hrm_eval"}, totals=["score"], required=["eval_code_code"],
                                store={"tran_id_id": lambda r: r.tran_id_id or next_number(H.HrmEvaluaDtl, "tran_id_id")})],
                icon="fas fa-star-half-alt"),
    _old_master("hrm_month_calendar", "Monthly Calendar", "Month_Calander.fmx", H.HrmMonthClenderMst,
                ["month", "year", "tol_workd"], {"month": "Month", "year": "Year", "tol_workd": "Total Working Days"},
                choices={"month": MONTHS}, required=["month", "year"],
                children=[Child(H.HrmMonthClenderDtl, "lines", "Holidays", parent_key="tran_mst_id",
                                link="tran_mst_mst_id", fields=["hd_code_code", "from_date", "to_date"],
                                labels={"hd_code_code": "Holiday", "from_date": "From", "to_date": "To"},
                                lov={"hd_code_code": "hrm_holiday"}, required=["hd_code_code"])],
                icon="fas fa-calendar-alt"),
    _old_master("hrm_yearly_holiday", "Yearly Holiday", "Yearly_holyday.fmx", H.HrmYrHolydayMst,
                ["year"], {"year": "Year"}, required=["year"],
                children=[Child(H.HrmYrHolydayDtl, "lines", "Holidays", parent_key="tran_mst_id", link="tran_mst_mst_id",
                                fields=["tran_date", "discription", "duration"],
                                labels={"tran_date": "Date", "discription": "Description", "duration": "Days"},
                                totals=["duration"], required=["tran_date"])],
                icon="fas fa-calendar-check"),
)


def _loan_balance(o):
    """balance = SUM(LOAN.AMOUNT) - SUM(LOAN_PAY.AMOUNT) of the employee"""
    if not o.emp_code_code:
        return ""
    loans = sum((dec(x) for x in H.HrmLoan.objects.filter(emp_code_code=o.emp_code_code).values_list("amount", flat=True)), Decimal(0))
    paid = sum((dec(x) for x in H.HrmLoanPay.objects.filter(emp_code_code=o.emp_code_code).values_list("amount", flat=True)), Decimal(0))
    return loans - paid


register(
    _old_grid("hrm_promotion", "Promotion", "promossion_form.fmx", H.HrmPromosson,
              ["tran_date", "emp_code_code", "cur_desig_code_code", "bsc_sal"],
              {"tran_date": "Date", "emp_code_code": "Employee", "cur_desig_code_code": "New Designation",
               "bsc_sal": "Basic Salary"},
              lov={"cur_desig_code_code": "hrm_desig_info"}, required=["tran_date", "emp_code_code", "cur_desig_code_code"],
              order=["-tran_date"], icon="fas fa-level-up-alt",
              readonly=[("Previous Designation", lambda o: _name(H.HrmDesigInfo, "desig_code", o.pre_desig_code_code, "name"))],
              store={"pre_desig_code_code": _promotion_prev}),
    _old_grid("hrm_notice", "Official Notice", "OFFICE_NOTICE_ENTRY.fmx", H.HrmOffNoice,
              ["notc_date", "dept_code_code", "subject", "descr", "authori_emp_code_code"],
              {"notc_date": "Date", "dept_code_code": "Department", "subject": "Subject", "descr": "Description",
               "authori_emp_code_code": "Authorised By"},
              lov={"dept_code_code": "hrm_dept_info", "authori_emp_code_code": "hrm_emp"},
              required=["notc_date", "subject"], order=["-notc_date"], icon="fas fa-bullhorn"),
    _old_grid("hrm_termination", "Termination", "TERMINATION_INFO.fmx", H.HrmTermination,
              ["tran_date", "emp_code_code", "cause"], {"tran_date": "Date", "emp_code_code": "Employee", "cause": "Cause"},
              required=["tran_date", "emp_code_code"], order=["-tran_date"], icon="fas fa-user-times"),
    _old_grid("hrm_illness", "Illness", "ILLNESS_FORM.fmx", H.HrmIllness,
              ["tran_date", "emp_code_code", "descr", "tretment"],
              {"tran_date": "Date", "emp_code_code": "Employee", "descr": "Description", "tretment": "Treatment"},
              required=["emp_code_code"], order=["-tran_date"], icon="fas fa-procedures"),
    _old_grid("hrm_incident", "Incident", "INCIDENT_FORM.fmx", H.HrmIncident,
              ["emp_code_code", "tran_date", "type", "descr", "part_body"],
              {"emp_code_code": "Employee", "tran_date": "Date", "type": "Type", "descr": "Description",
               "part_body": "Part of Body"}, required=["emp_code_code", "tran_date"],
              order=["-tran_date"], icon="fas fa-first-aid"),
    _old_grid("hrm_leave", "Leave Entry (HR)", "leave_entry_information.fmx", H.HrmLeavEntry,
              ["emp_code_code", "lv_code_code", "s_date", "e_date", "cause"],
              {"emp_code_code": "Employee", "lv_code_code": "Leave Type", "s_date": "From", "e_date": "To",
               "cause": "Cause"}, lov={"lv_code_code": "hrm_leave"},
              required=["emp_code_code", "lv_code_code", "s_date", "e_date"], order=["-s_date"],
              icon="fas fa-plane-departure",
              readonly=[("Days", lambda o: ((o.e_date - o.s_date).days + 1) if (o.s_date and o.e_date) else "")]),
    _old_grid("hrm_skill", "Skillness Information", "Skillness_info.fmx", H.HrmSkilness,
              ["emp_code_code", "category", "levels", "type"],
              {"emp_code_code": "Employee", "category": "Category", "levels": "Level", "type": "Type"},
              required=["emp_code_code"], icon="fas fa-tools"),
    _old_grid("hrm_performance", "Daily Job Performance", "DAILY_JOB_PERFORMANCE_ENTRY.fmx", H.HrmPerformance,
              ["tran_date", "emp_code_code", "assign_job_descrp", "percentage"],
              {"tran_date": "Date", "emp_code_code": "Employee", "assign_job_descrp": "Assigned Job",
               "percentage": "Done %"}, required=["tran_date", "emp_code_code"], order=["-tran_date"],
              icon="fas fa-chart-line"),
    _old_grid("hrm_warning", "Warning", "Warning_form.fmx", H.HrmWarnning,
              ["tran_date", "emp_code_code", "type", "descr", "autho_emp_code_code"],
              {"tran_date": "Date", "emp_code_code": "Employee", "type": "Type", "descr": "Description",
               "autho_emp_code_code": "Authorised By"}, lov={"autho_emp_code_code": "hrm_emp"},
              required=["tran_date", "emp_code_code"], order=["-tran_date"], icon="fas fa-exclamation-triangle"),
    _old_grid("hrm_medical", "Medical Information", "Medical_information.fmx", H.HrmMadicale,
              ["emp_code_code", "para_code_code", "value"],
              {"emp_code_code": "Employee", "para_code_code": "Parameter", "value": "Value"},
              lov={"para_code_code": "hrm_med_para"}, required=["emp_code_code", "para_code_code"],
              icon="fas fa-heartbeat"),
    _old_grid("hrm_advance", "Advance", "ADVANCE_INFORMATION.fmx", H.HrmAdvance,
              ["tran_date", "emp_code_code", "monthe", "year", "amount"],
              {"tran_date": "Date", "emp_code_code": "Employee", "monthe": "Month", "year": "Year", "amount": "Amount"},
              choices={"monthe": MONTHS}, required=["tran_date", "emp_code_code", "amount"],
              order=["-tran_date"], icon="fas fa-hand-holding-usd"),
    _old_grid("hrm_loan", "Loan Information", "LOAN_INFORMATION_FORM.fmx", H.HrmLoan,
              ["tran_date", "emp_code_code", "amount", "month_intlmn"],
              {"tran_date": "Date", "emp_code_code": "Employee", "amount": "Loan Amount",
               "month_intlmn": "Monthly Instalment"},
              required=["tran_date", "emp_code_code", "amount"], order=["-tran_date"], icon="fas fa-money-check-alt"),
    _old_grid("hrm_loan_pay", "Loan Payment", "Loan_Payment_Information.fmx", H.HrmLoanPay,
              ["tran_date", "month", "emp_code_code", "amount"],
              {"tran_date": "Date", "month": "Month", "emp_code_code": "Employee", "amount": "Paid Amount"},
              choices={"month": MONTHS}, required=["tran_date", "emp_code_code", "amount"],
              order=["-tran_date"], icon="fas fa-receipt", readonly=[("Loan Balance", _loan_balance)]),
    _old_grid("hrm_card_assign", "Employee Card Assign", "Emp_Card_Assigned.fmx", H.HrmEmpCardAssign,
              ["emp_code_code", "card_no_no", "assign_date"],
              {"emp_code_code": "Employee", "card_no_no": "Card No", "assign_date": "Assign Date"},
              lov={"card_no_no": "hrm_card"}, required=["emp_code_code", "card_no_no"], icon="fas fa-id-card-alt"),
    _old_grid("hrm_attendance", "Card Punch (HR)", "daily_attendence.fmx", H.HrmDailyAttend,
              ["card_no_no", "t_date", "time", "month", "year"],
              {"card_no_no": "Card No", "t_date": "Date", "time": "Time", "month": "Month", "year": "Year"},
              lov={"card_no_no": "hrm_card"}, required=["card_no_no", "t_date", "time"],
              order=["-t_date", "card_no_no"], icon="fas fa-user-clock",
              store={"month": lambda o: o.month or (MONTHS[o.t_date.month - 1] if o.t_date else ""),
                     "year": lambda o: o.year or (str(o.t_date.year) if o.t_date else "")}),
    _old_grid("hrm_benefit", "Benefit Information", "benifit_information.fmx", H.HrmBenifit,
              ["status", "emp_code_code", "name_of_prm", "sdate", "edate", "tol_prm", "frequ", "diduc_amnt"],
              {"status": "Status", "emp_code_code": "Employee", "name_of_prm": "Premium", "sdate": "From",
               "edate": "To", "tol_prm": "Total Premium", "frequ": "Frequency", "diduc_amnt": "Deduction"},
              choices={"status": ["Active", "Closed"]}, required=["emp_code_code"], icon="fas fa-shield-alt"),
    _old_master("hrm_allowance_pay", "Allowance Payment", "allownce_payment.fmx", H.HrmAllowanceTranMst,
                ["tran_date", "month", "year", "emp_code_code"],
                {"tran_date": "Date", "month": "Month", "year": "Year", "emp_code_code": "Employee"},
                lov={"emp_code_code": "hrm_emp"}, choices={"month": MONTHS},
                required=["tran_date", "emp_code_code"], emp="emp_code_code",
                children=[Child(H.HrmAllowanceTranDtl, "lines", "Allowances", parent_key="tran_mst_id",
                                link="tran_mst_id_id", fields=["alwnc_code_code", "amount", "remarks"],
                                labels={"alwnc_code_code": "Allowance", "amount": "Amount", "remarks": "Remarks"},
                                lov={"alwnc_code_code": "hrm_allow"}, totals=["amount"], required=["alwnc_code_code"])],
                icon="fas fa-money-bill-wave"),
)

# _emp_info of the older masters reads EMP_ID
for _k in ("hrm_equipment_tran", "hrm_evaluation", "hrm_allowance_pay"):
    S.get(_k).readonly = _emp_info("emp_code_code") + [r for r in S.get(_k).readonly
                                                       if r[0] not in ("Designation", "Unit / Dept / Section / Line")]

# grids that change existing employees / sheets only (no new rows)
for _k in ("hrm_paid_salary", "hrm_shift_transfer", "hrm_job_allowance", "hrm_update_gross"):
    S.get(_k).grid_extra = 0
S.get("hrm_weekday").choices.pop("week_day", None)          # WEEKDAY.WEEK_DAY is the date of the day off


# =========================================================================== Oracle trigger logic (HR_Management_System forms)
# times typed as HH:MI on the date of the row (DAILY_ATTENDANCE / MONTHLY_ATTENDANCE PRE-INSERT, PRE-UPDATE:
# IN_TIME := TO_DATE(attendance date || HH24:MI)); shift times are times of day only (SHIFT form)
S.TIME_ON[H.HrmAttendance] = {"in_time": "attendance_date", "out_time": "attendance_date"}
S.TIME_ON[H.HrmShift] = {f: None for f in ("shift_start_time", "shift_end_time", "extra_ot_end_time",
                                           "ot_time_start", "ot_time_end", "morning_ot")}


def _rows(sets):
    for f in getattr(sets.get("rows"), "forms", []):
        cd = getattr(f, "cleaned_data", None) or {}
        yield f, cd


def _attendance_checks(form, sets, obj):
    """WHEN-VALIDATE-ITEM OUT_TIME: 'In time cannot be greater than out time' + one row per employee and day"""
    errs = _attn_dup(form, sets, obj)
    for f, cd in _rows(sets):
        if cd.get("DELETE"):
            continue
        tin, tout = cd.get("in_time"), cd.get("out_time")
        if tin and tout and tout.strftime("%H:%M") < tin.strftime("%H:%M"):
            errs.append(f"Employee {cd.get('emp_id')} on {cd.get('attendance_date'):%d-%m-%Y}: "
                        f"In time cannot be greater than out time.")
    return errs


for _k in ("hrm_daily_attendance", "hrm_monthly_attendance"):
    S.get(_k).clean = _attendance_checks


# ---- INCREMENT.fmb
def _incr_type_per(type_id, day):
    """INCREAMENT_TYPE.INCR_PER of the latest EFFECTIVE_DATE <= the increment date"""
    qs = H.HrmIncreamentType.objects.filter(incr_type_id=type_id)
    if day:
        qs = qs.filter(Q(effective_date__lte=day) | Q(effective_date=None))
    t = qs.order_by("-effective_date").first()
    return t


def _increment_store2(o):
    """PB_INCR_TYPE: old gross = the employee's gross, INCR_AMOUNT := ROUND(gross * INCR_PER / 100),
    NEW_GROSS := old + increment (when not typed)"""
    e = _emp(o.emp_id)
    if e and o.pk is None and o.old_gross is None:
        o.old_gross = e.curr_gross_sal
    if o.incr_amount is None and o.incr_type_id:
        t = _incr_type_per(o.incr_type_id, o.incr_date)
        if t and t.incr_per is not None:
            o.incr_amount = (dec(o.old_gross) * dec(t.incr_per) / 100).quantize(Decimal(1))
            if t.min_incr_amount is not None and o.incr_amount < dec(t.min_incr_amount):
                o.incr_amount = dec(t.min_incr_amount)
            if t.max_incr_amount is not None and o.incr_amount > dec(t.max_incr_amount):
                o.incr_amount = dec(t.max_incr_amount)
    if o.incr_amount is not None and (o.new_gross is None or o.pk is None):
        o.new_gross = dec(o.old_gross) + dec(o.incr_amount)
    if o.actual_incr_amount is None and o.new_gross is not None:
        o.actual_incr_amount = dec(o.new_gross) - dec(o.old_gross)
    if e:
        o.unit_dept_sec_line_id = o.unit_dept_sec_line_id or e.curr_unit_dept_sec_line_id
    return o.old_gross


def _increment_after(o, request=None, is_new=None):
    """POST-INSERT / POST-UPDATE: UPDATE EMPLOYEE SET CURR_GROSS_SAL = :NEW_GROSS"""
    if o.emp_id and o.new_gross is not None:
        H.HrmEmployee.objects.filter(emp_id=o.emp_id).update(curr_gross_sal=o.new_gross)


def _increment_delete(o):
    """POST-DELETE: the employee goes back to the old gross"""
    if o.emp_id and o.old_gross is not None:
        H.HrmEmployee.objects.filter(emp_id=o.emp_id).update(curr_gross_sal=o.old_gross)


def _increment_checks(form, sets, obj):
    """KEY-DELREC: only the last increment can be deleted; an increment needs an amount or a type"""
    errs = []
    last = H.HrmIncreament.objects.aggregate(m=Max("incr_id"))["m"]
    for f, cd in _rows(sets):
        if cd.get("DELETE") and f.instance.pk and f.instance.incr_id != last:
            errs.append(f"Increment {f.instance.incr_id}: only the last increment can be deleted.")
        elif not cd.get("DELETE") and cd.get("emp_id") and cd.get("incr_amount") is None and not cd.get("incr_type_id"):
            errs.append(f"Employee {cd['emp_id']}: give the increment type or the increment amount.")
    return errs


_s = S.get("hrm_increment")
_s.store = {"old_gross": _increment_store2}
_s.after_save, _s.after_delete, _s.clean = _increment_after, _increment_delete, _increment_checks
_s.required = ["incr_date", "emp_id"]


# ---- TRANSFER.fmb (INSERT_DESIG / INSERT_UNIT / INSERT_SHIFT)
def _transfer_from(o):
    """the 'from' values are the employee's current ones (new transfer)"""
    e = _emp(o.emp_id)
    if e and o.pk is None:
        o.from_desig_code = o.from_desig_code or e.curr_desig_code
        o.from_shift = o.from_shift or e.curr_shift_no
        o.from_unit_dept_sec_line_id = o.from_unit_dept_sec_line_id or e.curr_unit_dept_sec_line_id
        o.old_gross_sal = o.old_gross_sal if o.old_gross_sal is not None else e.curr_gross_sal
        o.old_desig_date, o.old_unit_trns_date = e.curr_desig_date, e.curr_unit_trns_date
        o.old_shift_trans_date = e.curr_shift_trans_date
    return o.from_desig_code


def _transfer_after(o, request=None, is_new=None):
    """UPDATE EMPLOYEE: designation (+ gross), unit/dept/section/line, shift with the transfer date"""
    upd = {}
    if o.to_desig_code:
        upd.update(curr_desig_code=o.to_desig_code, curr_desig_date=o.transfer_date)
        if o.new_gross_sal is not None:
            upd["curr_gross_sal"] = o.new_gross_sal
    if o.to_unit_dept_sec_line_id:
        upd.update(curr_unit_dept_sec_line_id=o.to_unit_dept_sec_line_id, curr_unit_trns_date=o.transfer_date)
    if o.to_shift:
        upd.update(curr_shift_no=o.to_shift, curr_shift_trans_date=o.transfer_date)
    if upd and o.emp_id:
        H.HrmEmployee.objects.filter(emp_id=o.emp_id).update(**upd)


def _transfer_delete(o):
    """a deleted transfer gives the employee the 'from' values back"""
    upd = {}
    if o.to_desig_code and o.from_desig_code:
        upd.update(curr_desig_code=o.from_desig_code, curr_desig_date=o.old_desig_date)
        if o.new_gross_sal is not None and o.old_gross_sal is not None:
            upd["curr_gross_sal"] = o.old_gross_sal
    if o.to_unit_dept_sec_line_id and o.from_unit_dept_sec_line_id:
        upd.update(curr_unit_dept_sec_line_id=o.from_unit_dept_sec_line_id, curr_unit_trns_date=o.old_unit_trns_date)
    if o.to_shift and o.from_shift:
        upd.update(curr_shift_no=o.from_shift, curr_shift_trans_date=o.old_shift_trans_date)
    if upd and o.emp_id:
        H.HrmEmployee.objects.filter(emp_id=o.emp_id).update(**upd)


_s = S.get("hrm_transfer")
_s.store = {"from_desig_code": _transfer_from}
_s.after_save, _s.after_delete = _transfer_after, _transfer_delete
_s.choices["transfer_type"] = [("DG", "Designation"), ("U", "Unit / Dept / Section / Line"), ("S", "Shift")]


# ---- LEAVE_REGISTER.fmb
def _leave_entitled(emp_id, lv_rule_id, fiscal_year_id):
    """WHEN-LIST-CHANGED CTRL_LEAVE: DIV_DAY empty -> LEAVE_HALF_DAYS (days allowed); otherwise present days of
    the fiscal year (salary sheets + attendance balance) / DIV_DAY; + OPENING_LEAVE of the leave type"""
    rule = H.HrmLeaveRule.objects.filter(lv_rule_id=lv_rule_id).first()
    if not rule:
        return None
    op = H.HrmOpeningLeave.objects.filter(emp_id=emp_id, leave_type_id=rule.leave_type_id)
    if fiscal_year_id:
        op = op.filter(fiscal_year_id=fiscal_year_id)
    opening = sum((dec(x) for x in op.values_list("op_balance", flat=True)), Decimal(0))
    if rule.div_day in (None, 0):
        total = dec(rule.leave_half_days)
    else:
        pre = sum((dec(x) for x in H.HrmSalarySheet.objects.filter(emp_id=emp_id, fiscal_year_id=fiscal_year_id)
                   .values_list("tot_pre_days", flat=True)), Decimal(0))
        fy = H.HrmFiscalYear.objects.filter(fiscal_year_id=fiscal_year_id).first()
        if fy and fy.end_date:
            pre += sum((dec(x) for x in H.HrmAttendanceBalance.objects.filter(
                emp_id=emp_id, mon_year__endswith=str(fy.end_date.year)).values_list("balance", flat=True)), Decimal(0))
        total = (pre / dec(rule.div_day)).quantize(Decimal(1))
    return total + opening


def _leave_taken(emp_id, lv_rule_id, fiscal_year_id, exclude=None):
    qs = H.HrmLeaveRegister.objects.filter(emp_id=emp_id, lv_rule_id=lv_rule_id)
    if fiscal_year_id:
        qs = qs.filter(fiscal_year_id=fiscal_year_id)
    if exclude:
        qs = qs.exclude(pk=exclude)
    return sum((dec(_leave_days(x) or 0) for x in qs), Decimal(0))


def _leave_balance(o):
    if not (o.emp_id and o.lv_rule_id):
        return ""
    ent = _leave_entitled(o.emp_id, o.lv_rule_id, o.fiscal_year_id)
    return "" if ent is None else ent - _leave_taken(o.emp_id, o.lv_rule_id, o.fiscal_year_id)


def _leave_checks(form, sets, obj):
    """VERIFY_LEAVE + LEAVE_START_DATE / LEAVE_END_DATE validation of the Oracle form"""
    errs = []
    for f, cd in _rows(sets):
        if cd.get("DELETE") or not cd.get("emp_id"):
            continue
        emp, rule_id = cd["emp_id"], cd.get("lv_rule_id")
        s, e = cd.get("leave_start_date"), cd.get("leave_end_date")
        who = f"Employee {emp}"
        if s and e and e < s:
            errs.append(f"{who}: Leave end date cannot be less then Leave start date.")
            continue
        if not cd.get("fiscal_year_id"):
            errs.append(f"{who}: select the fiscal year.")
        rule = H.HrmLeaveRule.objects.filter(lv_rule_id=rule_id).first()
        lname = _name(H.HrmLeaveType, "leave_type_id", rule.leave_type_id, "leave_name") if rule else ""
        emp_o = _emp(emp)
        if emp_o and (emp_o.gender or "").strip().upper().startswith("M") and lname.upper().startswith("MA"):
            errs.append(f"{who}: {lname} is for female employees only.")
        for day in (s, e):
            if not day:
                continue
            if H.HrmAttendance.objects.filter(emp_id=emp, attendance_date=day).exists():
                errs.append(f"{who}: This employee already present on {day:%d-%m-%Y}.")
            if H.HrmHoliday.objects.filter(holiday_from_date__lte=day, holiday_end_date__gte=day).exists():
                errs.append(f"{who}: Given date {day:%d-%m-%Y} is holiday.")
            other = H.HrmLeaveRegister.objects.filter(emp_id=emp, leave_start_date__lte=day, leave_end_date__gte=day)
            if f.instance.pk:
                other = other.exclude(pk=f.instance.pk)
            if other.exists():
                errs.append(f"{who}: Given date {day:%d-%m-%Y} already exist as leave.")
        if rule and f.instance.pk is None:
            if rule.max_time and H.HrmLeaveRegister.objects.filter(emp_id=emp, lv_rule_id=rule_id).count() >= rule.max_time:
                errs.append(f"{who}: {lname} can be taken at most {rule.max_time} time(s).")
            if rule.leave_gap and s:
                last = H.HrmLeaveRegister.objects.filter(emp_id=emp, lv_rule_id=rule_id).exclude(
                    leave_end_date=None).order_by("-leave_end_date").first()
                if last and (s.year - last.leave_end_date.year) * 12 + s.month - last.leave_end_date.month < rule.leave_gap:
                    errs.append(f"{who}: {lname} needs a gap of {rule.leave_gap} month(s) after the last one.")
            if rule.min_work_period and emp_o and emp_o.join_date and s:
                months = (s.year - emp_o.join_date.year) * 12 + s.month - emp_o.join_date.month
                if months < rule.min_work_period:
                    errs.append(f"{who}: {lname} needs {rule.min_work_period} month(s) of service.")
        if rule and s and e:
            ent = _leave_entitled(emp, rule_id, cd.get("fiscal_year_id"))
            row = type("R", (), dict(leave_start_date=s, leave_end_date=e,
                                     leave_start_half_day=cd.get("leave_start_half_day"),
                                     leave_end_half_day=cd.get("leave_end_half_day")))
            if ent is not None and ent - _leave_taken(emp, rule_id, cd.get("fiscal_year_id"), f.instance.pk) \
                    - dec(_leave_days(row) or 0) < 0:
                errs.append(f"{who}: Sorry!!! No leave balance ({lname}).")
    return errs


_s = S.get("hrm_leave_register")
_s.clean = _leave_checks
_s.grid_readonly = _s.grid_readonly + [("Balance", _leave_balance)]
_s.required = ["emp_id", "lv_rule_id", "fiscal_year_id", "leave_start_date", "leave_end_date"]
_s.store = {"leave_start_half_day": lambda o: o.leave_start_half_day or "N",
            "leave_end_half_day": lambda o: o.leave_end_half_day or "N"}


# ---- EMPLOYEE (WHEN-VALIDATE-ITEM CARD_NO)
def _card_check(form, sets, obj):
    errs = []
    cd = getattr(form, "cleaned_data", {}) or {}
    bc = (cd.get("barcode_no") or "").strip()
    if bc and (cd.get("active") or "Y") == "Y":
        qs = H.HrmEmployee.objects.filter(barcode_no=bc, active="Y")
        if obj is not None and obj.pk:
            qs = qs.exclude(pk=obj.pk)
        if qs.exists():
            errs.append("This Card No Already Given To The Employee " + ", ".join(
                f"{e.emp_id} {e.ename}" for e in qs[:3]))
    if cd.get("dob") and cd.get("join_date") and cd["dob"] >= cd["join_date"]:
        errs.append("Date of birth must be before the joining date.")
    return errs


S.get("hrm_employee").clean = _card_check

# ---- HOLIDAY / FISCAL_YEAR / OPENING_LEAVE / ATTENDANCE_BALANCE / OTHER_* checks


def _date_range(start, end, label):
    def check(form, sets, obj):
        errs = []
        for f, cd in _rows(sets):
            if not cd.get("DELETE") and cd.get(start) and cd.get(end) and cd[end] < cd[start]:
                errs.append(f"{label}: the end date is before the start date ({cd[start]:%d-%m-%Y}).")
        return errs
    return check


S.get("hrm_holiday").clean = _date_range("holiday_from_date", "holiday_end_date", "Holiday")
S.get("hrm_fiscal_year").clean = _date_range("start_date", "end_date", "Fiscal year")


def _unique_rows(keys, label):
    """the Oracle unique keys (e.g. ATTENDANCE_BALANCE EMP_ID + MON_YEAR)"""
    def check(form, sets, obj):
        errs, seen = [], set()
        for f, cd in _rows(sets):
            if cd.get("DELETE") or any(cd.get(k) in (None, "") for k in keys):
                continue
            k = tuple(cd[k] for k in keys)
            if k in seen:
                errs.append(f"{label}: {' / '.join(map(str, k))} is entered twice.")
            seen.add(k)
            qs = f._meta.model.objects.filter(**dict(zip(keys, k)))
            if f.instance.pk:
                qs = qs.exclude(pk=f.instance.pk)
            if qs.exists():
                errs.append(f"{label}: {' / '.join(map(str, k))} already exists.")
        return errs
    return check


S.get("hrm_attendance_balance").clean = _unique_rows(["emp_id", "mon_year"], "Attendance balance")
S.get("hrm_el_balance").clean = _unique_rows(["emp_id", "leave_type_id", "fiscal_year_id"], "Opening leave")
S.get("hrm_bonus_sheet").clean = _unique_rows(["emp_id", "bonus_rule_id", "bonus_date"], "Bonus")
S.get("hrm_responsibility").clean = _unique_rows(["emp_id", "response_id"], "Responsibility")
S.get("hrm_item_detail").clean = _unique_rows(["emp_id", "item_id"], "Item")
S.get("hrm_paid_salary").store = {}


# ---- layout: Employee fields in cards; entry screens open empty (saved records by Find / search)

S.get("hrm_employee").sections = [
    {"title": "General Data", "tabs": [
        ("General Information", ["emp_display_id", "ename", "nick_name", "barcode_no", "proximiry_card", "father_name", "mother_name",
                                 "bepza_code"]),
        ("Contact", ["phone1", "phone2", "pre_add", "per_add"]),
    ]},
    {"title": "Current Assignments", "fields": ["join_date", "job_confirm_date", "tmp_period", "rec_type_id",
                                                "emp_type_id", "desig_code", "lvl_id", "gross_sal", "shift_no",
                                                "unit_dept_sec_line_id", "week_day", "mgr", "work_in_all_unit"]},
    {"title": "Workstation Details", "fields": ["curr_desig_code", "curr_desig_date", "curr_lvl_id", "curr_gross_sal",
                                                "curr_shift_no", "curr_shift_trans_date", "curr_unit_dept_sec_line_id",
                                                "curr_unit_trns_date"]},
    {"title": "Payroll & Benefits", "fields": ["get_ot", "get_ex_ot", "get_pf", "opening_pf", "bonus_category_id",
                                               "allowance_id", "allow_amount", "des_id"]},
    {"title": "Personal Details", "side": True, "fields": ["dob", "gender", "married", "nationality", "rel_id",
                                                           "dis_id", "active", "inactive_date"]},
]


def _service(o):
    """length of service: joining date -> today (years / months / days)"""
    if not getattr(o, "join_date", None):
        return ""
    t, b = dt.date.today(), o.join_date
    y, m, d = t.year - b.year, t.month - b.month, t.day - b.day
    if d < 0:
        m, d = m - 1, d + 30
    if m < 0:
        y, m = y - 1, m + 12
    return f"{y} Years / {m} Months / {d} Days"


_e = S.get("hrm_employee")
_e.heading = lambda o: o.ename or str(o.emp_id)
_e.badge = "emp_display_id"
_e.labels["emp_display_id"] = "Employee ID"
_e.readonly = [("Employee ID", lambda o: o.emp_display_id or ""), ("Card No", lambda o: o.barcode_no or ""),
               ("Designation", lambda o: _name(H.HrmDesig, "desig_code", o.curr_desig_code or o.desig_code, "desig_name")),
               ("Current Place", lambda o: _udsl_names().get(o.curr_unit_dept_sec_line_id, "") if o.curr_unit_dept_sec_line_id else ""),
               ("Age", _age), ("Service Length", _service)]

# ---- employee photo (EMP_PICTURE): uploaded on the Employee Information form, shown on My Dashboard
PHOTO_MAX = 3 * 1024 * 1024
PHOTO_KINDS = {b"\xff\xd8\xff": "JPEG", b"\x89PNG": "PNG", b"GIF8": "GIF", b"RIFF": "WEBP"}


def _photo_bytes(f):
    """the uploaded picture as bytes (made smaller with Pillow when it is installed), or an error text"""
    if f.size > PHOTO_MAX:
        return None, "The photo is larger than 3 MB."
    data = f.read()
    if not any(data.startswith(k) for k in PHOTO_KINDS) or (data.startswith(b"RIFF") and data[8:12] != b"WEBP"):
        return None, "The photo must be a JPG, PNG, GIF or WEBP picture."
    try:
        from io import BytesIO

        from PIL import Image, ImageOps
        im = ImageOps.exif_transpose(Image.open(BytesIO(data)))
        im.thumbnail((600, 600))
        if im.mode not in ("RGB", "L"):
            im = im.convert("RGB")
        out = BytesIO()
        im.save(out, "JPEG", quality=85, optimize=True)
        data = out.getvalue()
    except Exception:            # no Pillow (or an odd file): keep the picture as uploaded
        pass
    return data, ""


def _emp_photo_save(obj, request, is_new):
    from django.contrib import messages
    if request is None:
        return
    if request.POST.get("emp_photo_clear"):
        H.HrmEmpPicture.objects.filter(emp_id=obj.emp_id).delete()
        H.HrmEmpPic.objects.filter(emp_code_code=obj.emp_id).delete()
        messages.info(request, "Photo removed.")
        return
    f = request.FILES.get("emp_photo")
    if not f:
        return
    data, err = _photo_bytes(f)
    if err:
        messages.error(request, f"Photo not saved: {err}")
        return
    pic = H.HrmEmpPicture.objects.filter(emp_id=obj.emp_id).first() or H.HrmEmpPicture(emp_id=obj.emp_id)
    pic.picture = data
    pic.save()
    H.HrmEmpPicture.objects.filter(emp_id=obj.emp_id).exclude(pk=pic.pk).delete()
    messages.success(request, "Photo saved.")


_e.photo = True
_e.after_save = _emp_photo_save


def has_photo(emp_id):
    return H.HrmEmpPicture.objects.filter(emp_id=emp_id).exclude(picture=None).exists() or \
        H.HrmEmpPic.objects.filter(emp_code_code=emp_id).exclude(photo=None).exists()


SHOW_SAVED = {"hrm_salary_rule", "hrm_bonus_rule", "hrm_leave_rule"}     # rule lists stay visible like Setup
for _s in list(S.REGISTRY.values()):
    if _s.model.__module__.startswith("hrm.") and _s.group != MD and _s.key not in SHOW_SAVED:
        _s.blank_open = True


# ---- web-only: which employee a site user is (Leave Application / Approval)
register(
    _grid("hrm_user_employee", "User - Employee", "(web)", H.HrmUserEmployee, ["user", "emp_id"],
          labels={"user": "Login User", "emp_id": "Employee"}, required=["user", "emp_id"], emp="emp_id",
          icon="fas fa-user-lock", group=MD),
)
S.get("hrm_user_employee").note = ("users without a row log in with their card no as user name; "
                                   "supervisor = Reports To on Employee Information")
