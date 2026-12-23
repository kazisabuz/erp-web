"""
HRM payroll processes, ported from the Oracle HRM schema (HRM_PROCEDURE.sql):

  salary_process(emp_id, fiscal_year_id, month, year)   PROC_SALARY_PROCESS with PROC_FIND_STATUS,
                                                         PROC_FIND_OT_AND_EARLY_OUT and PROC_FIND_WEEKDAY
  bonus_process(bonus_id, date)                          PROC_BONUS
  shift_transfer(...)                                    SHIFT_TRANSFER.fmb  PB_TRANSFER
  load_attendance_file(text)                             DOWNLOAD.fmb: SQL*Loader into ATTND_LOG (gh.ctl) +
                                                         PROC_DATA_DOWNLOAD (V_ATTND_INSERT -> ATTENDANCE)

The Oracle code builds every figure in SQL (TO_CHAR(..,'HH24:MI') strings, ROUND, SUBSTR); the same steps are
kept here, one day at a time, so the sheet comes out the same.
"""
import calendar
import datetime as dt
from decimal import ROUND_HALF_UP, Decimal

from django.db import transaction
from django.db.models import Max, Sum
from django.utils import timezone

from . import models as H

D0 = Decimal(0)


def d(v):
    if v is None or v == "":
        return D0
    return v if isinstance(v, Decimal) else Decimal(str(v))


def rnd(v, places=0):
    """Oracle ROUND (half away from zero)."""
    if v is None:
        return None
    q = Decimal(1).scaleb(-places)
    v = d(v)
    r = abs(v).quantize(q, rounding=ROUND_HALF_UP)
    return -r if v < 0 else r


