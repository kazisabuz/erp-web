"""
Business rules ported from CREDIT_DO_ENTRY.fmb (Delivery Order Entry (Credit)).
Written for any DO type, so do_entry (Export) and do_entry_CASH can reuse it later.
"""
import re
from collections import OrderedDict
from decimal import Decimal

from django.db import transaction
from django.db.models import Max
from django.utils import timezone

from core.models import DoAdjust, DoDetail, DoMaster, DoNumberSetting, LcDel, LcDetail, LcMaster, PiDetail, PiMaster, YarnCount

BAG_KG = Decimal(50)          # :BAG := :NO_OF_KG / 50   (1 packet = 50 kg)
LBS_PER_KG = Decimal("2.2046")  # cash D.O: :LBS := :NO_OF_KG * 2.2046 ; :RATE_LBS := :RATE_PER_KG / 2.2046

# Screen settings per menu item (D/O Entry in Credit / Cash / export, Adjustment D/O entry)
DO_KINDS = {
    "credit": {"type": "Credit", "title": "Delivery Order Entry (Credit)", "oracle": "CREDIT_DO_ENTRY.fmx"},
    "cash":   {"type": "Local", "title": "Delivery Order Entry (Cash)", "oracle": "do_entry_CASH.fmx",
               "auto_delivery": True, "lbs": True},
    "export": {"type": "Export", "title": "Delivery Order Entry (Export)", "oracle": "do_entry.fmx",
               "lc_required": True, "lc_limit": True, "fill_from_lc": True, "group_delivery": True},
    # adj_do_entry PRC_DO_LMT works out the L/C balance but does nothing with it (NULL): no L/C limit here
    "adjust": {"type": "Export", "title": "Adjustment D/O Entry", "oracle": "adj_do_entry.fmx",
               "lc_required": True, "fill_from_lc": True, "adjust": True, "group_delivery": True},
}


def next_do_code():
    """PRE-INSERT: SELECT NVL(MAX(NVL(DO_CODE,0)),0)+1 FROM DO_MASTER."""
    return (DoMaster.objects.aggregate(m=Max("do_code"))["m"] or Decimal(0)) + 1


# --- D.O number parameter (per company + D.O type) -------------------------------
# Used the first time a type is saved; afterwards edit them in /admin/ -> D.O number settings.
DEFAULT_DO_NUMBERING = {"Credit": ("ADV-", 6), "Local": ("CA-", 7), "Export": ("EX-", 6)}   # keys = DO_MASTER.TYPE


def numbering(do_type, company_name="", lock=False):
    """The company's own setting for this type; otherwise the default row (empty company), created if missing."""
    company_name = (company_name or "").strip()
    if do_type == "Local":       # settings saved before cash D.O.s used Oracle's TYPE 'Local' were named 'Cash'
        DoNumberSetting.objects.filter(do_type="Cash").update(do_type="Local")
    setting = (DoNumberSetting.objects.filter(company_name=company_name, do_type=do_type).first() if company_name else None)
    if setting is None:
        prefix, digits = DEFAULT_DO_NUMBERING.get(do_type, (do_type[:3].upper() + "-", 6))
        setting, _ = DoNumberSetting.objects.get_or_create(company_name="", do_type=do_type,
                                                           defaults={"prefix": prefix, "digits": digits})
    if lock:   # row lock: two users saving at the same moment can't get the same number
        setting = DoNumberSetting.objects.select_for_update().get(pk=setting.pk)
    return setting


def _highest_existing(setting):
    """Highest number already used with this prefix (only this company's D.O.s if the setting is company-specific)."""
    pattern = re.compile(rf"^{re.escape(setting.prefix)}(\d+)$")
    qs = DoMaster.objects.filter(type=setting.do_type, do_number__startswith=setting.prefix)
    if setting.company_name:
        qs = qs.filter(company_name=setting.company_name)
    return max((int(m.group(1)) for n in qs.values_list("do_number", flat=True) if (m := pattern.match(n.strip()))),
               default=0)


