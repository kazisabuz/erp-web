"""
The remaining input screens of the Oracle menu (sms_menu2.mmb), described for the generic screen engine
(sales/screens.py). Each Screen names the Oracle form it replaces; the comments quote the Oracle logic ported.
"""
from datetime import date, timedelta
from decimal import Decimal

from django.db.models import Sum

from core import models as M
from core.queries import del_comp, lc_count_qty

from .screens import CURRENCIES, Child, Screen, dec, next_number, register

CURR = CURRENCIES + ["US$"]


def _d(v):
    return v.strftime("%Y-%m-%d") if v else ""


def _buyer_name(code):
    return M.Buyer.objects.filter(buyer_code=code).values_list("buyer_name", flat=True).first() or ""


def _bank_name(code):
    return M.Bank.objects.filter(bank_code=code).values_list("bank_name", flat=True).first() or ""


def _lc_pis(lc_number):
    return [p for p in M.LcDetail.objects.filter(lc__lc_number=lc_number).values_list("pi_number", flat=True) if p]


# =========================================================================== Challan Entry (hq_challan_entry)

STATUS = ["EXPORT", "LOCAL", "Credit"]
REP_STATUS = [("NOR", "Normal"), ("REP", "Replacement"), ("CAN", "Cancel"), ("RET", "Return")]


def _do_value(do_no, company):
    """Value of the D.O (DO_DETAIL kg x rate)."""
    rows = M.DoDetail.objects.filter(delivery_order__do_number=do_no)
    if company:
        rows = rows.filter(delivery_order__company_name=company)
    return sum((dec(r["no_of_kg"]) * dec(r["rate_per_kg"]) for r in rows.values("no_of_kg", "rate_per_kg")), Decimal(0))


def challan_fill_do(value, request):
    """KEY-NEXT-ITEM (DO_NO): L/C, buyer of the D.O; its delivery counts (DO_COUNT_CH_DT) as lines."""
    company = request.GET.get("company", "")
    qs = M.DoMaster.objects.filter(do_number=value)
    if company:
        qs = qs.filter(company_name=company)
    do = qs.select_related("buyer").first()
    if not do:
        return {"error": "D.O not found" + (f" for company {company}" if company else "")}
    lines = []
    # KEY-NEXT-ITEM (LC_DEL.DO_NO): cash D.O ('CA..') -> LOV CASH_DO_LV on DO_DETAIL; others -> DO_COUNT on DO_COUNT_CH_DT
    for c in ([] if do.type == "Local" else do.challan_counts.all()):
        code = str(c.ch_count_code or "")
        lines.append({"yarn_count": code, "no_of_kg": c.ch_no_of_kg, "rate_per_kg": c.c_rate_per_kg,
                      "curren": c.ch_curren, "status": "EXPORT" if do.type == "Export" else ("LOCAL" if do.type == "Local" else "Credit"),
                      "rep_status": "NOR"})
    if not lines:
        for d in do.details.all():
            lines.append({"yarn_count": d.yarn_count_id or "", "no_of_kg": d.no_of_kg, "rate_per_kg": d.rate_per_kg,
                          "curren": d.curren, "rep_status": "NOR"})
    value_left = _do_value(do.do_number, do.company_name) - _delivered_value(do.do_number, do.company_name)
    return {"master": {"lc_number": do.lc_number, "buyer": do.buyer_id or "", "company_name": do.company_name,
                       "do_date": _d(do.do_date)},
            "children": {"lines": lines},
            "info": f"D.O value left for challans: {value_left:,.2f}"}


def _delivered_value(do_no, company, exclude_ids=()):
    rows = M.LcDel.objects.filter(do_no=do_no)
    if company:
        rows = rows.filter(company_name=company)
    rows = rows.exclude(pk__in=list(exclude_ids)).exclude(rep_status__in=["CAN", "RET"])
    return sum((dec(r["no_of_kg"]) * dec(r["rate_per_kg"]) for r in rows.values("no_of_kg", "rate_per_kg")), Decimal(0))


def challan_clean(header, sets, first):
    """Blocking checks: the D.O must exist for the company."""
    h = header.cleaned_data
    do_no, company = h.get("do_no"), h.get("company_name")
    if do_no and not M.DoMaster.objects.filter(do_number=do_no, **({"company_name": company} if company else {})).exists():
        return ["Please select DO Number (this D.O is not in D.O entry for the company)."]
    return []


def challan_warn(header, sets, first):
    """ABC_MESSAGE without RAISE in the form: shown as warnings, the challan is still saved."""
    errs = []
    h = header.cleaned_data
    lines = [f for f in sets["lines"].forms if f.cleaned_data and not f.cleaned_data.get("DELETE")
             and any(v not in (None, "") for k, v in f.cleaned_data.items() if k not in ("id", "DELETE"))]
    for f in lines:
        c = f.cleaned_data
        if c.get("rep_status") == "RET" and not c.get("rep_date"):
            errs.append("Please insert return date")           # WHEN-VALIDATE (REP_STATUS)
        if c.get("rep_status") == "REP" and not c.get("rep_date"):
            errs.append("Please insert replacement date")
    do_no, company = h.get("do_no"), h.get("company_name")
    if do_no:
        if True:
            ids = [f.instance.pk for f in lines if f.instance.pk]
            this = sum((dec(f.cleaned_data.get("no_of_kg")) * dec(f.cleaned_data.get("rate_per_kg"))
                        for f in lines if f.cleaned_data.get("rep_status") not in ("CAN", "RET")), Decimal(0))
            left = _do_value(do_no, company) - _delivered_value(do_no, company, ids)
            if this > left + Decimal("0.01"):                  # CH_STATUS(company, do_no) < kg * rate
                errs.append(f"CHALLAN VALUE CROSS DO VALUE: this challan {this:,.2f}, D.O value left {left:,.2f}.")
    return sorted(set(errs))


register(Screen(
    key="challan", title="Challan Entry", oracle="hq_challan_entry.fmx", model=M.LcDel, mode="group",
    group_fields=["challan_no", "del_date", "company_name", "do_no", "do_date", "lc_number", "buyer"],
    group_keys=["challan_no", "company_name"],
    fields=["yarn_count", "lot_no", "no_of_kg", "rate_per_kg", "curren", "unit", "status", "real_lc_com",
            "adv_adjust", "adjust_date", "rep_status", "rep_date", "remarks"],
    labels={"challan_no": "Challan No", "del_date": "Challan Date", "company_name": "Company", "do_no": "D.O No",
            "do_date": "D.O Date", "lc_number": "L/C No", "buyer": "Buyer", "yarn_count": "Count", "lot_no": "Lot No",
            "no_of_kg": "Qty in Kg", "rate_per_kg": "Rate", "curren": "Currency", "status": "Status",
            "real_lc_com": "Real L/C Com.", "adv_adjust": "Advance Adjust", "adjust_date": "Adjust Date",
            "rep_status": "Replace Status", "rep_date": "Return / Replace Date"},
    lov={"company_name": "company", "real_lc_com": "company"},
    choices={"curren": CURR, "status": STATUS, "rep_status": REP_STATUS, "unit": ["KG", "LBS"]},
    required=["challan_no", "del_date", "company_name", "do_no"],
    line_required=["yarn_count", "no_of_kg"],
    line_calc={"amount": ("Amount", "v('no_of_kg')*v('rate_per_kg')"),
               "balance": ("Balance", "v('no_of_kg')-v('adv_adjust')")},      # :BALANCE := :NO_OF_KG - :ADV_ADJUST
    line_totals=["no_of_kg", "amount"],
    list_columns=[("Challan No", "challan_no"), ("Date", "del_date"), ("Company", "company_name"),
                  ("D.O No", "do_no"), ("L/C No", "lc_number"), ("Buyer", "buyer__buyer_name")],
    search=["challan_no__icontains", "do_no__icontains", "lc_number__icontains", "buyer__buyer_name__icontains",
            "company_name__iexact"],
    order=["-del_date", "-first"],
    fill={"do_no": challan_fill_do},
    clean=challan_clean, warn=challan_warn,
    group_defaults=lambda: {"del_date": date.today() - timedelta(days=1)},     # :DEL_DATE := SYSDATE - 1
    note="Pick the D.O No to fill L/C, buyer and the D.O's counts",
))