def floor(v):
    v = d(v)
    return Decimal(int(v // 1))


def local(v):
    if v is None:
        return None
    return timezone.localtime(v).replace(tzinfo=None) if timezone.is_aware(v) else v


def at(day, t):
    """TO_DATE(TO_CHAR(DT,'DDMMYYYY')||TO_CHAR(<shift time>,'HH24MI'))"""
    t = local(t)
    return dt.datetime.combine(day, dt.time(t.hour, t.minute)) if t is not None else None


def hhmi(delta):
    """TO_CHAR(<date> + (a - b), 'HH24:MI') of a positive time difference below a day."""
    if delta is None:
        return None
    secs = int(round(delta.total_seconds())) % 86400
    return f"{secs // 3600:02d}:{(secs % 3600) // 60:02d}"


def hours(s):
    """SUBSTR(x,1,INSTR(x,':')-1) + ROUND(SUBSTR(x,INSTR(x,':')+1)/60, 2)"""
    if not s or ":" not in s:
        return D0
    h, m = s.split(":", 1)
    return d(h or 0) + rnd(d(m or 0) / 60, 2)


def month_days(month, year):
    n = calendar.monthrange(year, month)[1]
    return [dt.date(year, month, i) for i in range(1, n + 1)]


def mon_year(month, year):
    return f"{month:02d}-{year}"


def prev_mon_year(month, year):
    first = dt.date(year, month, 1) - dt.timedelta(days=1)
    return mon_year(first.month, first.year)


# --------------------------------------------------------------------------- day status

class Calendar:
    """HOLIDAY / LEAVE_REGISTER / ATTENDANCE of one employee for one month (the CASE ... STATUS of the procedures)."""

    def __init__(self, emp, days):
        self.emp = emp
        first, last = days[0], days[-1]
        self.week_day = (emp.week_day or "").strip().upper()[:3]
        self.holidays = list(H.HrmHoliday.objects.filter(holiday_from_date__lte=last, holiday_end_date__gte=first)
                             .values_list("holiday_from_date", "holiday_end_date"))
        self.leaves = []
        names = {r.lv_rule_id: r.leave_type_id for r in H.HrmLeaveRule.objects.all()}
        types = dict(H.HrmLeaveType.objects.values_list("leave_type_id", "leave_name"))
        for lv in H.HrmLeaveRegister.objects.filter(emp_id=emp.emp_id, leave_start_date__lte=last,
                                                    leave_end_date__gte=first):
            self.leaves.append((lv, types.get(names.get(lv.lv_rule_id), "") or ""))
        self.att = {a.attendance_date: a for a in H.HrmAttendance.objects.filter(
            emp_id=emp.emp_id, attendance_date__gte=first, attendance_date__lte=last)}

    def weekly_off(self, day):
        return bool(self.week_day) and day.strftime("%a").upper() == self.week_day

    def holiday(self, day):
        return any(a and b and a <= day <= b for a, b in self.holidays)

    def short_status(self, day):
        """PROC_FIND_STATUS: H / L (full-day leave) / P / A"""
        if self.weekly_off(day) or self.holiday(day):
            return "H"
        for lv, _n in self.leaves:
            if lv.leave_start_date <= day <= lv.leave_end_date and lv.leave_start_half_day == "N" \
                    and lv.leave_end_half_day == "N":
                return "L"
        return "P" if day in self.att else "A"

    def long_status(self, day):
        """PROC_FIND_OT_AND_EARLY_OUT: HOLIDAY / <leave>(S-HALF|E-HALF) / <leave> / PRESENT / ABSENT (V_LEAVE)"""
        if self.weekly_off(day) or self.holiday(day):
            return "HOLIDAY"
        for lv, name in self.leaves:                     # V_LEAVE.HALF_DATE: the half day of a leave
            if lv.leave_start_half_day == "Y" and lv.leave_start_date == day:
                return f"{name}(S-HALF)"
            if lv.leave_end_half_day == "Y" and lv.leave_end_date == day:
                return f"{name}(E-HALF)"
        for lv, name in self.leaves:
            if lv.leave_start_date <= day <= lv.leave_end_date:
                return name
        return "PRESENT" if day in self.att else "ABSENT"


def find_status(cal, days):
    """PROC_FIND_STATUS -> present, absent, holiday, leave"""
    c = {"P": 0, "A": 0, "H": 0, "L": 0}
    for day in days:
        c[cal.short_status(day)] += 1
    return c["P"], c["A"], c["H"], c["L"]


def find_weekday(days):
    """PROC_FIND_WEEKDAY: the Fridays of the month"""
    return sum(1 for x in days if x.weekday() == 4)


def find_ot_and_early_out(cal, days, shifts):
    """PROC_FIND_OT_AND_EARLY_OUT -> ot, ex_ot, tot_ot (= ot), late, early (hours)"""
    ot = ex_ot = late = early = D0
    for day in days:
        status = cal.long_status(day)
        a = cal.att.get(day)
        tin, tout = (local(a.in_time), local(a.out_time)) if a else (None, None)
        sh = shifts.get(a.shift_no) if a else None
        off_in = at(day, sh.shift_start_time) if sh else None
        off_out = at(day, sh.shift_end_time) if sh else None
        ot_time = at(day, sh.ot_time_start) if sh else None
        ex_ot_time = at(day, sh.ot_time_end) if sh else None
        max_ot = sh.max_ot if sh else None
        gap = d(sh.gap_time) if sh and sh.gap_time is not None else None
        h_like = status.startswith("H")
        five, one = dt.timedelta(hours=5), dt.timedelta(hours=1)
        # LATE_IN
        late_in = None
        if tin and off_in:
            if status.endswith("(S-HALF)") and not h_like:
                if tin > off_in + five:
                    late_in = hhmi(tin - (off_in + five))
            elif gap is not None and tin > off_in + dt.timedelta(minutes=float(gap)) and not h_like:
                late_in = hhmi(tin - off_in)
        # EARLY_OUT (the shift end without the E-HALF change)
        early_out = None
        if tout and off_out and not h_like:
            if status.endswith("(E-HALF)"):
                if tout < off_out - five:
                    early_out = hhmi(off_out - five - tout)
            elif tout < off_out - one:
                early_out = hhmi(off_out - one - tout)
            elif tout < off_out:
                early_out = hhmi(off_out - tout)
        # OT
        if status.startswith("HOLIDAY"):
            ot_s = "00:00"
        elif tout and ot_time and ex_ot_time and off_out and gap is not None and ot_time < tout < ex_ot_time \
                and rnd((tout - off_out).total_seconds() / 60) > gap and status != "HOLIDAY":
            ot_s = hhmi(tout - ot_time)
        elif tout and ex_ot_time and tout >= ex_ot_time:
            ot_s = f"0{format(d(max_ot).normalize(), 'f') if max_ot is not None else ''}:00"
        else:
            ot_s = "00:00"
        # EX_OT (minutes under the grace time are dropped)
        if status.startswith("HOLIDAY"):
            if tin and tout:
                hrs = floor(d((tout - one - tin).total_seconds()) / 3600)
                mins = rnd(d((tout - tin).total_seconds() % 3600) / 60)
                ex_s = f"{hrs}:{'0' if mins < 10 else ''}{mins}"
            else:
                ex_s = "00:00"
        elif tout and ex_ot_time and tout > ex_ot_time:
            diff = d((tout - ex_ot_time).total_seconds())
            hrs, mins = floor(diff / 3600), rnd((diff % 3600) / 60)
            ex_s = f"{'0' if hrs < 10 else ''}{hrs}:{'0' if mins < 10 else ''}{mins}"
        else:
            ex_s = "00:00"
        if gap is not None and ":" in ex_s and d(ex_s.split(":")[1]) < gap:
            ex_s = ex_s.split(":")[0] + ":00"
        ot += hours(ot_s)
        ex_ot += hours(ex_s)
        late += hours(late_in)
        early += hours(early_out)
    return ot, ex_ot, ot, late, early


# --------------------------------------------------------------------------- salary

def _sum(qs, field):
    return qs.aggregate(s=Sum(field))["s"]


def salary_process(emp_id, fiscal_year_id, month, year):
    """PROC_SALARY_PROCESS(P_EMP, P_FISCAL_YR, P_MON, P_YEAR): insert or (re)calculate the unpaid sheet line."""
    emp = H.HrmEmployee.objects.get(emp_id=emp_id)
    days = month_days(month, year)
    my, pmy = mon_year(month, year), prev_mon_year(month, year)
    desig = H.HrmDesig.objects.filter(desig_code=emp.curr_desig_code).first()
    sr = H.HrmSalaryRule.objects.filter(rule_id=desig.rule_id).first() if desig and desig.rule_id else None
    if sr is None:
        raise ValueError(f"No salary rule for the designation of employee {emp_id} ({emp.ename}).")
    if H.HrmSalarySheet.objects.filter(emp_id=emp_id, fiscal_year_id=fiscal_year_id, month_of_pay=my,
                                       paid="Y").exists():
        return "paid"                                    # a paid sheet is not changed
    bc = H.HrmBonusCategory.objects.filter(bonus_category_id=emp.bonus_category_id).first()

    gross = d(emp.curr_gross_sal)
    basic_per, med = d(sr.basic_per), d(sr.med_allow)
    basic = rnd(gross * basic_per / 100) if sr.basic_on == "G" else None
    if sr.hrent_per_on == "B":
        house = rnd(rnd(gross * basic_per / 100) * d(sr.hrent_per) / 100)
    elif sr.hrent_per_on == "G":
        house = rnd(gross * d(sr.hrent_per) / 100)
    else:
        house = gross - (rnd(gross * basic_per / 100) + med)
    dear = gross - (d(basic) + d(house) + med) if sr.get_dearness == "Y" else D0
    wdays, whour = d(sr.working_days), d(sr.working_hour)
    last = days[-1]
    join = emp.join_date
    months_since = ((last.year - join.year) * 12 + last.month - join.month
                    + (last.day - join.day) / 31) if join else 99
    if months_since < 1:
        bpd_rule = rnd(gross / wdays, 2) if wdays else D0
    else:
        bpd_rule = rnd(d(basic) / wdays, 2) if wdays else D0
    ot_rate = rnd(d(basic) / (wdays * whour) * 2, 2) if wdays and whour else D0
    if sr.max_ot_rate_hr is not None and ot_rate > d(sr.max_ot_rate_hr):
        ot_rate = d(sr.max_ot_rate_hr)
    join_month = bool(join) and (join.month, join.year) == (month, year)

    oth_allow = _sum(H.HrmOtherAllowance.objects.filter(emp_id=emp_id, month_year=my), "amount")
    oth_ded = _sum(H.HrmOtherDeduction.objects.filter(emp_id=emp_id, month_year=my), "amount")
    el = H.HrmElPayment.objects.filter(emp_id=emp_id, mon_year=my).first()
    el_days = (d(el.earn) + d(el.op_balance)) - d(el.consume) if el else None
    prev_sheet = H.HrmSalarySheet.objects.filter(emp_id=emp_id, month_of_pay=pmy).first()
    prev_bal = H.HrmBalanceSalarySheet.objects.filter(emp_id=emp_id, month_of_pay=pmy).first()
    pre_bal_amount = d(prev_sheet.balance_no_pay_days_amount) if prev_sheet else D0
    pre_no_pay_days = d(prev_bal.no_pay_days) if prev_bal else D0
    pre_bpd = d(prev_bal.basic_per_day) if prev_bal else D0
    pre_oth_allow = pre_bal_amount - rnd(pre_no_pay_days * pre_bpd)
    pre_ot_amount = d(prev_bal.ot_amount) if prev_bal else D0
    pre_late = d(prev_bal.late_time_amount) if prev_bal else D0
    pre_early = d(prev_bal.early_out_amount) if prev_bal else D0
    reg_allow = emp.allow_amount
    if sr.prod_hour == "Y":
        pb = H.HrmProductionBonus.objects.filter(emp_id=emp_id, mon_year=my)
        tot_prod_hour = _sum(pb.exclude(prod_hour=None), "prod_hour")
        tot_prod_amount = rnd(_sum(pb, "amount") or 0, 2)
    else:
        tot_prod_hour, tot_prod_amount = D0, D0
    if join_month:
        tot_prod_amount = D0
    convey = H.HrmDestination.objects.filter(des_id=emp.des_id).values_list("amount", flat=True).first() \
        if emp.des_id else None
    attnd_bonus = bc.amount if bc else None
    bf = d(H.HrmSalarySheet.objects.filter(emp_id=emp_id, month_of_pay=pmy).values_list("cf", flat=True).first())
    # previous-year basic per day (EL amount): the last sheet month before this year
    last_prev = H.HrmSalarySheet.objects.filter(month_of_pay__endswith=str(year - 1)).values_list("month_of_pay", flat=True)
    last_prev = max(last_prev, key=lambda m: (m[-4:], m[:2]), default=None)
    bpd_prev = d(H.HrmSalarySheet.objects.filter(emp_id=emp_id, month_of_pay=last_prev)
                 .values_list("basic_per_day", flat=True).first()) if last_prev else D0

    shifts = {s.shift_no: s for s in H.HrmShift.objects.all()}
    cal = Calendar(emp, days)
    present, absent, holiday, leave = find_status(cal, days)
    ot, ex_ot, tot_ot, late, early = find_ot_and_early_out(cal, days, shifts)
    week_day = len(days) - find_weekday(days)

    bpd = rnd(gross / week_day, 2) if join_month and week_day else bpd_rule
    v_oth_allow = d(oth_allow) + d(reg_allow) + d(pre_oth_allow)
    v_prod_amt = rnd(d(tot_prod_amount) + d(tot_prod_hour) * ot_rate)
    if emp.get_pf == "Y" and sr.no_pay_for_pf == "Y":
        pf = rnd((d(basic) - rnd(absent * bpd)) * d(sr.pf_per) / 100)
    elif emp.get_pf == "Y" and sr.no_pay_for_pf == "N":
        pf = rnd(d(basic) * d(sr.pf_per) / 100)
    else:
        pf = D0
    if absent >= week_day:
        pf = D0
    ot_amt = rnd(ot_rate * ot) if emp.get_ot == "Y" else D0
    ex_ot_amt = rnd(ot_rate * ot) if emp.get_ex_ot == "Y" else D0      # (the Oracle code uses OT here too)
    v_tot_ot = tot_ot if emp.get_ot == "Y" else D0
    tot_ot_amt = rnd(ot_rate * v_tot_ot) if emp.get_ot == "Y" else D0
    per_min = d(basic) / (wdays * whour * 60) if wdays and whour else D0
    late_amt = floor(late * 60 * per_min)
    early_amt = floor(early * 60 * per_min)
    el_amount = rnd(d(el_days) * bpd_prev)
    if sr.get_attnd_bonus == "Y":
        if absent >= 2 or absent + leave >= 2:
            ab = D0
        elif absent + leave >= 1:
            ab = d(attnd_bonus) - d(sr.attnd_bon_ded_amt_one)
        else:
            ab = d(attnd_bonus)
    else:
        ab = D0
    if sr.consider_attnd_days is not None:
        ab = d(attnd_bonus) if present >= d(sr.consider_attnd_days) else D0

    net = (d(basic) + med + d(house) + d(dear) + tot_ot_amt + v_prod_amt + bf + ab + v_oth_allow + el_amount
           + pre_ot_amount
           - (d(oth_ded) + rnd(absent * bpd) + pre_late + pre_early + early_amt + late_amt + d(convey) + pf))
    if absent >= week_day:
        net = D0
    if not net > 1:          # NET < 1 AND PRE_OTH_ALLOW IS NOT NULL OR PRE_OT_AMOUNT IS NOT NULL (always true)
        net = pre_oth_allow + pre_ot_amount
    if net < 1:
        net = net + el_amount
    cf = Decimal(format(net.normalize(), "f")[-1])            # SUBSTR(V_NET_WAGES,-1): the last digit
    total_payment = net - cf
    total = (d(basic) + med + d(house) + d(dear) + tot_ot_amt + v_prod_amt + bf + ab + v_oth_allow
             + pre_oth_allow + pre_ot_amount + el_amount)
    other_ded = total - rnd(absent * bpd) if absent >= week_day else d(oth_ded)
    now = timezone.localdate()
    values = dict(
        rule_id=sr.rule_id, unit_dept_sec_line_id=emp.curr_unit_dept_sec_line_id, basic=d(basic), med_allow=med,
        hrent=d(house), dearness=d(dear), gross=gross, basic_per_day=bpd, ot_rate_per_hour=ot_rate,
        ot_hour=ot, ot_amount=ot_amt, ex_ot_hour=ex_ot, ex_ot_amount=ex_ot_amt, prod_hour=d(tot_prod_hour),
        prod_bonus=v_prod_amt, late_time=late, late_time_amount=late_amt, early_time=early,
        early_out_amount=early_amt, working_day=wdays, working_hour=whour, other_pay=v_oth_allow,
        other_ded=other_ded, no_pay_days=absent, no_pay_amount=rnd(absent * bpd), tot_leave_days=leave,
        tot_leave_amount=rnd(leave * bpd), tot_hol_days=holiday, tot_hol_amount=rnd(holiday * bpd),
        tot_pre_days=present, tot_pre_amount=rnd(present * bpd), conveyance=d(convey), attendance_bonus=ab,
        pf=pf, cf=cf, bf=bf, day_of_pay=now, paid="N", from_process_date=now, to_process_date=None,
        net_wages=net, total_payment=total_payment, total_ot=v_tot_ot,
        tot_ot_amt=tot_ot_amt if emp.get_ot == "Y" else None, balance_no_pay_days=0,
        balance_no_pay_days_amount=0, el_days=d(el_days), el_amount=el_amount, desig_code=emp.curr_desig_code)
    row = H.HrmSalarySheet.objects.filter(emp_id=emp_id, fiscal_year_id=fiscal_year_id, month_of_pay=my,
                                          paid="N").first()
    if row is None:
        nxt = (H.HrmSalarySheet.objects.aggregate(m=Max("sheet_id"))["m"] or 0) + 1     # SAL_SEQ.NEXTVAL
        row = H.HrmSalarySheet(sheet_id=nxt, fiscal_year_id=fiscal_year_id, emp_id=emp_id, month_of_pay=my)
        what = "new"
    else:
        what = "updated"
    for k, v in values.items():
        setattr(row, k, v)
    row.save()
    return what


def employees_for(month, year, emp_id=None, desig_code=None, udsl_id=None, active="Y"):
    """SALARY_PROCESS.fmb PROCESS button: the employees of the chosen group who joined before the month end"""
    last = month_days(month, year)[-1]
    qs = H.HrmEmployee.objects.filter(join_date__lt=last)
    if emp_id:
        qs = qs.filter(emp_id=emp_id)
    if desig_code:
        qs = qs.filter(curr_desig_code=desig_code)
    if udsl_id:
        qs = qs.filter(curr_unit_dept_sec_line_id=udsl_id)
    if active:
        qs = qs.filter(active=active)
    return qs.order_by("emp_id")


def run_salary(month, year, fiscal_year_id, **flt):
    done = {"new": 0, "updated": 0, "paid": 0}
    errors = []
    for e in employees_for(month, year, **flt):
        try:
            with transaction.atomic():
                done[salary_process(e.emp_id, fiscal_year_id, month, year)] += 1
        except Exception as ex:                       # one employee must not stop the others
            errors.append(f"{e.emp_id} {e.ename}: {ex}")
    return done, errors


# --------------------------------------------------------------------------- bonus

def bonus_process(bonus_id, day):
    """PROC_BONUS(V_BONUS_RULE_ID, DT): BONUS_RULE of the bonus x active employees of the rule's designation
    with MAX_SERVICE_PERION months of service; GROSS or BASIC x BONUS_PER %; rows already given are skipped."""
    n = 0
    rules = H.HrmBonusRule.objects.filter(bonus_id=bonus_id)
    for br in rules:
        for e in H.HrmEmployee.objects.filter(active="Y", curr_desig_code=br.desig_id):
            if not e.join_date:
                continue
            months = (day.year - e.join_date.year) * 12 + day.month - e.join_date.month \
                + (day.day - e.join_date.day) / 31
            if months < float(d(br.max_service_perion)):
                continue
            gross = d(e.curr_gross_sal)
            if br.bonus_on == "G":
                amount = rnd(gross * d(br.bonus_per) / 100)
            elif br.bonus_on == "B":
                desig = H.HrmDesig.objects.filter(desig_code=e.curr_desig_code).first()
                sr = H.HrmSalaryRule.objects.filter(rule_id=getattr(desig, "rule_id", None)).first()
                basic = rnd(gross * d(sr.basic_per) / 100) if sr else D0
                amount = floor(basic * d(br.bonus_per) / 100)
            else:
                continue
            amount = rnd(amount)
            if H.HrmBonusDetail.objects.filter(emp_id=e.emp_id, bonus_rule_id=br.bonus_rule_id, amount=amount,
                                               bonus_date=day).exists():
                continue
            H.HrmBonusDetail.objects.create(bonus_rule_id=br.bonus_rule_id, emp_id=e.emp_id, amount=amount, bonus_date=day)
            n += 1
    return n


# --------------------------------------------------------------------------- shift transfer

def shift_transfer(day, to_shift, from_shift=None, udsl_id=None, emp_id=None):
    """SHIFT_TRANSFER.fmb PB_TRANSFER: the attendance of the day (group / from shift) gets the new shift"""
    qs = H.HrmAttendance.objects.filter(attendance_date=day)
    emps = H.HrmEmployee.objects.all()
    if udsl_id:
        emps = emps.filter(curr_unit_dept_sec_line_id=udsl_id)
    if emp_id:
        emps = emps.filter(emp_id=emp_id)
    if udsl_id or emp_id:
        qs = qs.filter(emp_id__in=emps.values_list("emp_id", flat=True))
    if from_shift:
        qs = qs.filter(shift_no=from_shift)
    return qs.update(shift_no=to_shift)


# --------------------------------------------------------------------------- data download

def _card(v):
    v = (v or "").strip()
    return str(int(v)) if v.isdigit() else v


def load_attendance_file(text):
    """gh.ctl: CODE#BARCODE#YYYY/MM/DD#HH:MI:SS into ATTND_LOG (REPLACE), then PROC_DATA_DOWNLOAD:
    first / last punch of each card and day -> ATTENDANCE (in after 16:00 = an out punch only; out within
    30 minutes of in = no out). Days that already have both in and out are left alone."""
    rows = []
    for line in text.splitlines():
        p = [x.strip() for x in line.split("#")]
        if len(p) < 4 or not p[1]:
            continue
        try:
            day = dt.datetime.strptime(p[2].replace("-", "/"), "%Y/%m/%d").date()
            t = dt.datetime.strptime(p[3], "%H:%M:%S").time()
        except ValueError:
            continue
        rows.append((p[0], p[1], day, dt.datetime.combine(day, t)))
    if not rows:
        return 0, 0, 0
    with transaction.atomic():
        H.HrmAttndLog.objects.all().delete()                         # REPLACE
        from core.audit import stamp                                 # bulk_create sends no signal
        H.HrmAttndLog.objects.bulk_create([stamp(H.HrmAttndLog(code=c[:10], barcode=b[:30], attnd_date=day,
                                                               attnd_time=timezone.make_aware(t)))
                                           for c, b, day, t in rows], batch_size=2000)
        punches = {}
        for _c, b, day, t in rows:
            k = (_card(b), day)
            lo, hi = punches.get(k, (t, t))
            punches[k] = (min(lo, t), max(hi, t))
        emps = {}
        for e in H.HrmEmployee.objects.exclude(barcode_no=""):
            emps.setdefault(_card(e.barcode_no), e)
        nxt = (H.HrmAttendance.objects.aggregate(m=Max("attendance_no"))["m"] or 0)
        new = upd = 0
        unknown = set()
        for (card, day), (tin, tout) in punches.items():
            e = emps.get(card)
            if e is None:
                unknown.add(card)
                continue
            four = dt.datetime.combine(day, dt.time(16, 0))
            if tin > four:                                            # only an evening punch
                tin, tout = None, tout
            elif tout < tin + dt.timedelta(minutes=18):                # (.30/24 of a day = 18 minutes)
                tout = None
            aw = (lambda x: timezone.make_aware(x) if x else None)
            a = H.HrmAttendance.objects.filter(emp_id=e.emp_id, attendance_date=day).first()
            if a and a.in_time and a.out_time:
                continue
            if a:
                a.out_time, a.shift_no = aw(tout), e.curr_shift_no
                a.save(update_fields=["out_time", "shift_no"])
                upd += 1
            else:
                nxt += 1
                H.HrmAttendance.objects.create(attendance_no=nxt, emp_id=e.emp_id, attendance_date=day,
                                               in_time=aw(tin), out_time=aw(tout), barcode_no=e.barcode_no,
                                               shift_no=e.curr_shift_no)
                new += 1
    return new, upd, len(unknown)