def next_do_number(do_type, company_name="", preview=False):
    """e.g. ADV-000001 / CA-0000001 / EX-000001. preview=True only shows the next number (nothing is reserved)."""
    s = numbering(do_type, company_name, lock=not preview)
    n = max(s.last_number, _highest_existing(s)) + 1
    if not preview:
        s.last_number = n
        s.save(update_fields=["last_number", "updated_on"])
    return f"{s.prefix}{n:0{s.digits}d}"


def do_number_exists(do_number, company_name, exclude_pk=None):
    """'The D.O Number Already Exist' - same DO number within the same company."""
    qs = DoMaster.objects.filter(do_number=do_number, company_name=company_name or "")
    if exclude_pk:
        qs = qs.exclude(pk=exclude_pk)
    return qs.exists()


def bags(kg):
    return (Decimal(kg or 0) / BAG_KG).quantize(Decimal("0.01"))


def lc_pi_numbers(lc_number, company_name=""):
    """do_entry KEY-NEXT-ITEM (LC_NUMBER): the PIs of the L/C (LC_DETAIL)."""
    qs = LcDetail.objects.filter(lc__lc_number=lc_number)
    if company_name:
        qs = qs.filter(lc__company_name=company_name)
    return [p for p in qs.values_list("pi_number", flat=True) if p]


def lc_value(lc_number):
    """SUM(PI_DETAILS.NO_OF_KG * UNIT_PRICE) of all PIs of the L/C."""
    total = Decimal(0)
    for d in PiDetail.objects.filter(pi__pi_number__in=lc_pi_numbers(lc_number)).values("no_of_kg", "unit_price"):
        total += (d["no_of_kg"] or 0) * (d["unit_price"] or 0)
    return total


def lc_do_amount(lc_number, exclude_do_code=None):
    """Value of the D.O.s already made against the L/C (other D.O.s than this one)."""
    qs = DoDetail.objects.filter(delivery_order__lc_number=lc_number)
    if exclude_do_code is not None:
        qs = qs.exclude(delivery_order__do_code=exclude_do_code)
    return sum(((d["no_of_kg"] or 0) * (d["rate_per_kg"] or 0) for d in qs.values("no_of_kg", "rate_per_kg")), Decimal(0))


def lc_info(lc_number):
    lc = LcMaster.objects.filter(lc_number=lc_number).first()
    if not lc:
        return None
    return {"lc": lc.lc_number, "date": lc.lc_date.strftime("%Y-%m-%d") if lc.lc_date else "",
            "buyer": lc.buyer_id or "", "company": lc.company_name, "pis": lc_pi_numbers(lc.lc_number),
            "value": float(lc_value(lc.lc_number)), "used": float(lc_do_amount(lc.lc_number))}


def advance_deliveries(buyer_code):
    """ADJUST LOV: deliveries made without an L/C (advance) for the buyer, with what is left to adjust."""
    rows = []
    # ADJUST LOV: SELECT ... FROM LC_DEL WHERE LC_DEL.STATUS = 'EXPORT'
    qs = LcDel.objects.filter(status__iexact="EXPORT").exclude(do_no="").select_related("yarn_count").order_by("-del_date")
    if buyer_code:
        qs = qs.filter(buyer_id=buyer_code)
    for d in qs[:300]:
        rows.append({"do_no": d.do_no, "count_code": d.yarn_count_id or "",
                     "count_name": d.yarn_count.count_name if d.yarn_count else "",
                     "kg": float(d.no_of_kg or 0), "rate": float(d.rate_per_kg or 0),
                     "date": d.del_date.strftime("%d-%m-%Y") if d.del_date else "",
                     "adjusted": float(d.adv_adjust or 0)})
    return rows


