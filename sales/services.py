"""
Business rules ported from the PL/SQL triggers in PI_ENTRY.fmb.
"""
import re
from datetime import timedelta
from decimal import Decimal

from django.db import connection, transaction
from django.utils import timezone

from core.models import Buyer, LcDetail, McnBkDtl, PiDetail, PiMaster

# --- PI number --------------------------------------------------------------
# PI_ENTRY KEY-NEXT-ITEM (PI_NUMBER), the live code:
#   :PI_NUMBER := 'MCTM/YARN-' || TO_CHAR(SYSDATE,'RRRR') || '/' || <number typed by the user>
#   + 'The PI Number Already Exist' check.
# (The 'MCTM/YARN-/0001/YY' version in the form is commented out.)  Existing data: MCTM/YARN-2013/586.
# Here the number is the next one of that year, so users don't type it.
PI_PREFIX = "MCTM/YARN-"
_LOCK_KEY = 7001


def next_pi_number(pi_date):
    """Returns (pi_number, serial): MCTM/YARN-<year>/<highest number of the year + 1>."""
    year = pi_date.strftime("%Y")
    prefix = f"{PI_PREFIX}{year}/"
    pattern = re.compile(rf"^{re.escape(prefix)}(\d+)")       # '(Revised)' copies count with their number
    with connection.cursor() as cur:   # serialise numbering between users (released at commit)
        cur.execute("SELECT pg_advisory_xact_lock(%s)", [_LOCK_KEY])
    numbers = PiMaster.objects.filter(pi_number__startswith=prefix).values_list("pi_number", flat=True)
    serial = max((int(m.group(1)) for n in numbers if (m := pattern.match(n))), default=0) + 1
    number = f"{prefix}{serial}"
    if PiMaster.objects.filter(pi_number=number).exists():
        raise ValueError("The PI Number Already Exist")
    return number, serial


def default_nego_bank_code(buyer_code):
    """Was a hard-coded buyer list -> bank 7 in KEY-NEXT-ITEM (BYER_NAME). Now BUYER.default_nego_bank."""
    return Buyer.objects.filter(buyer_code=buyer_code).values_list("default_nego_bank_id", flat=True).first()


def validity_date(pi_date, mc_stat):
    """:VALIDITY_DATE := :PI_DATE + TO_NUMBER(:MC_STAT)   (MC_STAT is VARCHAR2 holding days)"""
    days = str(mc_stat or "").strip()
    if pi_date and days.isdigit():
        return pi_date + timedelta(days=int(days))
    return None


def lc_numbers_for_pi(pi_number):
    """Form: SELECT LC_NUMBER INTO :LC_NO ... WHERE PI_NUMBER = :PI_NUMBER  (table LC_DETAIL)."""
    return list(LcDetail.objects.filter(pi_number=pi_number).values_list("lc__lc_number", flat=True))


@transaction.atomic
def save_pi(master_form, detail_formset, is_new, user=None):
    pi = master_form.save(commit=False)
    if is_new:
        pi.created_by = user if user and user.is_authenticated else None   # who entered the PI
        pi.created_at = timezone.now()                                     # when
    if is_new and not pi.pi_number:
        pi.pi_number, pi.pi_sr = next_pi_number(pi.pi_date)
    if not pi.nego_bank_id and pi.buyer_id:
        pi.nego_bank_id = default_nego_bank_code(pi.buyer_id)
    pi.validity_date = validity_date(pi.pi_date, pi.mc_stat)
    pi.save()
    if pi.status == "IN":
        # WHEN-LIST-CHANGED (STATUS): IF :STATUS='IN' THEN UPDATE MCN_BK_DTL SET PI_ST='Y' WHERE PI_NO = PI
        McnBkDtl.objects.filter(pi_no=pi.pi_number).update(pi_st="Y")
    detail_formset.instance = pi
    for d in detail_formset.save(commit=False):
        d.total = (d.no_of_kg or 0) * (d.unit_price or 0)   # FORMULA-CALCULATION (TOTAL), now stored
        d.save()
    for d in detail_formset.deleted_objects:
        d.delete()
    return pi


@transaction.atomic
def revise_pi(pi: PiMaster) -> PiMaster:
    """
    Port of REV_STATE = 'Y': number becomes '<old> (Revised)', PI date = today, details moved
    (UPDATE PI_DETAILS SET PI_NUMBER = new WHERE PI_NUMBER = old). The FK is checked at COMMIT,
    so both updates in one transaction are fine.
    NOTE: like the form this RENAMES the PI; LC_DETAIL rows still show the old number (same as Oracle).
    """
    old, new = pi.pi_number, f"{pi.pi_number} (Revised)"
    if len(new) > PiMaster._meta.get_field("pi_number").max_length:
        raise ValueError("Revised PI number would be longer than 50 characters")
    today = timezone.localdate()
    PiMaster.objects.filter(pk=pi.pk).update(pi_number=new, pi_date=today, rev_state="Y",
                                             validity_date=validity_date(today, pi.mc_stat))
    PiDetail.objects.filter(pi_id=old).update(pi_id=new)
    return PiMaster.objects.get(pk=pi.pk)


def can_delete(pi: PiMaster) -> bool:
    # ON-CHECK-DELETE-MASTER: "Cannot delete master record when matching detail records exist."
    return not pi.details.exists()


def totals(pi: PiMaster):
    qty = sum((d.no_of_kg or 0) for d in pi.details.all())
    amount = sum(((d.no_of_kg or 0) * (d.unit_price or 0) for d in pi.details.all()), Decimal("0"))
    return qty, amount


def copy_initial(src: PiMaster):
    """PI_ENTRY_SAVE ('Save as PI'): a new PI with the master values and count lines of another PI."""
    master = {f: getattr(src, f) for f in ("company_name", "at_sight", "delivery_period", "over_due", "mc_stat",
                                            "remarks1", "payment_type", "byr_req")}
    master.update({"buyer": src.buyer_id, "bank": src.bank_id, "pi_date": timezone.localdate()})
    lines = [{"yarn_count": d.yarn_count_id, "no_of_kg": d.no_of_kg, "unit_price": d.unit_price, "curren": d.curren}
             for d in src.details.all()]
    return master, lines