# =========================================================================== Challan With Invoice Number (CHALLAN_BILL)

register(Screen(
    key="challan_bill", title="Challan With Invoice Number", oracle="CHALLAN_BILL.fmx", model=M.BillDet, mode="grid",
    fields=["challan_no", "del_date", "adjust_qty"],
    labels={"challan_no": "Challan No", "del_date": "Del Date", "adjust_qty": "Adjust Qty"},
    grid_readonly=[("Invoice No", lambda o: o.bill.invoice_no and int(o.bill.invoice_no)),
                   ("Invoice Date", lambda o: o.bill.invoice_date), ("Company", lambda o: o.bill.company_name),
                   ("L/C No", lambda o: o.bill.lc_number), ("Buyer", lambda o: o.bill.buyer.buyer_name if o.bill.buyer else ""),
                   ("D.O", lambda o: o.do_number), ("D.O Date", lambda o: o.do_date)],
    grid_filters=[("q", "Search", ["challan_no__icontains", "bill__lc_number__icontains",
                                   "bill__buyer__buyer_name__icontains"], "search"),
                  ("inv", "Invoice No", "bill__invoice_no", "text"),
                  ("company", "Company", "bill__company_name__iexact", "text")],
    order=["-bill__invoice_date", "challan_no"],
    note="challans of each bill (BILL_DET); edit the challan no / date / adjust qty",
))


# =========================================================================== Bill Entry (bill_enrty)

def bill_invoice_no(obj):
    """PRE-INSERT: NVL(MAX(INVOICE_NO),0)+1 for the company and the year of the invoice date."""
    return next_number(M.BillMaster, "invoice_no", company_name=obj.company_name,
                       invoice_date__year=(obj.invoice_date or date.today()).year)


def _do_code_number(do_no):
    """BILL_DET.DO_NUMBER is a NUMBER: keep a numeric D.O no as is, else store that D.O's DO_CODE."""
    s = (do_no or "").strip()
    if s.isdigit():
        return int(s)
    code = M.DoMaster.objects.filter(do_number=s).values_list("do_code", flat=True).first()
    return int(code) if code is not None else None


def bill_fill_lc(value, request):
    """LC_NUMBER: L/C date, buyer; delivered D.O/challans and counts of the L/C (LC_DEL, REP_STATUS='NOR')."""
    lc = M.LcMaster.objects.filter(lc_number=value).first()
    if not lc:
        return {"error": "L/C not found"}
    dels = M.LcDel.objects.filter(lc_number=value, rep_status="NOR").order_by("do_date", "del_date")
    dos = [{"do_number": _do_code_number(d.do_no), "do_date": _d(d.do_date), "challan_no": d.challan_no,
            "del_date": _d(d.del_date), "adjust_qty": d.no_of_kg} for d in dels]
    counts = {}
    for d in dels:
        k = (d.yarn_count_id, d.rate_per_kg, d.curren)
        counts.setdefault(k, Decimal(0))
        counts[k] += dec(d.no_of_kg)
    lines = [{"yarn_count": k[0] or "", "no_of_kg": v, "rate_per_kg": k[1], "curren": k[2]} for k, v in counts.items()]
    return {"master": {"lc_date": _d(lc.lc_date), "buyer": lc.buyer_id or "", "company_name": lc.company_name},
            "children": {"dos": dos, "counts": lines}, "info": f"{len(dos)} delivery line(s) found for the L/C."}


register(Screen(
    key="bill", title="Invoice or Bill Entry", oracle="bill_enrty.fmx", model=M.BillMaster,
    fields=["company_name", "invoice_date", "lc_number", "lc_date", "buyer"],
    labels={"company_name": "Company", "invoice_date": "Invoice Date", "lc_number": "L/C Number",
            "lc_date": "L/C Date", "buyer": "Buyer Name"},
    lov={"company_name": "company"}, required=["company_name", "invoice_date", "lc_number"],
    key_field="inv_code", key_label="Inv Code",
    numbers={"invoice_no": bill_invoice_no},
    readonly=[("Invoice No", lambda o: int(o.invoice_no) if o.invoice_no is not None else "")],
    children=[
        Child(M.BillDet, "dos", "D.O / Challan", parent_key="inv_code", link="bill_id",
              fields=["do_number", "do_date", "challan_no", "del_date", "adjust_qty"],
              labels={"do_number": "Do Number", "do_date": "Do Date", "challan_no": "Challan No",
                      "del_date": "Delivery Date", "adjust_qty": "Adjust Qnty"},
              totals=["adjust_qty"], note="Do Number is a number in Oracle: for text D.O numbers (e.g. EX-000001) the D.O code is kept."),
        Child(M.BillDetail, "counts", "Counts", parent_key="inv_code", link="bill_id",
              fields=["yarn_count", "no_of_kg", "rate_per_kg", "curren"],
              labels={"yarn_count": "Count Name", "no_of_kg": "No of Kg", "rate_per_kg": "Rate Per Kg", "curren": "Currency"},
              choices={"curren": CURR}, calc={"amount": ("Amount", "v('no_of_kg')*v('rate_per_kg')")},
              totals=["no_of_kg", "amount"], required=["yarn_count"]),
    ],
    list_columns=[("Inv Code", lambda o: int(o.inv_code)), ("Invoice No", lambda o: o.invoice_no and int(o.invoice_no)),
                  ("Date", "invoice_date"), ("Company", "company_name"), ("L/C No", "lc_number"), ("Buyer", "buyer__buyer_name")],
    search=["lc_number__icontains", "buyer__buyer_name__icontains", "company_name__iexact", "do_lines__challan_no__icontains"],
    order=["-invoice_date", "-inv_code"],
    fill={"lc_number": bill_fill_lc},
    note="pick the L/C to fill the D.O / challan and count lines",
))


# =========================================================================== Bill of Exchange (exchange)

def exchange_inv_no(obj):
    """INV_NO = <company>/EX.YARN/<year>/<n>, n = highest number of that company and year + 1.
    (Oracle had the year '2015' typed into the form.)"""
    company = M.LcMaster.objects.filter(lc_number=obj.mast_lc).values_list("company_name", flat=True).first() or "MCTM"
    year = (obj.inv_date or date.today()).year
    prefix = f"{company.strip()}/EX.YARN/{year}/"
    n = 0
    for no in M.BillExchange.objects.filter(inv_no__startswith=prefix).values_list("inv_no", flat=True):
        tail = no[len(prefix):]
        digits = "".join(ch for ch in tail if ch.isdigit()) if tail[:1].isdigit() else ""
        if digits:
            n = max(n, int(digits[:9]))
    return f"{prefix}{n + 1}"


