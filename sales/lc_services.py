"""
Business rules ported from the PL/SQL triggers in LC_ENTRY.fmb.
"""
from collections import OrderedDict
from decimal import Decimal

from django.db import transaction
from django.db.models import F, Max, Sum
from django.utils import timezone

from core.models import AdPiDetails, Bank, DocRec, LcDel, LcDetail, LcMaster, PiDetail, PiMaster


# --- LC serial number -------------------------------------------------------
def next_sl_no(company_name, rec_date):
    """PRE-INSERT: SELECT MAX(NVL(SL_NO,0)+1) FROM LC_MASTER WHERE TO_CHAR(LC_REC_DATE,'rrrr')='2015'
                                                          AND COMPANY_NAME = :COMPANY_NAME
    ORACLE NOTE: the year was hard-coded as '2015' in the form. Here it is the year of the LC receive date
    (or today), so numbering restarts every year as was clearly intended."""
    year = (rec_date or timezone.localdate()).year
    qs = LcMaster.objects.filter(lc_rec_date__year=year)
    if company_name:
        qs = qs.filter(company_name=company_name)
    return (qs.aggregate(m=Max("sl_no"))["m"] or 0) + 1


def sl_no_exists(sl_no, company_name, exclude_pk=None):
    """'The LC Serial number Already Exist' (same serial + company)."""
    qs = LcMaster.objects.filter(sl_no=sl_no, company_name=company_name or "")
    if exclude_pk:
        qs = qs.exclude(pk=exclude_pk)
    return qs.exists()


# --- PI information -----------------------------------------------------------
def pi_value(pi_number):
    """POST-CHANGE (LC_DETAIL.PI_NUMBER): SUM(NO_OF_KG * UNIT_PRICE) of the PI."""
    total = PiDetail.objects.filter(pi__pi_number=pi_number).aggregate(
        t=Sum(F("no_of_kg") * F("unit_price")))["t"]
    return Decimal(total or 0).quantize(Decimal("0.01"))


def pi_info(pi_number):
    """Value, advising bank (from the PI) and count lines of one PI - used by the screen via AJAX."""
    pi = PiMaster.objects.filter(pi_number=pi_number).select_related("buyer").first()
    if not pi:
        return None
    lines = [{"count": d.yarn_count.count_name if d.yarn_count else d.yarn_count_id,
              "kg": float(d.no_of_kg or 0), "price": float(d.unit_price or 0), "curren": d.curren,
              "total": float((d.no_of_kg or 0) * (d.unit_price or 0))}
             for d in pi.details.select_related("yarn_count")]
    used_in = list(LcDetail.objects.filter(pi_number=pi_number).values_list("lc_id", flat=True))
    return {"pi_number": pi.pi_number, "pi_date": pi.pi_date.strftime("%d-%m-%Y") if pi.pi_date else "",
            "used_in": used_in,
            "buyer": pi.buyer_id, "buyer_name": pi.buyer.buyer_name if pi.buyer else "",
            "value": float(pi_value(pi_number)), "bank_code": pi.bank_id or "", "lines": lines}


def open_pis_for_buyer(buyer_code, include=()):
    """PIs offered in the PI Number list: this buyer's PIs that are not yet in an LC, plus the ones already
    on this LC (include)."""
    qs = PiMaster.objects.all()
    if buyer_code:
        qs = qs.filter(buyer_id=buyer_code)
    used = set(LcDetail.objects.values_list("pi_number", flat=True))
    out = [p for p in qs.order_by("-pi_date", "-id").values_list("pi_number", flat=True)[:500]
           if p not in used or p in include]
    for p in include:
        if p and p not in out:
            out.append(p)
    return out


def buyer_has_advance(buyer_code):
    """WHEN-VALIDATE-ITEM (BUYER_CODE): deliveries made to this buyer without an LC -> 'The Buyer has Advanced'."""
    if not buyer_code:
        return []
    return list(LcDel.objects.filter(buyer_id=buyer_code, lc_number="")
                .values_list("do_no", flat=True).distinct()[:20])


