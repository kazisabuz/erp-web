"""
Business rules ported from the PL/SQL triggers in PI_ENTRY.fmb.
"""
import re
from datetime import timedelta
from decimal import Decimal

from django.db import connection, transaction
from django.utils import timezone

from core.models import Buyer, LcDetail, PiDetail, PiMaster

# --- PI number --------------------------------------------------------------
# Form: 'MCTM/YARN-/' || LPAD(max serial of that year + 1, 4, '0') || '/' || YY
# (PI_MASTER.PI_NUMBER is VARCHAR2(50)). Confirm the current format and change PI_PREFIX if needed.
PI_PREFIX = "MCTM/YARN-/"
_LOCK_KEY = 7001


def next_pi_number(pi_date):
    """Returns (pi_number, serial)."""
    yy = pi_date.strftime("%y")
    pattern = re.compile(rf"^{re.escape(PI_PREFIX)}(\d{{4}})/{yy}$")
    with connection.cursor() as cur:   # serialise numbering between users (released at commit)
        cur.execute("SELECT pg_advisory_xact_lock(%s)", [_LOCK_KEY])
    numbers = PiMaster.objects.filter(pi_number__startswith=PI_PREFIX,
                                      pi_number__endswith=f"/{yy}").values_list("pi_number", flat=True)
    serial = max((int(m.group(1)) for n in numbers if (m := pattern.match(n))), default=0) + 1
    return f"{PI_PREFIX}{serial:04d}/{yy}", serial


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
def save_pi(master_form, detail_formset, is_new):
    pi = master_form.save(commit=False)
    if is_new and not pi.pi_number:
        pi.pi_number, pi.pi_sr = next_pi_number(pi.pi_date)
    if not pi.nego_bank_id and pi.buyer_id:
        pi.nego_bank_id = default_nego_bank_code(pi.buyer_id)
    pi.validity_date = validity_date(pi.pi_date, pi.mc_stat)
    pi.save()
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