def exchange_fill_lc(value, request):
    lc = M.LcMaster.objects.filter(lc_number=value).select_related("buyer").first()
    if not lc:
        return {"error": "L/C not found"}
    pis = _lc_pis(lc.lc_number)
    # WHEN-NEW-BLOCK-INSTANCE (DOC_PI): PIs of the L/C (of the invoice's company)
    dates = dict(M.PiMaster.objects.filter(pi_number__in=pis).values_list("pi_number", "pi_date"))
    counts = {}
    for d in M.PiDetail.objects.filter(pi__pi_number__in=pis).values("yarn_count_id", "unit_price", "no_of_kg"):
        k = (d["yarn_count_id"], d["unit_price"])
        counts[k] = counts.get(k, Decimal(0)) + dec(d["no_of_kg"])
    drawn = _bank_name(lc.lc_op_bank_cd)
    return {"master": {"mast_lc_date": _d(lc.lc_date), "cust_code": lc.buyer_id or "", "curren": lc.curren,
                       "drawn_under": drawn, "buy_bank": lc.lc_op_bank_cd or "", "neg_bank": lc.adv_bank_cd or "",
                       "master_lc": lc.mast_lcn_no, "export_fab_lc": lc.exp_fab_lc_no},
            "children": {"pis": [{"pi_no": p, "pi_date": _d(dates.get(p))} for p in pis],
                         "counts": [{"yarn_count": k[0] or "", "tot_qty": v, "kgs_bag": 50, "unit_price": k[1]}
                                    for k, v in counts.items()]},
            "info": f"L/C value {dec(lc.lc_value):,.2f} {lc.curren}; invoices so far "
                    f"{dec(M.BillExchange.objects.filter(mast_lc=lc.lc_number).aggregate(s=Sum('bill_exch'))['s']):,.2f}"}


def exchange_warn(form, sets, obj):
    """POST-CHANGE (BILL_EXCHANGE_DET.TOT_QTY): per count, invoice qty > L/C qty of that count
    (SUM PI_DETAILS.NO_OF_KG of the L/C's PIs) -> ABC_MESSAGE('INVOICE QTY CROSS THE LC QTY'), no RAISE."""
    lc = form.cleaned_data.get("mast_lc")
    if not lc:
        return []
    pis = _lc_pis(lc)
    out = []
    for f in sets["counts"].forms:
        c = getattr(f, "cleaned_data", None) or {}
        if c.get("DELETE") or not c.get("yarn_count") or not c.get("tot_qty"):
            continue
        code = c["yarn_count"].count_code if hasattr(c["yarn_count"], "count_code") else c["yarn_count"]
        lc_qty = dec(M.PiDetail.objects.filter(pi__pi_number__in=pis, yarn_count_id=code).aggregate(s=Sum("no_of_kg"))["s"])
        if dec(c["tot_qty"]) > lc_qty:
            out.append(f"INVOICE QTY CROSS THE LC QTY: count {code}, invoice {dec(c['tot_qty']):,.2f} kg, L/C {lc_qty:,.2f} kg.")
    return out


def exchange_store_bank(obj):
    """KEY-NEXT-ITEM (DRAWN_UNDER): when the buyer's bank is empty, find the bank whose name = Drawn Under."""
    if not obj.buy_bank_id and obj.drawn_under:
        obj.buy_bank_id = M.Bank.objects.filter(bank_name__iexact=obj.drawn_under.strip()).values_list("bank_code", flat=True).first()
    return obj.buy_bank_id


def _oracle_date(d):
    return d.strftime("%d-%b-%y").upper() if d else ""           # Oracle default DD-MON-RR


def exchange_after(obj, request, is_new):
    """KEY-NEXT-ITEM (UNIT_PRICE) / POST-CHANGE (TOT_PRICE):
         BILL_EXCH := G_TOTAL_AMOUNT (sum of qty x price)
         TOTAL_BAG := SUM(LC_DETAIL.PI_VALUE) of the L/C            (the L/C value, despite the name)
         TOT_BG    := TOTAL_BAG - (other invoices of the L/C + this one)   (L/C balance)
       KEY-NEXT-ITEM (EXPORT_FAB_LC): REMARKS / REMARKS_TRUCK texts when empty."""
    rows = M.BillExchangeDet.objects.filter(bill_exchange_id=obj.inv_no)
    obj.bill_exch = sum((dec(r.tot_qty) * dec(r.unit_price) for r in rows), Decimal(0)).quantize(Decimal("0.01"))
    lc_value = dec(M.LcDetail.objects.filter(lc__lc_number=obj.mast_lc).aggregate(s=Sum("pi_value"))["s"])
    others = dec(M.BillExchange.objects.filter(mast_lc=obj.mast_lc).exclude(pk=obj.pk).aggregate(s=Sum("bill_exch"))["s"])
    upd = {"bill_exch": obj.bill_exch, "total_bag": f"{lc_value:.2f}", "tot_bg": f"{lc_value - (others + obj.bill_exch):.2f}"}
    if not obj.remarks:
        upd["remarks"] = f"ISSUEING BANK {obj.drawn_under} DELIVERY AGAINST {obj.export_fab_lc} & {obj.master_lc}"[:500]
    if not obj.remarks_truck:
        upd["remarks_truck"] = (f"GOODS TRANSIT AGAINST L/C NO. {obj.mast_lc} DT {_oracle_date(obj.mast_lc_date)} OF "
                                f"{obj.drawn_under}OPENED AGAINST {obj.master_lc}& {obj.export_fab_lc}")[:1000]
    M.BillExchange.objects.filter(pk=obj.pk).update(**upd)


def _bags(row):
    """:NO_BAGS := :TOT_QTY / :KGS_BAG (50 kg a bag)."""
    kgs = dec(row.kgs_bag) or Decimal(50)
    return (dec(row.tot_qty) / kgs).quantize(Decimal("0.01"))


register(Screen(
    key="exchange", title="Bill of Exchange", oracle="exchange.fmx", model=M.BillExchange,
    fields=["inv_date", "mast_lc", "mast_lc_date", "cust_code", "curren", "sight", "neg_bank", "buy_bank", "drawn_under",
            "master_lc", "export_fab_lc", "sub_lc", "sub_lc1", "proforma_inv", "certi_origin", "type_of_doc",
            "serial_no", "remarks", "remarks_truck"],
    labels={"inv_date": "Invoice Date", "mast_lc": "L/C No", "mast_lc_date": "L/C Date", "cust_code": "Customer",
            "curren": "Currency", "sight": "Sight (days)", "neg_bank": "Negotiating Bank", "buy_bank": "Buyer's Bank",
            "drawn_under": "Drawn Under", "master_lc": "Master L/C", "export_fab_lc": "Export Fabric L/C",
            "sub_lc": "Sub L/C", "sub_lc1": "Sub L/C (2)", "proforma_inv": "Proforma Invoice",
            "certi_origin": "Certificate of Origin", "type_of_doc": "Type of Doc", "serial_no": "Serial No",
            "remarks": "Remarks", "remarks_truck": "Truck Remarks"},
    lov={"cust_code": "buyer"}, choices={"curren": CURR}, required=["inv_date", "mast_lc"],
    key_field="inv_no", key_label="Invoice No", new_key=exchange_inv_no,
    readonly=[("Bill Amount", lambda o: f"{dec(o.bill_exch):,.2f}"), ("L/C Value", lambda o: o.total_bag),
              ("L/C Balance", lambda o: o.tot_bg)],
    store={"buy_bank_id": exchange_store_bank},
    children=[
        Child(M.BillExchangeDet, "counts", "Counts", parent_key="inv_no", link="bill_exchange_id",
              fields=["yarn_count", "tot_qty", "kgs_bag", "unit_price"],
              labels={"yarn_count": "Count", "tot_qty": "Total Qty (Kg)", "kgs_bag": "Kg / Bag", "unit_price": "Unit Price"},
              defaults={"kgs_bag": Decimal(50)}, store={"no_bags": _bags},
              calc={"bags": ("Bags", "v('tot_qty')/(v('kgs_bag')||50)"), "amount": ("Amount", "v('tot_qty')*v('unit_price')")},
              totals=["tot_qty", "bags", "amount"], required=["yarn_count", "tot_qty"]),
        Child(M.DocPi, "pis", "Proforma Invoices", parent_key="inv_no", link="inv_no",
              fields=["pi_no", "pi_date"], labels={"pi_no": "PI No", "pi_date": "PI Date"}, extra=3,
              store={"pi_date": lambda r: r.pi_date or M.PiMaster.objects.filter(pi_number=r.pi_no)
                     .values_list("pi_date", flat=True).first()}),          # KEY-NEXT-ITEM (DOC_PI.PI_NO)
    ],
    list_columns=[("Invoice No", "inv_no"), ("Date", "inv_date"), ("L/C No", "mast_lc"), ("Amount", "bill_exch"),
                  ("Currency", "curren"), ("Drawn Under", "drawn_under")],
    search=["inv_no__icontains", "mast_lc__icontains", "drawn_under__icontains", "master_lc__icontains", "proforma_inv__icontains"],
    order=["-inv_date", "-inv_no"],
    fill={"mast_lc": exchange_fill_lc}, warn=exchange_warn, after_save=exchange_after,
    note="pick the L/C to fill banks, PIs and counts; amount and bags are totalled on save",
))