def pi_lines(pi_numbers):
    """KEY-NEXT-ITEM (DO_MASTER.PI_NO) when DO_DETAIL is empty: PI counts grouped by count, price and currency."""
    rows = OrderedDict()
    for d in (PiDetail.objects.filter(pi__pi_number__in=pi_numbers).select_related("pi", "yarn_count")
              .order_by("pi__pi_number", "yarn_count__count_name")):
        key = (d.pi.pi_number, d.yarn_count_id, d.unit_price, d.curren)
        r = rows.setdefault(key, {"pi_no": d.pi.pi_number,
                                  "pi_date": d.pi.pi_date.strftime("%Y-%m-%d") if d.pi.pi_date else "",
                                  "count_code": d.yarn_count_id or "",
                                  "count_name": d.yarn_count.count_name if d.yarn_count else "",
                                  "kg": Decimal(0), "rate": d.unit_price or Decimal(0), "curren": d.curren or ""})
        r["kg"] += d.no_of_kg or 0
    out = []
    for r in rows.values():
        r["bag"] = bags(r["kg"])
        r["amount"] = r["kg"] * r["rate"]
        out.append({k: (float(v) if isinstance(v, Decimal) else v) for k, v in r.items()})
    return out


def pi_list_for_buyer(buyer_code):
    """PI LOV: select pi_number, pi_date ... from pi_master where buyer = ..."""
    qs = PiMaster.objects.order_by("-pi_date", "-id")
    if buyer_code:
        qs = qs.filter(buyer_id=buyer_code)
    return list(qs.values_list("pi_number", flat=True)[:300])


def lc_list_for_buyer(buyer_code):
    """L/C L I S T LOV: LC number + date of the buyer."""
    qs = LcMaster.objects.order_by("-lc_date", "-id")
    if buyer_code:
        qs = qs.filter(buyer_id=buyer_code)
    return [{"lc": n, "date": d.strftime("%Y-%m-%d") if d else ""} for n, d in qs.values_list("lc_number", "lc_date")[:300]]


def count_name(code):
    if code in (None, ""):
        return ""
    return YarnCount.objects.filter(count_code=str(code)).values_list("count_name", flat=True).first() or ""


def totals(details, deliveries):
    """SUM_KG / SUM_PKT / SUM_AMNT, SUM_NO_KG / SUM_AMOUNT and the balances BAL and A_BAL."""
    kg = sum((d.no_of_kg or 0) for d in details)
    pkt = sum((d.bag or 0) for d in details)
    amt = sum(((d.no_of_kg or 0) * (d.rate_per_kg or 0) for d in details), Decimal(0))
    dkg = sum((c.ch_no_of_kg or 0) for c in deliveries)
    damt = sum(((c.ch_no_of_kg or 0) * (c.c_rate_per_kg or 0) for c in deliveries), Decimal(0))
    return {"kg": kg, "pkt": pkt, "amount": amt, "del_kg": dkg, "del_amount": damt,
            "bal": kg - dkg, "a_bal": amt - damt}


def client_ip(request):
    """IP address of the user's computer. X-Forwarded-For is only trusted when the app runs behind a proxy
    you control (settings.USE_X_FORWARDED_FOR = True); otherwise REMOTE_ADDR is used."""
    from django.conf import settings
    if getattr(settings, "USE_X_FORWARDED_FOR", False):
        fwd = request.META.get("HTTP_X_FORWARDED_FOR", "")
        if fwd:
            return fwd.split(",")[0].strip()
    return request.META.get("REMOTE_ADDR") or None


