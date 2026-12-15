"""
Python versions of the Oracle functions and views in schema SMS.
Same names (lower case) so reports/screens can be ported one-to-one.

Notes on the original code are marked  # ORACLE NOTE.
"""
from decimal import Decimal

from django.db.models import DecimalField, ExpressionWrapper, F, Sum, Value
from django.db.models.functions import Coalesce

from .models import BillDet, DoCountChDt, DoDetail, LcDel, LcDetail, LcMaster, PiDetail, PiMaster

ZERO = Value(Decimal("0"))
MONEY = DecimalField(max_digits=24, decimal_places=6)


def _amount(qty, rate):
    return ExpressionWrapper(Coalesce(F(qty), ZERO, output_field=MONEY) * Coalesce(F(rate), ZERO, output_field=MONEY),
                             output_field=MONEY)


def _sum(qs, qty, rate):
    return qs.aggregate(t=Sum(_amount(qty, rate)))["t"]


# ----------------------------------------------------------------- functions
def cf_st(st):
    """CF_ST: 'VA' -> Valid, 'IN' -> Expired, anything else -> Lc.
    # ORACLE NOTE: the Oracle version only RETURNs in the ELSE branch, so for 'VA'/'IN' it raises
    # ORA-06503 (function returned without value). This version returns what was clearly intended."""
    return {"VA": "Valid", "IN": "Expired"}.get((st or "").strip(), "Lc")


def ch_lc(pi_num):
    """CH_LC: challan value (kg x rate) delivered against a PI."""
    return _sum(DoCountChDt.objects.filter(ch_pi_no=pi_num), "ch_no_of_kg", "c_rate_per_kg")


def count_convrt(count_name):
    """COUNT_CONVRT: first two characters of the count name without '/' (e.g. '30/1 CVC' -> '30')."""
    try:
        return "".join(ch for ch in (count_name or "")[:2] if ch != "/")
    except Exception:  # ORACLE NOTE: Oracle returned 8 on any error
        return "8"


def dcml_convrt(inv_val):
    """DCML_CONVRT: 'Y' if the value contains a decimal point, else 'N'."""
    return "Y" if "." in str(inv_val or "") else "N"


def del_comp(a_amnt, lc_num):
    """DEL_COMP: date the LC delivery was completed (delivered value >= LC amount - 10), else None."""
    last_date, total = None, Decimal("0")
    for d in LcDel.objects.filter(lc_number=lc_num).order_by("del_date").values("del_date", "no_of_kg", "rate_per_kg"):
        last_date = d["del_date"]
        total += (d["no_of_kg"] or 0) * (d["rate_per_kg"] or 0)
    if a_amnt is None:
        return None
    return last_date if total >= Decimal(a_amnt) - 10 else None


def do_amonut_limit(lc_num, do_num):
    """DO_AMONUT_LIMIT: value of all OTHER DOs of this LC (used to stop DOs exceeding the LC)."""
    qs = DoCountChDt.objects.filter(delivery_order__lc_number=lc_num).exclude(delivery_order__do_number=do_num)
    return _sum(qs, "ch_no_of_kg", "c_rate_per_kg") or Decimal("0")


def pi_amonut_limit(pi_num, do_num):
    """PI_AMONUT_LIMIT: value of this DO for a PI.
    # ORACLE NOTE: parameter is called lc_num in Oracle but it is compared with DO_MASTER.PI_NO."""
    qs = DoCountChDt.objects.filter(delivery_order__pi_no=pi_num, delivery_order__do_number=do_num)
    return _sum(qs, "ch_no_of_kg", "c_rate_per_kg") or Decimal("0")


def lc_amt(lc_num):
    """LC_AMT: total DO value (DO_DETAIL kg x rate) of an LC."""
    return _sum(DoDetail.objects.filter(delivery_order__lc_number=lc_num), "no_of_kg", "rate_per_kg")


def lc_del_value(lc_num):
    """LC_DEL_VALUE: delivered value of an LC (LC_DEL kg x rate)."""
    return _sum(LcDel.objects.filter(lc_number=lc_num), "no_of_kg", "rate_per_kg")


def lc_convrt(lc_num):
    """LC_CONVRT: LC number without spaces, '/' and '-', and without a trailing 'AMDn'."""
    try:
        bc = "".join(ch for ch in (lc_num or "") if ch not in " /-")
        if bc[-4:-1] == "AMD":
            bc = bc[:-4]
        return bc
    except Exception:
        return "8"


def lc_count_qty(lc_num):
    """LC_COUNT_QTY: comma list of yarn counts in the PIs of an LC."""
    pis = LcDetail.objects.filter(lc__lc_number=lc_num).values("pi_number")
    names = PiDetail.objects.filter(pi__pi_number__in=pis).values_list("yarn_count__count_name", flat=True)
    return ",".join(n for n in names if n)


def pi_arr(lc_num):
    """PI_ARR: comma list of PI numbers of an LC."""
    return ",".join(p for p in LcDetail.objects.filter(lc__lc_number=lc_num).values_list("pi_number", flat=True) if p)


def pi_date_arr(lc_num):
    """PI_DATE_ARR: comma list of PI dates (DD-MM-YY) of an LC."""
    pis = LcDetail.objects.filter(lc__lc_number=lc_num).values("pi_number")
    dates = PiMaster.objects.filter(pi_number__in=pis).values_list("pi_date", flat=True)
    return ",".join(d.strftime("%d-%m-%y") for d in dates if d)


def pi_num(lc_num):
    """PI_NUM: ORACLE NOTE - returns SUBSTR(',pi1,pi2..', 11, 18), i.e. characters 11-28 of the list.
    Kept identical; probably meant to cut a fixed prefix. Confirm what reports expect."""
    cd = "," + pi_arr(lc_num)
    return cd[10:28]


def pi_orderby(ab):
    """PI_ORDERBY: leading 1-3 characters before '-', ' ' or '(' (used for sorting)."""
    ab = ab or ""
    for n in (3, 2, 1):
        if len(ab) > n and ab[n] in "- (":
            return ab[:n]
    return ab


# ----------------------------------------------------------------- views
def challan_wise_bill():
    """View CHALLAN_WISE_BILL: bill header + its DO/challan lines."""
    return BillDet.objects.select_related("bill").values(
        "bill__inv_code", "bill__invoice_no", "bill__invoice_date", "bill__buyer_id", "bill__lc_number",
        "bill__lc_date", "bill__company_name", "do_number", "do_date", "challan_no", "del_date", "adjust_qty")


def incom_del_view():
    """View INCOM_DEL_VIEW: total kg delivered per count for LCs with status 'IN'."""
    lcs = LcMaster.objects.filter(status="IN").values("lc_number")
    return (LcDel.objects.filter(lc_number__in=lcs).values("yarn_count_id")
            .annotate(total_kg=Sum("no_of_kg")).order_by("yarn_count_id"))


def lc_delivery_view():
    """View LC_DELIVERY_VIEW: every PI line of every LC."""
    rows = []
    links = LcDetail.objects.values_list("lc__lc_number", "pi_number")
    by_pi = {}
    for d in PiDetail.objects.values("pi__pi_number", "yarn_count_id", "no_of_kg", "unit_price"):
        by_pi.setdefault(d["pi__pi_number"], []).append(d)
    for lc, pi in links:
        for d in by_pi.get(pi, []):
            rows.append({"lc_number": lc, "pi_number": pi, "count_code": d["yarn_count_id"],
                         "no_of_kg": d["no_of_kg"], "unit_price": d["unit_price"]})
    return rows