# =========================================================================== Documents (DOC_REC)

def docs_fill_lc(value, request):
    lc = M.LcMaster.objects.filter(lc_number=value).first()
    if not lc:
        return {"error": "L/C not found"}
    del_value = sum((dec(d["no_of_kg"]) * dec(d["rate_per_kg"])
                     for d in M.LcDel.objects.filter(lc_number=value).values("no_of_kg", "rate_per_kg")), Decimal(0))
    return {"master": {"lc_date": _d(lc.lc_date), "buyer": lc.buyer_id or "", "appl_bank": lc.lc_op_bank_cd or "",
                       "bank": lc.adv_bank_cd or "", "expairy_date": _d(lc.expire_date), "curren": lc.curren,
                       "company_name": lc.company_name},
            "info": f"Delivered value {del_value:,.2f}; counts: {lc_count_qty(value)[:200]}"}


def docs_fill_inv(value, request):
    """Commercial invoice (BILL_EXCHANGE.INV_NO): L/C, amount, bags."""
    bx = M.BillExchange.objects.filter(inv_no=value).first()
    if not bx:
        return {"info": "Invoice not in Bill of Exchange (type the details)."}
    lc = M.LcMaster.objects.filter(lc_number=bx.mast_lc).first()
    bags = M.BillExchangeDet.objects.filter(bill_exchange_id=bx.inv_no).aggregate(s=Sum("no_bags"))["s"]
    out = {"doc_date": _d(bx.inv_date), "lc_number": bx.mast_lc, "amount": bx.bill_exch, "curren": bx.curren,
           "sight": bx.sight, "lc_qty": bags}
    if lc:
        out.update({"lc_date": _d(lc.lc_date), "buyer": lc.buyer_id or "", "appl_bank": lc.lc_op_bank_cd or "",
                    "bank": lc.adv_bank_cd or "", "expairy_date": _d(lc.expire_date), "company_name": lc.company_name})
    return {"master": out}


def buyer_sub_date(doc_date):
    """Relice_ENTRY KEY-NEXT-ITEM (DOC_DATE): next day, or +3 when the next day is a Friday."""
    if not doc_date:
        return None
    return doc_date + timedelta(days=3 if (doc_date + timedelta(days=1)).weekday() == 4 else 1)


def docs_store_common(obj):
    """KEY-NEXT-ITEM (COM_INV / LC_NUMBER) and PRE-INSERT values:
       LC_QTY (bags of the invoice), COUNT_NAME = LC_COUNT_QTY, DEL_QTY = delivered value of the L/C,
       CURREN from the L/C, DEL_COM_DATE = DEL_COMP(SUM(DOC_REC.AMOUNT up to DOC_DATE), L/C), DAILY_RCV_DATE."""
    if obj.com_inv and obj.lc_qty is None:
        obj.lc_qty = M.BillExchangeDet.objects.filter(bill_exchange_id=obj.com_inv).aggregate(s=Sum("no_bags"))["s"]
    if obj.lc_number:
        if obj.del_qty is None:
            obj.count_name = lc_count_qty(obj.lc_number)[:200]
        obj.del_qty = sum((dec(d["no_of_kg"]) * dec(d["rate_per_kg"])
                           for d in M.LcDel.objects.filter(lc_number=obj.lc_number).values("no_of_kg", "rate_per_kg")), Decimal(0))
        if not obj.curren:
            obj.curren = M.LcMaster.objects.filter(lc_number=obj.lc_number).values_list("curren", flat=True).first() or ""
        if not obj.lc_date:
            obj.lc_date = M.LcMaster.objects.filter(lc_number=obj.lc_number).values_list("lc_date", flat=True).first()
        b_amnt = M.DocRec.objects.filter(lc_number=obj.lc_number, doc_date__lte=obj.doc_date or date.today()) \
            .aggregate(s=Sum("amount"))["s"]
        obj.del_com_date = del_comp(b_amnt, obj.lc_number)
    if not obj.pk:
        obj.daily_rcv_date = date.today()                              # PRE-INSERT: DAILY_RCV_DATE := SYSDATE
    return obj.del_qty


def buyer_docs_store(obj):
    docs_store_common(obj)
    if obj.doc_date and not obj.buyer_sub_date:
        obj.buyer_sub_date = buyer_sub_date(obj.doc_date)
    if obj.doc_rec_date:                     # PRE-UPDATE: REG_INV_NO := REG_SERIAL_NO||'-'||SUBSTR(COM_INV,18)
        obj.reg_inv_no = f"{obj.reg_serial_no}-{(obj.com_inv or '')[17:]}"
    return obj.del_qty


SIGHT_DAYS = {"90", "120", "150", "180"}
CHARGES = ["isu_b_char_disc", "isu_b_char_tel", "isu_b_char_hndl", "isu_b_char_reim", "isu_b_char_othr",
           "adv_b_char_hand", "adv_b_char_stan", "adv_b_char_tax", "adv_b_char_lcd", "adv_b_char_othr"]


def p_reliz_amnt(obj):
    """M_DOCS_ENTRY KEY-NEXT-ITEM (ADV_B_CHAR_OTHR), then (OVERDUE_INT):
       P_RELIZ_AMNT := AMOUNT - (ADV other+L/C+tax+stamp+handling + ISU other+telex+discrepancy) + OVERDUE_INT"""
    charges = sum(dec(getattr(obj, f)) for f in ("adv_b_char_othr", "adv_b_char_lcd", "adv_b_char_tax", "adv_b_char_stan",
                                                 "adv_b_char_hand", "isu_b_char_othr", "isu_b_char_tel", "isu_b_char_disc"))
    return dec(obj.amount) - charges + dec(obj.overdue_int)


def bank_docs_store(obj):
    docs_store_common(obj)
    sight = str(obj.sight or "").strip()
    if obj.baccept_date:
        if sight.lower() == "sight":                  # WHEN-VALIDATE-ITEM (BACCEPT_DATE)
            obj.maturity_date = obj.baccept_date
            obj.p_reliz_date = obj.baccept_date
        elif sight in SIGHT_DAYS and not obj.maturity_date:   # KEY-NEXT-ITEM (BACCEPT_DATE)
            obj.maturity_date = obj.baccept_date + timedelta(days=int(sight))
    if obj.bank_ref and obj.lc_date:                  # KEY-NEXT-ITEM (BANK_REF)
        obj.full_bil_id = f"210876{obj.lc_date.strftime('%y')}06{obj.bank_ref}01"
    if obj.amount is not None and any(getattr(obj, f) for f in CHARGES + ["overdue_int"]):
        obj.p_reliz_amnt = p_reliz_amnt(obj)
    return obj.full_bil_id


def bank_docs_clean(form, sets, obj):
    """KEY-NEXT-ITEM date checks (RAISE FORM_TRIGGER_FAILURE: the save is stopped)."""
    c, errs = form.cleaned_data, []
    sub, acc, mat, pay = c.get("bdoc_sub_date"), c.get("baccept_date"), c.get("maturity_date"), c.get("p_reliz_date")
    if sub and acc and sub > acc:
        errs.append("Acceptance Date Less than Submitted Date")
    if mat and acc and mat < acc:
        errs.append("Maturity Date Less than Submitted Date")
    if mat and pay and mat > pay:
        errs.append("Payment Date Less than Submitted Date")
    return errs