@transaction.atomic
def save_do(form, detail_fs, delivery_fs, is_new, do_type, user=None, ip=None, kind=None, adjust_fs=None, alter_fs=None):
    do = form.save(commit=False)
    do.type = do_type                                     # :DO_MASTER.TYPE := 'Credit'
    if is_new:
        do.do_code = next_do_code()
        do.do_number = next_do_number(do_type, do.company_name)   # parameter per company + type
        do.created_by = user if user and user.is_authenticated else None   # who
        do.created_on = timezone.now()                                     # when
        do.ip_address = ip                                                 # from which computer
    if do.lc_number and not do.lc_date:
        do.lc_date = LcMaster.objects.filter(lc_number=do.lc_number).values_list("lc_date", flat=True).first()
    do.save()

    cfg = DO_KINDS.get(kind or "", {})
    detail_fs.instance = do
    for d in detail_fs.save(commit=False):
        d.bag = bags(d.no_of_kg)                          # :BAG := :NO_OF_KG / 50
        if cfg.get("lbs"):                                # cash D.O: :LBS := :NO_OF_KG*2.2046 ; :RATE_LBS := :RATE_PER_KG/2.2046
            if d.no_of_kg is None and d.lbs:              # only Lbs typed: :NO_OF_KG := :LBS/2.2046
                d.no_of_kg = (Decimal(str(d.lbs)) / LBS_PER_KG).quantize(Decimal("0.01"))
                d.bag = bags(d.no_of_kg)
            if d.rate_per_kg is None and d.rate_lbs:      # only Rate/Lbs typed: :RATE_PER_KG := :RATE_LBS*2.2046
                d.rate_per_kg = (d.rate_lbs * LBS_PER_KG).quantize(Decimal("0.0001"))
            d.lbs = float((d.no_of_kg or 0) * LBS_PER_KG)
            d.rate_lbs = ((d.rate_per_kg or 0) / LBS_PER_KG).quantize(Decimal("0.000001"))
        if d.pi_no and not d.pi_date:
            d.pi_date = PiMaster.objects.filter(pi_number=d.pi_no).values_list("pi_date", flat=True).first()
        d.save()
    for d in detail_fs.deleted_objects:
        d.delete()

    if cfg.get("auto_delivery"):
        # do_entry_CASH PRE-INSERT/PRE-UPDATE (DO_DETAIL): DELETE + INSERT INTO DO_COUNT_CH_DT from the D.O lines
        do.challan_counts.all().delete()
        for d in do.details.select_related("yarn_count"):
            code = (d.yarn_count_id or "").strip()
            do.challan_counts.create(ch_pi_no=d.pi_no, ch_count_code=int(code) if code.isdigit() else None,
                                     ch_count_name=d.yarn_count.count_name if d.yarn_count else "",
                                     ch_no_of_kg=d.no_of_kg, ch_bag=bags(d.no_of_kg), c_rate_per_kg=d.rate_per_kg,
                                     ch_curren=d.curren, ch_do_number=do.do_number)
        delivery_fs = None
    if alter_fs is not None:                          # ALTER_DO_CONT: alternative counts of the D.O
        alter_fs.instance = do
        alter_fs.save()
    if adjust_fs is not None:
        adjust_fs.instance = do
        for a in adjust_fs.save(commit=False):
            a.do_num = do.do_number                        # :ADJUST.DO_NUM := :DO_MASTER.DO_NUMBER
            a.count_name = count_name(a.conut_code)
            a.amonut = (a.qnty or 0) * (a.rate or 0)       # :AMONUT := :QNTY * :RATE
            a.save()
        for a in adjust_fs.deleted_objects:
            a.delete()
    if delivery_fs is None:
        return _finish(do)
    delivery_fs.instance = do
    for c in delivery_fs.save(commit=False):
        c.ch_count_name = count_name(c.ch_count_code)     # POST-CHANGE (CH_COUNT_CODE)
        c.ch_bag = bags(c.ch_no_of_kg)                    # :CH_BAG := :CH_NO_OF_KG / 50
        c.ch_do_number = do.do_number
        c.save()
    for c in delivery_fs.deleted_objects:
        c.delete()

    return _finish(do)


def _finish(do):
    # DO_MASTER.PI_NO / PI_DATE keep the PI(s) of the detail lines, as the form did
    pis = list(OrderedDict.fromkeys(p for p in do.details.values_list("pi_no", flat=True) if p))
    if pis and not do.pi_no:
        do.pi_no = ",".join(pis)[:1010]
        do.pi_date = PiMaster.objects.filter(pi_number=pis[0]).values_list("pi_date", flat=True).first()
        DoMaster.objects.filter(pk=do.pk).update(pi_no=do.pi_no, pi_date=do.pi_date)
    return do


def can_delete(do):
    """ON-CHECK-DELETE-MASTER: not while PI, delivery or adjustment lines exist."""
    return not (do.details.exists() or do.challan_counts.exists() or do.adjustments.exists()
                or do.alternative_counts.exists())