def bank_branch(code):
    """POST-CHANGE (LC_OP_BANK_CD): L/C Bank Br."""
    return Bank.objects.filter(bank_code=code).values_list("branch_name", flat=True).first() or ""


# --- Count summary (AD_PI_DETAILS) --------------------------------------------
def count_summary(pi_numbers):
    """GO_BTN / 'Show Details': counts of all PIs in the LC, grouped by count, unit price and currency."""
    rows = OrderedDict()
    for d in (PiDetail.objects.filter(pi__pi_number__in=[p for p in pi_numbers if p])
              .select_related("yarn_count").order_by("yarn_count__count_name", "unit_price")):
        key = (d.yarn_count_id, d.unit_price, d.curren)
        r = rows.setdefault(key, {"count_code": d.yarn_count_id,
                                  "count_name": d.yarn_count.count_name if d.yarn_count else "",
                                  "description": d.yarn_count.count_details if d.yarn_count else "",
                                  "kg": Decimal(0), "unit_price": d.unit_price or Decimal(0),
                                  "curren": d.curren, "total": Decimal(0)})
        r["kg"] += d.no_of_kg or 0
        r["total"] += (d.no_of_kg or 0) * (d.unit_price or 0)
    return list(rows.values())


def store_count_summary(lc):
    """Writes AD_PI_DETAILS for the LC (old reports read it)."""
    AdPiDetails.objects.filter(ad_lc_number=lc.lc_number).delete()
    pis = list(lc.pis.values_list("pi_number", flat=True))
    objs = []
    for r in count_summary(pis):
        code = str(r["count_code"] or "")
        objs.append(AdPiDetails(
            ad_lc_number=lc.lc_number[:50], ad_pi_number=",".join(pis)[:200],
            ad_count_code=int(code) if code.isdigit() else None, ad_count_name=r["count_name"][:100],
            ad_count_discription=(r["description"] or "")[:200], ad_no_of_kg=int(r["kg"]),
            ad_unit_price=r["unit_price"], ad_curren=(r["curren"] or "")[:10], ad_total=r["total"]))
    from core.audit import stamp
    AdPiDetails.objects.bulk_create([stamp(o) for o in objs])     # bulk_create sends no signal


# --- Documents of the LC (INV_DT block, display only) --------------------------
def documents(lc_number):
    return list(DocRec.objects.filter(lc_number=lc_number).order_by("doc_rec_date").values(
        "com_inv", "buyer_sub_date", "doc_rec_date", "baccept_date", "bdoc_sub_date", "maturity_date",
        "p_reliz_date"))


# --- Save / delete ---------------------------------------------------------------
@transaction.atomic
def save_lc(form, formset, is_new, user=None):
    lc = form.save(commit=False)
    if is_new:
        lc.created_by = user if user and user.is_authenticated else None
        lc.created_at = timezone.now()
        if not lc.sl_no:
            lc.sl_no = next_sl_no(lc.company_name, lc.lc_rec_date)
    lc.save()
    formset.instance = lc
    for d in formset.save(commit=False):
        d.pi_value = pi_value(d.pi_number)                 # POST-CHANGE (PI_NUMBER) -> PI_VALUE
        d.save()
    for d in formset.deleted_objects:
        d.delete()
    pis = list(lc.pis.values_list("pi_number", flat=True))
    PiMaster.objects.filter(pi_number__in=pis).update(status="LC")   # PRE-INSERT/PRE-UPDATE: PI status = 'LC'
    if not lc.adv_bank_cd and pis:                                   # advising bank defaults from the PI
        bank = PiMaster.objects.filter(pi_number__in=pis).exclude(bank=None).values_list("bank_id", flat=True).first()
        if bank:
            LcMaster.objects.filter(pk=lc.pk).update(adv_bank_cd=bank)
            lc.adv_bank_cd = bank
    store_count_summary(lc)
    return lc


def can_delete(lc):
    """ON-CHECK-DELETE-MASTER: not while PI or count lines exist."""
    return not lc.pis.exists() and not AdPiDetails.objects.filter(ad_lc_number=lc.lc_number).exists()


def lc_totals(lc_pis):
    return sum((p.pi_value or 0) for p in lc_pis)