def bank_docs_warn(form, sets, obj):
    """KEY-NEXT-ITEM (BANK_REF): 'The Bill Number Already Exist' (the RAISE is commented out: warning only)."""
    ref = form.cleaned_data.get("bank_ref")
    if ref and M.DocRec.objects.filter(bank_ref=ref).exclude(pk=obj.pk if obj else None).exists():
        return ["The Bill Number Already Exist"]
    return []


DOC_LABELS = {
    "company_name": "Company", "com_inv": "Commercial Invoice", "doc_date": "Doc Date", "lc_number": "L/C Number",
    "lc_date": "L/C Date", "buyer": "Buyer", "appl_bank": "L/C Opening Bank", "bank": "Nego. Bank", "sight": "Sight",
    "nego_date": "Nego Date", "expairy_date": "Expiry Date", "lc_qty": "Qty (bags)", "amount": "Bill Amount",
    "curren": "Currency", "employee": "Received by", "doc_rec_date": "Doc Rec Date", "buyer_sub_date": "Buyer Sub Date",
    "reg_serial_no": "Reg Serial No", "remarks": "Remarks", "bdoc_sub_date": "Bank Sub Date", "bank_ref": "Bill ID",
    "baccept_date": "Acceptance Date", "maturity_date": "Maturity Date", "p_reliz_date": "Payment Date",
    "mtma_date": "MTMA Date", "bk_file_no": "Bank File No", "bk_remarks": "Bank Remarks",
    "p_reliz_amnt": "Realised Amount", "isu_b_char_disc": "Issuing bank: discrepancy", "isu_b_char_tel": "Issuing bank: telex",
    "isu_b_char_hndl": "Issuing bank: handling", "isu_b_char_reim": "Issuing bank: reimbursement",
    "isu_b_char_othr": "Issuing bank: other", "adv_b_char_hand": "Advising bank: handling",
    "adv_b_char_stan": "Advising bank: stamp", "adv_b_char_tax": "Advising bank: tax", "adv_b_char_lcd": "Advising bank: L/C",
    "adv_b_char_othr": "Advising bank: other", "overdue_int": "Overdue Interest", "over_due_amnt": "Overdue Amount",
    "adjust_claim": "Adjust / Claim", "discrip": "Discrepancy", "deposit": "Deposit", "con_rate": "Conversion Rate",
    "ex_rate_agt_loss": "Exchange Rate Loss", "lc_rcv": "L/C Received", "tran_id": "Tran ID",
}
DOC_LIST = [("Com. Invoice", "com_inv"), ("Doc Date", "doc_date"), ("L/C No", "lc_number"), ("Buyer", "buyer__buyer_name"),
            ("Amount", "amount"), ("Currency", "curren"), ("Bill ID", "bank_ref")]
DOC_SEARCH = ["com_inv__icontains", "lc_number__icontains", "buyer__buyer_name__icontains", "bank_ref__icontains",
              "bank__bank_name__icontains", "company_name__iexact"]

register(Screen(
    key="buyer_docs", title="Buyer Documents Submission", oracle="PEND_DOCS_ENTRY.fmx", model=M.DocRec,
    fields=["company_name", "com_inv", "doc_date", "lc_number", "lc_date", "buyer", "appl_bank", "bank", "sight",
            "nego_date", "expairy_date", "lc_qty", "amount", "curren", "employee", "doc_rec_date", "buyer_sub_date",
            "reg_serial_no", "remarks"],
    labels=DOC_LABELS, lov={"company_name": "company"}, choices={"curren": CURR},
    required=["company_name", "com_inv", "doc_date", "lc_number"],
    store={"del_qty": buyer_docs_store},
    readonly=[("Delivered Value", lambda o: f"{dec(o.del_qty):,.2f}"), ("Delivery Completed", lambda o: o.del_com_date),
              ("Counts", lambda o: o.count_name), ("Reg Inv No", lambda o: o.reg_inv_no)],
    list_columns=DOC_LIST, search=DOC_SEARCH, order=["-doc_date", "-pk"],
    fill={"com_inv": docs_fill_inv, "lc_number": docs_fill_lc},
    note="type the invoice no or pick the L/C to fill the rest",
))

register(Screen(
    key="bank_docs", title="Bank Documents Submission", oracle="M_DOCS_ENTRY.fmx", model=M.DocRec,
    fields=["company_name", "com_inv", "doc_date", "lc_number", "lc_date", "buyer", "appl_bank", "bank", "sight",
            "expairy_date", "amount", "curren", "lc_qty", "bdoc_sub_date", "bank_ref", "baccept_date", "maturity_date",
            "p_reliz_date", "mtma_date", "bk_file_no", "employee", "reg_serial_no", "bk_remarks", "remarks",
            "isu_b_char_disc", "isu_b_char_tel", "isu_b_char_hndl", "isu_b_char_reim", "isu_b_char_othr",
            "adv_b_char_hand", "adv_b_char_stan", "adv_b_char_tax", "adv_b_char_lcd", "adv_b_char_othr",
            "overdue_int", "over_due_amnt", "adjust_claim", "discrip"],
    labels=DOC_LABELS, lov={"company_name": "company"}, choices={"curren": CURR},
    required=["company_name", "com_inv", "lc_number", "bdoc_sub_date"],
    store={"full_bil_id": bank_docs_store},
    readonly=[("Full Bill ID", lambda o: o.full_bil_id), ("Delivered Value", lambda o: f"{dec(o.del_qty):,.2f}"),
              ("Buyer Sub Date", lambda o: o.buyer_sub_date), ("Realised Amount", lambda o: f"{dec(o.p_reliz_amnt):,.2f}")],
    list_columns=DOC_LIST + [("Bank Sub", "bdoc_sub_date"), ("Maturity", "maturity_date")],
    search=DOC_SEARCH, order=["-bdoc_sub_date", "-doc_date", "-pk"],
    fill={"com_inv": docs_fill_inv, "lc_number": docs_fill_lc}, clean=bank_docs_clean, warn=bank_docs_warn,
    calc={"reliz": ("Realised amount (calculated)",
                    "m('amount')-(m('adv_b_char_othr')+m('adv_b_char_lcd')+m('adv_b_char_tax')+m('adv_b_char_stan')"
                    "+m('adv_b_char_hand')+m('isu_b_char_othr')+m('isu_b_char_tel')+m('isu_b_char_disc'))+m('overdue_int')")},
    note="Sight: maturity = payment = acceptance date; 90/120/150/180 days: maturity = acceptance + days",
))

TOTAL_PARTS = ["deposit", "isu_b_char_disc", "isu_b_char_tel", "isu_b_char_hndl", "isu_b_char_reim", "isu_b_char_othr",
               "adv_b_char_lcd", "adv_b_char_othr", "adv_b_char_hand", "ex_rate_agt_loss"]


def realised_store(obj):
    """Relice_ENTRY formula items and triggers:
       CONV_RATE := P_RELIZ_AMNT * CON_RATE
       TOTAL     := DEPOSIT + ISU disc+tel+hndl+reim+othr + ADV lcd+othr+hand + EX_RATE_AGT_LOSS
       LC_RCV    := CONV_RATE - TOTAL + ADV_B_CHAR_STAN
       VARIANCE  := TOTAL * 100 / CONV_RATE        (percent)
       PRE-INSERT / PRE-UPDATE: TRAN_ID := NVL(MAX(TRAN_ID),0)+1 (a new number on every save)"""
    obj.conv_rate = dec(obj.p_reliz_amnt) * dec(obj.con_rate) if obj.con_rate is not None else obj.conv_rate
    obj.total = sum(dec(getattr(obj, f)) for f in TOTAL_PARTS)
    obj.lc_rcv = dec(obj.conv_rate) - dec(obj.total) + dec(obj.adv_b_char_stan)
    obj.variance = (dec(obj.total) * 100 / dec(obj.conv_rate)).quantize(Decimal("0.000001")) if dec(obj.conv_rate) else None
    obj.tran_id = next_number(M.DocRec, "tran_id")
    return obj.total


