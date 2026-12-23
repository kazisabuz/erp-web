"""Employee ID (EMPLOYEE.EMP_DISPLAY_ID, web only): PREFIX + running number, e.g. IPDC-0001.
The format is kept in HRM_SETTING (EMP_ID_PREFIX, EMP_ID_DIGITS) and set on HRM > Setup > Employee ID Setting.
Everywhere an employee is listed it shows as  Name (Employee ID)."""
import re

from django.db import transaction

from . import models as H

DEFAULTS = {"EMP_ID_PREFIX": "EMP-", "EMP_ID_DIGITS": "4"}


def setting(key):
    row = H.HrmSetting.objects.filter(key=key).first()
    return row.value if row else DEFAULTS.get(key, "")


def set_setting(key, value):
    H.HrmSetting.objects.update_or_create(key=key, defaults={"value": value})


def fmt():
    prefix = setting("EMP_ID_PREFIX")
    try:
        digits = max(1, min(int(setting("EMP_ID_DIGITS") or 4), 10))
    except ValueError:
        digits = 4
    return prefix, digits


def _last_number(prefix):
    pat = re.compile("^" + re.escape(prefix) + r"(\d+)$")
    best = 0
    for v in H.HrmEmployee.objects.filter(emp_display_id__startswith=prefix).values_list("emp_display_id", flat=True):
        m = pat.match(v or "")
        if m:
            best = max(best, int(m.group(1)))
    return best


def next_id(skip=()):
    """the next free ID: MAX(number of this prefix) + 1"""
    prefix, digits = fmt()
    n = _last_number(prefix) + 1
    while True:
        v = f"{prefix}{n:0{digits}d}"
        if v not in skip and not H.HrmEmployee.objects.filter(emp_display_id=v).exists():
            return v
        n += 1


@transaction.atomic
def fill_missing():
    """give an ID to every employee without one (joining date, then emp no order)"""
    prefix, digits = fmt()
    n = _last_number(prefix)
    used = set(H.HrmEmployee.objects.exclude(emp_display_id=None).values_list("emp_display_id", flat=True))
    done = 0
    for e in H.HrmEmployee.objects.filter(emp_display_id=None).order_by("join_date", "emp_id"):
        n += 1
        v = f"{prefix}{n:0{digits}d}"
        while v in used:
            n += 1
            v = f"{prefix}{n:0{digits}d}"
        H.HrmEmployee.objects.filter(pk=e.pk).update(emp_display_id=v)
        used.add(v)
        done += 1
    return done


def label(e):
    """Name (Employee ID); card no or emp no while the employee has no ID yet"""
    if e is None:
        return ""
    return f"{(e.ename or '').strip()} ({e.emp_display_id or e.barcode_no or e.emp_id})"


def label_values(ename, display_id, barcode, emp_id):
    return f"{(ename or '').strip()} ({display_id or barcode or emp_id})"


@transaction.atomic
def rename_prefix(old_prefix, new_prefix, digits):
    """IDs made with the old prefix get the new prefix, same number: MCTL0001 -> MCTL-0001"""
    pat = re.compile("^" + re.escape(old_prefix) + r"(\d+)$")
    rows = [(pk, pat.match(v or "")) for pk, v in
            H.HrmEmployee.objects.filter(emp_display_id__startswith=old_prefix).values_list("pk", "emp_display_id")]
    rows = [(pk, f"{new_prefix}{int(m.group(1)):0{digits}d}") for pk, m in rows if m]
    taken = set(H.HrmEmployee.objects.exclude(pk__in=[pk for pk, _ in rows]).exclude(emp_display_id=None)
                .values_list("emp_display_id", flat=True))
    clash = [v for _, v in rows if v in taken]
    if clash:
        raise ValueError(f"{len(clash)} new ID(s) are already used, e.g. {clash[0]}.")
    H.HrmEmployee.objects.filter(pk__in=[pk for pk, _ in rows]).update(emp_display_id=None)   # no unique clash midway
    for pk, v in rows:
        H.HrmEmployee.objects.filter(pk=pk).update(emp_display_id=v)
    return len(rows)