def realised_clean(form, sets, obj):
    return []


register(Screen(
    key="realised", title="Realised Entry", oracle="Relice_ENTRY.fmx", model=M.DocRec,
    fields=["p_reliz_date", "p_reliz_amnt", "overdue_int", "over_due_amnt", "con_rate", "deposit",
            "isu_b_char_disc", "isu_b_char_tel", "isu_b_char_hndl", "isu_b_char_reim", "isu_b_char_othr",
            "adv_b_char_hand", "adv_b_char_stan", "adv_b_char_tax", "adv_b_char_lcd", "adv_b_char_othr",
            "ex_rate_agt_loss", "adjust_claim", "discrip", "bk_remarks"],
    labels=DOC_LABELS, store={"total": realised_store},
    readonly=[("Commercial Invoice", lambda o: o.com_inv), ("L/C Number", lambda o: o.lc_number),
              ("Buyer", lambda o: o.buyer.buyer_name if o.buyer else ""), ("Bill ID", lambda o: o.bank_ref),
              ("Bill Amount", lambda o: f"{dec(o.amount):,.2f} {o.curren}"), ("Maturity Date", lambda o: o.maturity_date),
              ("Tran ID", lambda o: o.tran_id), ("L/C Received (saved)", lambda o: f"{dec(o.lc_rcv):,.2f}"),
              ("Variance % (saved)", lambda o: f"{dec(o.variance):,.2f}")],
    calc={"c_conv": ("Converted (CONV_RATE)", "m('p_reliz_amnt')*m('con_rate')"),
          "c_total": ("Total", "m('deposit')+m('isu_b_char_disc')+m('isu_b_char_tel')+m('isu_b_char_hndl')+m('isu_b_char_reim')"
                               "+m('isu_b_char_othr')+m('adv_b_char_lcd')+m('adv_b_char_othr')+m('adv_b_char_hand')+m('ex_rate_agt_loss')"),
          "c_lcrcv": ("L/C Received", "m('p_reliz_amnt')*m('con_rate')-(m('deposit')+m('isu_b_char_disc')+m('isu_b_char_tel')"
                                      "+m('isu_b_char_hndl')+m('isu_b_char_reim')+m('isu_b_char_othr')+m('adv_b_char_lcd')"
                                      "+m('adv_b_char_othr')+m('adv_b_char_hand')+m('ex_rate_agt_loss'))+m('adv_b_char_stan')")},
    list_columns=DOC_LIST + [("Maturity", "maturity_date"), ("Realised", "p_reliz_date"), ("Realised Amt", "p_reliz_amnt")],
    search=DOC_SEARCH, order=["-maturity_date", "-pk"], menu_new=False,
    note="search the invoice / Bill ID and open it; Converted, Total, L/C Received and Variance % are calculated on save",
))


# =========================================================================== PI Audit / L/C Audit / PI Status

register(Screen(
    key="pi_audit", title="PI Audit Screen", oracle="PI_AUDIT.fmx", model=M.PiMaster, mode="grid",
    fields=["status"], labels={"status": "Status"},
    choices={"status": [("VA", "VALIDE"), ("IN", "INVALIDE"), ("LC", "L/C")]},
    grid_readonly=[("PI Number", lambda o: o.pi_number), ("PI Date", lambda o: o.pi_date),
                   ("Company", lambda o: o.company_name), ("Buyer", lambda o: o.buyer.buyer_name if o.buyer else ""),
                   ("Validity", lambda o: o.validity_date), ("Bank", lambda o: o.bank.bank_name if o.bank else "")],
    grid_filters=[("q", "PI / Buyer", ["pi_number__icontains", "buyer__buyer_name__icontains"], "search"),
                  ("company", "Company", "company_name__iexact", "text"),
                  ("status", "Status", "status__iexact", "text"),
                  ("from", "From", "pi_date__gte", "date"), ("to", "To", "pi_date__lte", "date")],
    order=["-pi_date", "-pi_number"],
))

register(Screen(
    key="lc_audit", title="L/C Audit Screen", oracle="LC_AUDIT.fmx", model=M.LcMaster, mode="grid",
    fields=["status"], labels={"status": "Status"},
    choices={"status": [("CO", "COMPLETE"), ("IN", "INCOMPLETE")]},
    grid_readonly=[("L/C Number", lambda o: o.lc_number), ("L/C Date", lambda o: o.lc_date),
                   ("L/C Value", lambda o: f"{dec(o.lc_value):,.2f}"), ("Currency", lambda o: o.curren),
                   ("Company", lambda o: o.company_name), ("Buyer", lambda o: o.buyer.buyer_name if o.buyer else "")],
    grid_filters=[("q", "L/C / Buyer", ["lc_number__icontains", "buyer__buyer_name__icontains"], "search"),
                  ("company", "Company", "company_name__iexact", "text"),
                  ("status", "Status", "status__iexact", "text"),
                  ("from", "From", "lc_date__gte", "date"), ("to", "To", "lc_date__lte", "date")],
    order=["-lc_date", "-lc_number"],
    note="L/C Entry uses VA / IN / CN in the same column; old values stay selectable",
))

register(Screen(
    key="pi_status", title="PI Status Screen", oracle="pi_status.fmx", model=M.ValPi, mode="grid",
    fields=["tran_date", "pi_no", "status"], labels={"tran_date": "Date", "pi_no": "PI No.", "status": "Status"},
    choices={"status": [("Y", "Y"), ("N", "N")]}, grid_extra=5,
    grid_filters=[("q", "PI No", ["pi_no__icontains"], "search"),
                  ("from", "From", "tran_date__gte", "date"), ("to", "To", "tran_date__lte", "date")],
    order=["-tran_date", "-pk"],
    note="empty rows at the bottom add new PI statuses",
))


# =========================================================================== Production planning

def _user_name(request):
    u = request.user
    return (u.get_full_name() or u.username) if u.is_authenticated else ""


def _one_per_day(model, date_field, person_field):
    """'You Already Subbmited Your Machine Booking': one booking per date and person."""
    def clean(form, sets, obj):
        c = form.cleaned_data
        d, p = c.get(date_field), c.get(person_field)
        if d and p and model.objects.filter(**{date_field: d, person_field: p}).exclude(pk=obj.pk if obj else None).exists():
            return ["You Already Subbmited Your Machine Booking. Use Search to open it."]
        return []
    return clean


def _booking_chain(prefix, title, oracle, Master, Mst, Dtl, DtlDtl, Comp, Unit, revised):
    """Pre M/C Booking: booking -> buyers -> PIs -> counts -> compositions -> units/lots (6 Oracle tables).
    PI list of the form: normal booking = PIs on an L/C (PI status 'LC'); revised = revised PIs (REV_STATE 'Y',
    status VA/LC). A PI is booked once. Revised booking marks PI_MASTER.REV_MC_STAT='N' (cleared on delete).
    (The normal booking form also wrote 'N' into PI_MASTER.MC_STAT, but PI Entry keeps the Duration in days in
    that column, so here 'booked' is read from the booking tables instead.)"""
    k = lambda s: f"{prefix}_{s}" if s else prefix        # noqa: E731
    pi_fields = ["pi_no", "pi_stat"] + ([] if revised else ["pi_st"])

    def pi_problem(pi_no, buyer_code, exclude_pk=None):
        pi = M.PiMaster.objects.filter(pi_number=pi_no).first()
        if not pi:
            return f"PI {pi_no} not found"
        if buyer_code and pi.buyer_id and str(pi.buyer_id) != str(buyer_code):
            return f"PI {pi_no} belongs to another buyer ({pi.buyer_id})"
        if revised and (pi.rev_state != "Y" or pi.status not in ("VA", "LC")):
            return f"PI {pi_no} is not a revised valid PI (Revise = Y, status VA or LC)"
        if not revised and not M.LcDetail.objects.filter(pi_number=pi_no).exists():
            return f"PI {pi_no} has no L/C yet"
        if Dtl.objects.filter(pi_no=pi_no).exclude(pk=exclude_pk).exists():
            return f"PI {pi_no} is already booked"
        return None

    def buyer_clean(form, sets, obj):
        buyer = form.cleaned_data.get("buyer_code")
        out = []
        for f in sets["pis"].forms:
            c = getattr(f, "cleaned_data", None) or {}
            if c.get("pi_no") and not c.get("DELETE"):
                e = pi_problem(c["pi_no"], buyer, f.instance.pk)
                if e:
                    out.append(e)
        return out

    def pi_clean(form, sets, obj):
        pi_no = form.cleaned_data.get("pi_no")
        if not pi_no:
            return []
        buyer = Mst.objects.filter(tran_mst_id=(obj.tran_mst_mst_id if obj else None)).values_list("buyer_code", flat=True).first()
        e = pi_problem(pi_no, buyer, obj.pk if obj else None)
        return [e] if e else []

    def mark(row):
        if revised:
            M.PiMaster.objects.filter(pi_number=row.pi_no).update(rev_mc_stat="N")   # UPDATE PI_MASTER SET REV_MC_STAT='N'

    def unmark(row):
        if revised:
            M.PiMaster.objects.filter(pi_number=row.pi_no).update(rev_mc_stat="")

    def pi_fill(value, request):
        rows = []
        for d in M.PiDetail.objects.filter(pi__pi_number=value).values("yarn_count_id", "no_of_kg", "unit_price", "curren"):
            rows.append({"count_code": d["yarn_count_id"] or "", "no_of_kg": d["no_of_kg"], "unit_price": d["unit_price"],
                         "curren": d["curren"]})
        if not rows:
            return {"error": "PI not found or it has no counts"}
        return {"children": {"counts": rows}}

    def buyer_of(row):
        return Mst.objects.filter(tran_mst_id=row.tran_mst_mst_id).values_list("buyer_code", flat=True).first() or row.buyer_code

    def pi_of(row):
        return Dtl.objects.filter(pi_mst_id=row.pi_mst_mst_id).values_list("pi_no", flat=True).first() or row.pi_no

    def total(row):
        return dec(row.no_of_kg) * dec(row.unit_price)

    count_child = Child(DtlDtl, "counts", "Counts", parent_key="pi_mst_id", link="pi_mst_mst_id",
                        fields=["count_code", "no_of_kg", "unit_price", "curren"],
                        labels={"count_code": "Count", "no_of_kg": "Qty (Kg)", "unit_price": "Unit Price", "curren": "Currency"},
                        lov={"count_code": "count"}, choices={"curren": CURR}, auto_id="mcn_bk_dtl_id",
                        store={"total": total, "pi_no": pi_of}, calc={"amount": ("Total", "v('no_of_kg')*v('unit_price')")},
                        totals=["no_of_kg", "amount"], drill=k("count"), required=["count_code"])
    register(
        Screen(key=k(""), title=title, oracle=oracle, model=Master,
               fields=["mcn_bk_date", "mc_bk_person"], labels={"mcn_bk_date": "Booking Date", "mc_bk_person": "Booked by"},
               required=["mcn_bk_date", "mc_bk_person"], key_field="mc_bk_mst_id", key_label="Booking ID",
               initial=lambda r: {"mcn_bk_date": date.today(), "mc_bk_person": _user_name(r)},
               clean=_one_per_day(Master, "mcn_bk_date", "mc_bk_person"),
               children=[Child(Mst, "buyers", "Buyers", parent_key="mc_bk_mst_id", link="mc_bk_mst_mst_id",
                               fields=["buyer_code"], labels={"buyer_code": "Buyer"}, lov={"buyer_code": "buyer"},
                               auto_id="tran_mst_id", drill=k("buyer"), required=["buyer_code"])],
               list_columns=[("Booking ID", "mc_bk_mst_id"), ("Date", "mcn_bk_date"), ("Booked by", "mc_bk_person")],
               search=["mc_bk_person__icontains"], order=["-mcn_bk_date", "-mc_bk_mst_id"]),
        Screen(key=k("buyer"), title=f"{title} - Buyer", oracle=oracle, model=Mst, menu_new=False,
               fields=["buyer_code"], labels={"buyer_code": "Buyer"}, lov={"buyer_code": "buyer"}, required=["buyer_code"],
               key_field="tran_mst_id", key_label="Line ID", parent=(k(""), "mc_bk_mst_id", "mc_bk_mst_mst_id"),
               clean=buyer_clean,
               children=[Child(Dtl, "pis", "PIs", parent_key="tran_mst_id", link="tran_mst_mst_id", fields=pi_fields,
                               labels={"pi_no": "PI No", "pi_stat": "PI Status", "pi_st": "Status"}, auto_id="pi_mst_id",
                               store={"buyer_code": buyer_of}, drill=k("pi"), required=["pi_no"],
                               on_save=mark, on_delete=unmark)],
               list_columns=[("Line ID", "tran_mst_id"), ("Buyer", "buyer_code")], search=["buyer_code"]),
        Screen(key=k("pi"), title=f"{title} - PI", oracle=oracle, model=Dtl, menu_new=False,
               fields=pi_fields, labels={"pi_no": "PI No", "pi_stat": "PI Status", "pi_st": "Status"}, required=["pi_no"],
               key_field="pi_mst_id", key_label="Line ID", parent=(k("buyer"), "tran_mst_id", "tran_mst_mst_id"),
               store={"buyer_code": buyer_of}, children=[count_child], fill={"pi_no": pi_fill}, clean=pi_clean,
               after_save=lambda o, r, n: mark(o), after_delete=unmark,
               list_columns=[("Line ID", "pi_mst_id"), ("PI No", "pi_no"), ("Buyer", "buyer_code")],
               search=["pi_no__icontains"], note="pick the PI to fill its counts"),
        Screen(key=k("count"), title=f"{title} - Count", oracle=oracle, model=DtlDtl, menu_new=False,
               fields=["count_code", "no_of_kg", "unit_price", "curren"],
               labels={"count_code": "Count", "no_of_kg": "Qty (Kg)", "unit_price": "Unit Price", "curren": "Currency"},
               lov={"count_code": "count"}, choices={"curren": CURR}, required=["count_code"],
               key_field="mcn_bk_dtl_id", key_label="Line ID", parent=(k("pi"), "pi_mst_id", "pi_mst_mst_id"),
               store={"total": total, "pi_no": pi_of},
               children=[Child(Comp, "comps", "Composition", parent_key="mcn_bk_dtl_id", link="mcn_bk_dtl_dtl_id",
                               fields=["comp"], labels={"comp": "Composition"}, auto_id="comp_dtl_id", drill=k("comp"))],
               list_columns=[("Line ID", "mcn_bk_dtl_id"), ("PI", "pi_no"), ("Count", "count_code"), ("Kg", "no_of_kg")],
               search=["pi_no__icontains", "count_code"]),
        Screen(key=k("comp"), title=f"{title} - Composition", oracle=oracle, model=Comp, menu_new=False,
               fields=["comp"], labels={"comp": "Composition"}, key_field="comp_dtl_id", key_label="Line ID",
               parent=(k("count"), "mcn_bk_dtl_id", "mcn_bk_dtl_dtl_id"),
               children=[Child(Unit, "units", "Units / Lots", parent_key="comp_dtl_id", link="comp_dtl_dtl_id",
                               fields=["unit", "lot_no", "qnty"], labels={"unit": "Unit", "lot_no": "Lot No", "qnty": "Qty"},
                               totals=["qnty"])],
               list_columns=[("Line ID", "comp_dtl_id"), ("Composition", "comp")], search=["comp__icontains"]),
    )


_booking_chain("mcbk", "Pre M/C Booking", "MC_BK_UP_UP.fmx", M.McnBkMaster, M.McnBkMst, M.McnBkDtl, M.McnBkDtlDtl,
               M.CompDtl, M.UnitDtl, revised=False)
_booking_chain("rmcbk", "Revised Pre M/C Booking", "MCN_BK_REVS.fmx", M.RevsMcnBkMaster, M.RevsMcnBkMst, M.RevsMcnBkDtl,
               M.RevsMcnBkDtlDtl, M.RevsCompDtl, M.RevsUnitDtl, revised=True)


def _skfl_chain(prefix, title, oracle, Mst, Cnt, Comp, Unit, cnt_link, comp_link, unit_link, revised):
    """SKFL Pre M/C Booking: booking -> counts (from open SKFL requisitions) -> compositions -> units/lots.
    Open requisitions: SKFL_REQ_MAST.MCN_STAT IS NULL (revised: REQ_STAT='REV' AND REV_STAT IS NULL).
    Booking a requisition count sets MCN_STAT='N' (revised: REV_STAT='N'); deleting the line clears it."""
    k = lambda s: f"{prefix}_{s}" if s else prefix        # noqa: E731
    flag = "rev_stat" if revised else "mcn_stat"
    cnt_fields = ["req_no", "count_code", "no_of_kg", "unit_price", "curren", "mcn_stat", "stat"]
    labels = {"req_no": "Req No", "count_code": "Count", "no_of_kg": "Qty (Kg)", "unit_price": "Unit Price",
              "curren": "Currency", "mcn_stat": "M/C Status", "stat": "Status", "comp": "Composition",
              "unit": "Unit", "lot_no": "Lot No", "qnty": "Qty"}
    total = lambda r: dec(r.no_of_kg) * dec(r.unit_price)  # noqa: E731

    def open_reqs():
        qs = M.SkflReqMast.objects.all()
        qs = qs.filter(req_stat="REV", rev_stat="").exclude(mcn_stat="") if revised else qs.filter(mcn_stat="")
        return qs.order_by("req_no", "count_code")

    def fill(value, request):
        rows = [{"req_no": r.req_no, "count_code": r.count_code, "no_of_kg": r.req_qnty, "unit_price": r.unit_price,
                 "curren": r.currenc} for r in open_reqs()[:200]]
        return {"children": {"counts": rows},
                "info": f"{len(rows)} open requisition count(s)" if rows else "No open requisitions"}

    def mark(row):
        if row.req_no:
            M.SkflReqMast.objects.filter(req_no=row.req_no, count_code=row.count_code).update(**{flag: "N"})

    def unmark(row):
        if row.req_no:
            M.SkflReqMast.objects.filter(req_no=row.req_no, count_code=row.count_code).update(**{flag: ""})

    register(
        Screen(key=k(""), title=title, oracle=oracle, model=Mst, fields=["tran_date", "req_person"],
               labels={"tran_date": "Booking Date", "req_person": "Requested by"}, required=["tran_date", "req_person"],
               key_field="tran_mst_id", key_label="Booking ID",
               initial=lambda r: {"tran_date": date.today(), "req_person": _user_name(r)},
               clean=_one_per_day(Mst, "tran_date", "req_person"), fill={"tran_date": fill},
               children=[Child(Cnt, "counts", "Counts", parent_key="tran_mst_id", link=cnt_link, fields=cnt_fields,
                               labels=labels, lov={"count_code": "count"}, choices={"curren": CURR},
                               auto_id="count_mst_id", store={"total": total},
                               calc={"amount": ("Total", "v('no_of_kg')*v('unit_price')")}, totals=["no_of_kg", "amount"],
                               drill=k("count"), required=["count_code"], on_save=mark, on_delete=unmark)],
               list_columns=[("Booking ID", "tran_mst_id"), ("Date", "tran_date"), ("Requested by", "req_person")],
               search=["req_person__icontains"], order=["-tran_date", "-tran_mst_id"],
               note="the booking date loads the open SKFL requisitions as count lines"),
        Screen(key=k("count"), title=f"{title} - Count", oracle=oracle, model=Cnt, menu_new=False,
               fields=cnt_fields, labels=labels, lov={"count_code": "count"}, choices={"curren": CURR},
               required=["count_code"], key_field="count_mst_id", key_label="Line ID",
               parent=(k(""), "tran_mst_id", cnt_link), store={"total": total},
               after_save=lambda o, r, n: mark(o), after_delete=unmark,
               children=[Child(Comp, "comps", "Composition", parent_key="count_mst_id", link=comp_link, fields=["comp"],
                               labels=labels, auto_id="comp_mst_id", drill=k("comp"))],
               list_columns=[("Line ID", "count_mst_id"), ("Req No", "req_no"), ("Count", "count_code"), ("Kg", "no_of_kg")],
               search=["req_no__icontains", "count_code"]),
        Screen(key=k("comp"), title=f"{title} - Composition", oracle=oracle, model=Comp, menu_new=False,
               fields=["comp"], labels=labels, key_field="comp_mst_id", key_label="Line ID",
               parent=(k("count"), "count_mst_id", comp_link),
               children=[Child(Unit, "units", "Units / Lots", parent_key="comp_mst_id", link=unit_link,
                               fields=["unit", "lot_no", "qnty"], labels=labels, totals=["qnty"])],
               list_columns=[("Line ID", "comp_mst_id"), ("Composition", "comp")], search=["comp__icontains"]),
    )


_skfl_chain("skfl", "SKFL Pre M/C Booking", "SKFL_MCN_BK.fmx", M.SkflMcnBkMst, M.SkflReqCountDtl, M.SkflCompDtl,
            M.SkflUnitDtl, cnt_link="booking_id", comp_link="req_count_id", unit_link="comp_id", revised=False)
_skfl_chain("rskfl", "Revised SKFL Pre M/C Booking", "skfl_mcn_bk_revs.fmx", M.RvSkflMcnBkMst, M.RvSkflReqCountDtl,
            M.RvSkflCompDtl, M.RvSkflUnitDtl, cnt_link="tran_mst_mst_id", comp_link="count_mst_mst_id",
            unit_link="comp_mst_mst_id", revised=True)

register(Screen(
    key="prod_day", title="Production Per Day", oracle="production_per_day.fmx", model=M.PerDayProdMst,
    fields=["tran_date", "company", "unit", "emp_name"],
    labels={"tran_date": "Date", "company": "Company", "unit": "Unit", "emp_name": "Name"},
    lov={"company": "company"}, required=["tran_date", "company", "emp_name"],           # 'Please Enter Name'
    initial=lambda r: {"tran_date": date.today(), "emp_name": _user_name(r)},
    key_field="tran_mst_id", key_label="Entry ID",
    children=[Child(M.PerDayProdDtl, "groups", "Production by Count Group", parent_key="tran_mst_id", link="tran_mst_mst_id",
                    fields=["group_code", "prod_qnty"], labels={"group_code": "Count Group", "prod_qnty": "Production Qty"},
                    lov={"group_code": "count_group"}, totals=["prod_qnty"], extra=8, required=["group_code"])],
    list_columns=[("Entry ID", "tran_mst_id"), ("Date", "tran_date"), ("Company", "company"), ("Unit", "unit"),
                  ("Name", "emp_name")],
    search=["company__iexact", "unit__icontains", "emp_name__icontains"], order=["-tran_date", "-tran_mst_id"],
))
