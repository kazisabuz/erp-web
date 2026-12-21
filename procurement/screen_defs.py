"""
Procurement module input screens (Oracle forms of D:\\Procurment\\Form, menu sms_menu.mmb), for the generic
screen engine (sales/screens.py).

PR_REP_MST holds every procurement document; TRAN_TYPE tells which:
  RG  requisition (Req_sp_item)            -> approvals: Store Manager, ED, MD, All Approval (same records)
  PUR purchase / work order (nor_sp_item, pur_sp_item, ex_pur_sp_item)
  BOK booking of raw cotton (BOOKIN_SP_ITEM) -> L/C information on the booking (LC_sp_item)
Lines are PR_REG_DTL (REG_DTL_ID = PR_REP_MST.REG_MST_ID).
"""
from datetime import date
from decimal import Decimal

from django.db.models import Exists, OuterRef, Q, Sum

from factory import models as FM
from factory.stock import sp_stock
from factory.screen_defs import _both, _gv, _initcap, _name, _no_negative, _numbering, _rows, text_no
from sales import screens as S
from sales.screens import Child, Screen, dec, next_number, register

from . import models as P

GROUP = "Procurement"
YES_NO = [("Y", "Approved"), ("N", "Not approved")]


# =========================================================================== lists of values

def _lov(qs, value, label):
    out = []
    for o in qs:
        v = getattr(o, value)
        if v in (None, ""):
            continue
        txt = label(o) if callable(label) else getattr(o, label)
        out.append((str(_gv(v) if not isinstance(v, str) else v), f"{(txt or '').strip()} ({_gv(v) if not isinstance(v, str) else v})"))
    return out


S.LOVS.update({
    "pr_supp_cat": lambda: _lov(P.SuppCatagory.objects.order_by("catagory_name"), "catagory_code", "catagory_name"),
    # bank and cotton group: the single master lists (masterdata/models.py)
    "pr_bank": lambda: _lov(P.Bank.objects.order_by("bank_name"), "bank_code",
                            lambda o: f"{o.bank_name}{', ' + o.branch_name if o.branch_name else ''}"),
    "pr_cond": lambda: _lov(P.CondEntry.objects.order_by("cond_code"), "cond_code", "cond_name"),
    "pr_rc_group": lambda: _lov(P.CottonGroup.objects.order_by("cotton_group"), "cotton_mst_id", "cotton_group"),
    # requisitions approved by the Store Manager and the ED: what purchases and work orders are made from
    "pr_requisition": lambda: [(r.reg_no, f"Req {r.reg_no}  {r.reg_date or ''}  {_name(FM.Dept, 'dept_id', r.reg_dept, 'dept_name') if str(r.reg_dept or '').isdigit() else r.reg_dept}")
                               for r in P.PrRepMst.objects.filter(tran_type="RG", store_mgr="Y", ed_ev="Y").exclude(reg_no="")
                               .order_by("-reg_mst_id")[:2000]],
    # every requisition (for the requisition print)
    "pr_req_all": lambda: [(r.reg_no, f"Req {r.reg_no}  {r.reg_date or ''}")
                           for r in P.PrRepMst.objects.filter(tran_type="RG").exclude(reg_no="").order_by("-reg_mst_id")[:2000]],
    "pr_work_order": lambda: [(r.ord_no, f"{r.ord_no}  {r.work_or_date or ''}")
                              for r in P.PrRepMst.objects.filter(tran_type="PUR").exclude(ord_no="").order_by("-reg_mst_id")[:2000]],
})


# =========================================================================== helpers

def _supplier_name(o):
    return _name(FM.StSupplier, "st_supplier_id", o.sypplyer_code, "supp_name") or o.sypplyer_name


def _dept_name(o):
    v = str(o.reg_dept or "").strip()
    return _name(FM.Dept, "dept_id", v, "dept_name") if v.isdigit() else v


def _person_name(o):
    from core.models import EmpInfo
    v = str(o.req_person or "").strip()
    return (EmpInfo.objects.filter(emp_id=v).values_list("e_name", flat=True).first() or v) if v.isdigit() else v


def _line_names(row):
    """POST-CHANGE (GROUP_GROUP_ID / ITEM_ITEM_ID): GROUP_NAME, ITEM_NAME from the spare parts lists."""
    if row.group_group_id is None and row.item_item_id is not None:
        g = FM.StGroupItem.objects.filter(st_group_item_id=row.item_item_id).values_list("group_group_id", flat=True).first()
        row.group_group_id = g
    if row.group_group_id is not None:
        row.group_name = _name(FM.StGroup, "st_group_id", row.group_group_id, "group_name") or row.group_name
    if row.item_item_id is not None:
        row.item_name = _name(FM.StGroupItem, "st_group_item_id", row.item_item_id, "item_name") or row.item_name
    return row.item_name


def _cotton_names(row):
    """booking / L/C lines: raw cotton items (RC_ITEM_INFO) and their cotton group."""
    if row.item_item_id is not None:
        it = FM.RcItemInfo.objects.filter(item_id=row.item_item_id).first()
        if it:
            row.item_name = it.name or row.item_name
            if row.group_group_id is None and it.cotton_gp is not None:
                row.group_group_id = int(it.cotton_gp)
    if row.group_group_id is not None:
        row.group_name = _name(FM.RcCottonGp, "cotton_mst_id", row.group_group_id, "cotton_group") or row.group_name
    return row.item_name


def _unit(row):
    """the unit name of the chosen unit (ST_UNIT_CONVERT)."""
    if row.unit_id is not None:
        row.unit = _name(FM.StUnitConvert, "st_unit_convert_id", row.unit_id, "unit_name") or row.unit
    return row.unit


def _total(row):
    """KEY-NEXT-ITEM (UNIT_PRICE): TOTAL := PUR_QNTY * UNIT_PRICE."""
    if row.pur_qnty is not None and row.unit_price is not None:
        row.total = dec(row.pur_qnty) * dec(row.unit_price)
    return row.total


def _mst_id(o):
    return next_number(P.PrRepMst, "reg_mst_id")             # PRE-INSERT: NVL(MAX(REG_MST_ID),0)+1


HDR_LABELS = {
    "reg_no": "Requisition No", "reg_date": "Requisition Date", "reg_dept": "Department", "req_person": "Requisition By",
    "req_type": "Requisition Type", "remarks": "Remarks", "store_mgr": "Store Manager", "store_mgr_comm": "Store Manager Comment",
    "ed_ev": "Executive Director", "ed_ev_comm": "ED Comment", "md_ev": "Managing Director", "md_ev_comm": "MD Comment",
    "sypplyer_code": "Supplier", "sypplyer_name": "Supplier Name", "attention": "Attention", "pur_date": "Purchase Date",
    "ord_no": "Work Order No", "work_or_date": "Work Order Date", "ed_date": "Delivery Date", "subject": "Subject",
    "discount": "Discount %", "total_disct": "Total Discount", "grand_total": "Grand Total",
    "lc_send": "L/C Send Date", "pi_number": "PI / Sales Contract No", "pi_date": "PI Date", "nego_status": "Negotiation Status",
    "lc_number": "L/C Number", "lc_date": "L/C Opening Date", "bank_code": "Bank", "bank_name": "Bank Name",
    "shipment_date": "Shipment Date", "shipped_on": "Shipped On", "lc_value": "L/C Value", "arrive_date": "Arrival Date",
    "file_no": "File No", "eta_ship_date": "ETA Shipment", "eta_lc_date": "ETA L/C", "comments": "Comments",
    "pay_date": "Payment Date", "sen_peding": "Sent / Pending", "claim_status": "Claim Status",
}
HDR_LOV = {"reg_dept": "fac_dept", "req_person": "fac_emp", "sypplyer_code": "st_supplier", "bank_code": "pr_bank"}
LINE_LABELS = {
    "group_group_id": "Group", "item_item_id": "Item", "item_n": "Item", "item_name": "Item Name", "item_dtl": "Specification",
    "unit_id": "Unit", "unit": "Unit", "qnty": "Req Qty", "req_date": "Required By", "sl_no": "Sl No", "pur_qnty": "Purchase Qty",
    "unit_price": "Unit Price", "total": "Total", "status": "Approved", "brand_name": "Brand", "cut_orijin": "Country of Origin",
    "stock": "Stock", "mt_qty": "Qty (MT)", "lbs_qty": "Qty (lbs)", "gr_total": "Gross Total",
}
SP_LINE_LOV = {"group_group_id": "st_group", "item_item_id": "st_item", "unit_id": "st_unit"}


def _hdr_names(o):
    if o.sypplyer_code is not None:
        o.sypplyer_name = _supplier_name(o)
    if o.bank_code:
        o.bank_name = _name(P.Bank, "bank_code", o.bank_code, "bank_name") or o.bank_name
    return o.sypplyer_name


def _list_cols(*extra):
    return [("Req No", "reg_no"), ("Date", "reg_date"), ("Department", _dept_name), ("Requisition By", _person_name)] + list(extra)


# =========================================================================== setup

def _grid(key, title, oracle, model, fields, labels, number=None, lov=None, icon="fas fa-list", note="", order=None):
    return Screen(key=key, title=title, oracle=oracle, model=model, mode="grid", fields=fields, labels=labels,
                  lov=lov or {}, required=fields[:1] if not number else [fields[0]],
                  numbers={number: (lambda o, m=model, n=number: next_number(m, n))} if number else {},
                  grid_readonly=[("Code", (lambda o, n=number: getattr(o, n)))] if number else [],
                  grid_extra=5, grid_filters=[("q", "Search", [f"{fields[0]}__icontains"], "search")],
                  order=order or [fields[0]], icon=icon, group=GROUP, note=note)


register(
    _grid("pr_supp_cat", "Supplier Category", "SUPPLIER_CATA.fmx", P.SuppCatagory, ["catagory_name"],
          {"catagory_name": "Category Name"}, number="catagory_code", icon="fas fa-tags"),
    _grid("pr_condition", "Condition Entry", "CONDITION.fmx", P.CondEntry, ["cond_name"],
          {"cond_name": "Condition"}, number="cond_code", icon="fas fa-file-contract",
          note="the work order conditions to choose from"),
)

# the bank list (Bank_info.fmx) is the single Bank form of Master Data (BANK, masterdata/screen_defs.py)

# Buyer_info.fmx (Supplier List): ST_SUPPLIER_ID := MAX+1, name required, category from the list
register(Screen(
    key="pr_supplier", title="Supplier Information", oracle="Buyer_info.fmx / supplier_info.fmx / supplier.fmx",
    model=FM.StSupplier,
    fields=["catagory_code", "supp_name", "supp_address", "supp_phone", "fax", "supp_email", "supp_web", "country",
            "scope", "com_md", "md_desi", "md_mob", "key_person", "key_desi", "key_per_mob", "cat_price", "cat_qual",
            "cat_del"],
    labels={"catagory_code": "Category", "supp_name": "Supplier Name", "supp_address": "Address", "supp_phone": "Phone",
            "fax": "Fax", "supp_email": "E-mail", "supp_web": "Web", "country": "Country", "scope": "Scope of Supply",
            "com_md": "Managing Director", "md_desi": "MD Designation", "md_mob": "MD Mobile", "key_person": "Key Person",
            "key_desi": "Key Person Designation", "key_per_mob": "Key Person Mobile", "cat_price": "Price Rating",
            "cat_qual": "Quality Rating", "cat_del": "Delivery Rating"},
    lov={"catagory_code": "pr_supp_cat"}, required=["supp_name"], key_field="st_supplier_id", key_label="Supplier ID",
    list_columns=[("ID", "st_supplier_id"), ("Supplier", "supp_name"),
                  ("Category", lambda o: _name(P.SuppCatagory, "catagory_code", o.catagory_code, "catagory_name")),
                  ("Phone", "supp_phone"), ("Country", "country")],
    search=["supp_name__icontains", "supp_phone__icontains", "key_person__icontains"], order=["supp_name"],
    icon="fas fa-truck", group=GROUP, delete_children=True,
))


# =========================================================================== requisition (RG)

def _req_no(o):
    """PRE-INSERT: REG_NO := NVL(MAX(TO_NUMBER(REG_NO)),0)+1 WHERE TRAN_TYPE='RG'."""
    return text_no(P.PrRepMst, "reg_no", tran_type="RG")


def _unit_required(form, sets, obj):
    """PRE-INSERT (PR_REG_DTL): 'Please press F9 and select unit'."""
    return ["Please select the unit on every line."] if any(not cd.get("unit_id") for cd in _rows(sets["lines"])) else []


register(Screen(
    key="pr_requisition", title="Requisition (PI)", oracle="Req_sp_item.fmx", model=P.PrRepMst,
    base_filter={"tran_type": "RG"},
    fields=["reg_no", "reg_date", "reg_dept", "req_person", "req_type", "remarks"],
    labels=HDR_LABELS, lov=HDR_LOV, required=["reg_date", "reg_dept", "req_person"],
    display=["reg_no"], key_field="reg_mst_id", key_label="ID", new_key=_mst_id,
    numbers={"reg_no": _req_no}, badge="reg_no", badge_label="Requisition No",
    children=[Child(P.PrRegDtl, "lines", "Items", parent_key="reg_mst_id", link="reg_dtl_id",
                    fields=["group_group_id", "item_item_id", "item_dtl", "unit_id", "qnty", "req_date", "sl_no"],
                    labels=LINE_LABELS, lov=SP_LINE_LOV, totals=["qnty"], required=["item_item_id", "qnty"],
                    store={"item_name": _line_names, "unit": _unit,
                           "item_n": lambda r: r.item_name}, note="pick the group, then its item and the unit")],
    clean=_both(_unit_required, _no_negative(["qnty"])),
    list_columns=_list_cols(("Store Mgr", "store_mgr"), ("ED", "ed_ev"), ("MD", "md_ev")),
    search=["reg_no", "remarks__icontains"], order=["-reg_mst_id"], icon="fas fa-clipboard-list", group=GROUP,
    delete_children=True,
))


# =========================================================================== approvals (same RG records)

def _approval(key, title, oracle, flag, comment, q, extra_display=(), lines=None):
    shown = ["reg_no", "reg_date", "reg_dept", "req_person", "remarks"] + list(extra_display)
    return Screen(
        key=key, title=title, oracle=oracle, model=P.PrRepMst, base_filter={"tran_type": "RG"}, list_q=q,
        fields=shown + [flag, comment], labels=HDR_LABELS, lov=HDR_LOV, choices={flag: YES_NO} if flag else {},
        display=shown, required=[flag] if flag else [], key_field="reg_mst_id", key_label="ID",
        badge="reg_no", badge_label="Requisition No", menu_new=False,
        children=[lines or Child(P.PrRegDtl, "lines", "Items", parent_key="reg_mst_id", link="reg_dtl_id",
                                 fields=["group_name", "item_name", "item_dtl", "unit", "qnty", "req_date"],
                                 labels=LINE_LABELS, totals=["qnty"], readonly=True)],
        list_columns=_list_cols(), search=["reg_no", "remarks__icontains"], order=["-reg_mst_id"],
        icon="fas fa-user-check", group=GROUP,
        note="only requisitions waiting for this approval are listed")


def _pending_lines():
    return Exists(P.PrRegDtl.objects.filter(reg_dtl_id=OuterRef("reg_mst_id")).filter(Q(status="") | Q(status__isnull=True)))


register(
    # Req_mg_fr: WHERE STORE_MGR IS NULL
    _approval("pr_appr_store", "Approval Manager (Store)", "Req_mg_fr.fmx", "store_mgr", "store_mgr_comm",
              Q(store_mgr="") | Q(store_mgr__isnull=True)),
    # Re_ed_fr: WHERE STORE_MGR='Y' AND ED_EV IS NULL
    _approval("pr_appr_ed", "Approval Executive Director", "Re_ed_fr.fmx", "ed_ev", "ed_ev_comm",
              Q(store_mgr="Y") & (Q(ed_ev="") | Q(ed_ev__isnull=True)), extra_display=["store_mgr", "store_mgr_comm"]),
    # Re_md_fr: WHERE STORE_MGR='Y' AND ED_EV='Y' AND MD_EV IS NULL
    _approval("pr_appr_md", "Approval Managing Director", "Re_md_fr.fmx", "md_ev", "md_ev_comm",
              Q(store_mgr="Y") & Q(ed_ev="Y") & (Q(md_ev="") | Q(md_ev__isnull=True)),
              extra_display=["store_mgr", "store_mgr_comm", "ed_ev", "ed_ev_comm"]),
)
# Req_final (All Approval): approved by Store Manager and ED, lines not decided yet: approve each line with the
# purchase quantity and price (STATUS 'Y'; TOTAL := PUR_QNTY * UNIT_PRICE)
_final = _approval(
    "pr_appr_final", "All Approval", "Req_final.fmx", None, None,
    lambda: Q(store_mgr="Y") & Q(ed_ev="Y") & Q(_pending_lines()),
    extra_display=["store_mgr", "store_mgr_comm", "ed_ev", "ed_ev_comm", "md_ev", "md_ev_comm"],
    lines=Child(P.PrRegDtl, "lines", "Items", parent_key="reg_mst_id", link="reg_dtl_id",
                fields=["group_name", "item_name", "unit", "qnty", "status", "pur_qnty", "unit_price"],
                labels=LINE_LABELS, display=["group_name", "item_name", "unit", "qnty"],
                choices={"status": YES_NO}, calc={"amount": ("Total", "v('pur_qnty')*v('unit_price')")},
                totals=["qnty", "pur_qnty", "amount"], extra=0, store={"total": _total}))
_final.fields = [f for f in _final.fields if f]
_final.display = [f for f in _final.display if f]
_final.required = []
_final.clean = _no_negative(["pur_qnty", "unit_price"])
register(_final)


# =========================================================================== purchase / work order (PUR)

def _work_order_no(o):
    """KEY-NEXT-ITEM (SEARCH.REG_SL): ORD_NO := 'ASML/SPR-'||LPAD(REG_NO,5,0)||'/'||RR||'/WO-'||(MAX(SUBSTR(ORD_NO,22))+1)."""
    best = 0
    for v in P.PrRepMst.objects.filter(tran_type="PUR").values_list("ord_no", flat=True):
        tail = (v or "")[21:].strip()
        if tail.isdigit():
            best = max(best, int(tail))
    reg = str(getattr(o, "reg_no", "") or "").strip() if o is not None else ""
    return f"ASML/SPR-{reg.zfill(5)}/{date.today():%y}/WO-{best + 1}"


def _from_requisition(obj):
    """a new purchase takes the requisition's department / person / date and its approved lines
    (the Oracle forms listed them in the item LOV: requisition qty, purchased qty, balance)."""
    req = P.PrRepMst.objects.filter(tran_type="RG", reg_no=obj.reg_no).first()
    if not req:
        return
    changed = False
    for f in ("reg_date", "reg_dept", "req_person", "req_type", "remarks"):
        if getattr(obj, f) in (None, "") and getattr(req, f) not in (None, ""):
            setattr(obj, f, getattr(req, f)); changed = True
    if changed:
        obj.save()
    if P.PrRegDtl.objects.filter(reg_dtl_id=obj.reg_mst_id).exists():
        return
    bought = {}
    for r in P.PrRegDtl.objects.filter(reg_dtl_id__in=P.PrRepMst.objects.filter(tran_type="PUR", reg_no=obj.reg_no)
                                       .exclude(pk=obj.pk).values("reg_mst_id")):
        bought[r.item_item_id] = bought.get(r.item_item_id, Decimal(0)) + dec(r.pur_qnty)
    for r in P.PrRegDtl.objects.filter(reg_dtl_id=req.reg_mst_id).order_by("pk"):
        if r.status not in ("Y", "", None):
            continue
        approved = dec(r.pur_qnty) if r.pur_qnty is not None else dec(r.qnty)
        bal = approved - bought.get(r.item_item_id, Decimal(0))
        if bal <= 0:
            continue
        P.PrRegDtl.objects.create(reg_dtl_id=obj.reg_mst_id, group_group_id=r.group_group_id, group_name=r.group_name,
                                  item_item_id=r.item_item_id, item_name=r.item_name, item_dtl=r.item_dtl, unit=r.unit,
                                  unit_id=r.unit_id, qnty=r.qnty, pur_qnty=bal, unit_price=r.unit_price,
                                  total=(bal * dec(r.unit_price)) if r.unit_price is not None else None)


def _pur_check(form, sets, obj):
    """KEY-NEXT-ITEM (PUR_QNTY): 'Purchase Quantity grater then Require Quantity'."""
    return [f"{cd.get('item_name') or 'Item'}: purchase quantity is greater than the required quantity."
            for cd in _rows(sets["lines"]) if cd.get("qnty") is not None and dec(cd.get("pur_qnty")) > dec(cd.get("qnty"))]


def _discount(o):
    """KEY-NEXT-ITEM (DISCOUNT): TOTAL_DISCT := SUB_TOTAL*DISCOUNT/100; GRAND_TOTAL := SUB_TOTAL - TOTAL_DISCT."""
    sub = P.PrRegDtl.objects.filter(reg_dtl_id=o.reg_mst_id).aggregate(s=Sum("total"))["s"] or Decimal(0) \
        if o.reg_mst_id is not None else Decimal(0)
    if o.discount is not None:
        o.total_disct = sub * dec(o.discount) / 100
    o.grand_total = sub - dec(o.total_disct)
    return o.total_disct


def _after_purchase(obj, *a, **k):
    _from_requisition(obj)
    _discount(obj)
    obj.save()


PUR_LINES = ["group_group_id", "item_item_id", "item_dtl", "unit", "qnty", "brand_name", "cut_orijin", "pur_qnty",
             "unit_price", "stock", "status"]


def _purchase(key, title, oracle, fields, line_fields, children_extra=(), icon="fas fa-shopping-cart", note=""):
    return Screen(
        key=key, title=title, oracle=oracle, model=P.PrRepMst, base_filter={"tran_type": "PUR"},
        fields=fields, labels=HDR_LABELS, lov={**HDR_LOV, "reg_no": "pr_requisition"},
        choices={}, required=["reg_no", "sypplyer_code"], key_field="reg_mst_id", key_label="ID", new_key=_mst_id,
        numbers={"ord_no": _work_order_no} if "ord_no" in fields else {},
        display=[f for f in ("ord_no", "total_disct", "grand_total") if f in fields],
        badge="ord_no" if "ord_no" in fields else "reg_no", badge_label="Work Order No" if "ord_no" in fields else "Requisition No",
        store={"sypplyer_name": _hdr_names},
        children=[Child(P.PrRegDtl, "lines", "Items", parent_key="reg_mst_id", link="reg_dtl_id", fields=line_fields,
                        labels=LINE_LABELS, lov=SP_LINE_LOV, choices={"status": YES_NO},
                        calc={"amount": ("Total", "v('pur_qnty')*v('unit_price')")},
                        totals=["qnty", "pur_qnty", "amount"], required=["item_item_id"],
                        store={"item_name": _line_names, "total": _total,
                               "stock": lambda r: sp_stock(r.item_item_id) if r.item_item_id is not None else r.stock})]
        + list(children_extra),
        clean=_both(_pur_check, _no_negative(["qnty", "pur_qnty", "unit_price", "discount"])),
        after_save=_after_purchase,
        list_columns=[("Work Order", "ord_no"), ("Req No", "reg_no"), ("Date", "pur_date"), ("Supplier", _supplier_name),
                      ("Grand Total", "grand_total")],
        search=["ord_no__icontains", "reg_no", "sypplyer_name__icontains", "lc_number__icontains"],
        order=["-reg_mst_id"], icon=icon, group=GROUP,
        note=note or "pick the requisition: an empty purchase takes its approved lines (balance still to buy) on save")


register(
    _purchase("pr_normal_purchase", "Normal Purchase", "nor_sp_item.fmx",
              ["reg_no", "sypplyer_code", "pur_date", "ord_no", "work_or_date", "ed_date", "subject", "discount",
               "total_disct", "grand_total"], PUR_LINES),
    _purchase("pr_work_order", "Work Order Entry", "pur_sp_item.fmx",
              ["reg_no", "sypplyer_code", "attention", "pur_date", "ord_no", "work_or_date", "ed_date", "subject",
               "discount", "total_disct", "grand_total"],
              ["group_group_id", "item_item_id", "item_dtl", "unit", "qnty", "pur_qnty", "unit_price", "status"],
              children_extra=[Child(P.WorkOrederCond, "conds", "Conditions", parent_key="reg_mst_id", link="reg_dtl_id",
                                    fields=["sl_no", "conditoin", "cond_state"],
                                    labels={"sl_no": "Sl", "conditoin": "Condition", "cond_state": "Apply"},
                                    choices={"cond_state": [("Y", "Yes"), ("N", "No")]}, required=["conditoin"])],
              icon="fas fa-file-signature"),
    _purchase("pr_export_purchase", "Export Purchase", "ex_pur_sp_item.fmx",
              ["reg_no", "sypplyer_code", "work_or_date", "ed_date", "pi_number", "pi_date", "nego_status", "lc_number",
               "lc_date", "bank_code", "shipment_date", "shipped_on", "arrive_date", "file_no", "lc_value", "comments"],
              ["group_group_id", "item_item_id", "unit", "qnty", "pur_qnty", "unit_price", "status"],
              icon="fas fa-ship"),
)


# =========================================================================== raw cotton booking (BOK) and L/C

COTTON_LINES = ["group_group_id", "item_item_id", "item_dtl", "mt_qty", "qnty", "lbs_qty", "unit", "unit_price",
                "status"]


def _cotton_total(row):
    """value of the line: LBS_QTY * UNIT_PRICE (cotton is priced per lb)."""
    if row.lbs_qty is not None and row.unit_price is not None:
        row.total = dec(row.lbs_qty) * dec(row.unit_price)
    return row.total


def _cotton_qty(row):
    """KEY-NEXT-ITEM (MT_QTY): QNTY := MT_QTY*1000 ; (QNTY): LBS_QTY := QNTY*2.2046."""
    if row.qnty in (None, 0) and row.mt_qty:
        row.qnty = dec(row.mt_qty) * 1000
    if row.lbs_qty in (None, 0) and row.qnty:
        row.lbs_qty = dec(row.qnty) * Decimal("2.2046")
    return row.qnty


def _cotton_child(display=()):
    return Child(P.PrRegDtl, "lines", "Cotton", parent_key="reg_mst_id", link="reg_dtl_id", fields=COTTON_LINES,
                 labels={**LINE_LABELS, "group_group_id": "Cotton Group", "item_item_id": "Cotton", "qnty": "Qty (kg)"},
                 lov={"group_group_id": "rc_cotton_gp", "item_item_id": "rc_item"}, choices={"status": YES_NO},
                 calc={"amount": ("Value", "v('lbs_qty')*v('unit_price')")},
                 convert=[("mt_qty", "qnty", "*", 1000, 3), ("qnty", "lbs_qty", "*", 2.2046, 3)],
                 totals=["mt_qty", "qnty", "lbs_qty", "amount"], required=["item_item_id"], display=list(display),
                 store={"item_name": _cotton_names, "qnty": _cotton_qty, "total": _cotton_total},
                 note="type Qty (MT): kg = MT x 1000 and lbs = kg x 2.2046 are filled in")


BOOK_HDR = ["reg_no", "reg_date", "sypplyer_code", "pi_number", "pi_date", "lc_send", "nego_status", "lc_number",
            "lc_date", "bank_code", "shipment_date", "shipped_on", "eta_ship_date", "eta_lc_date", "arrive_date",
            "lc_value", "file_no", "comments"]

register(
    # BOOKIN_SP_ITEM: TRAN_TYPE 'BOK'
    Screen(key="pr_booking", title="Booking Info", oracle="BOOKIN_SP_ITEM.fmx", model=P.PrRepMst,
           base_filter={"tran_type": "BOK"}, fields=BOOK_HDR,
           labels={**HDR_LABELS, "reg_no": "Booking No", "reg_date": "Booking Date"}, lov=HDR_LOV,
           required=["reg_date", "sypplyer_code"], key_field="reg_mst_id", key_label="ID", new_key=_mst_id,
           numbers={"reg_no": lambda o: text_no(P.PrRepMst, "reg_no", tran_type="BOK")}, display=["reg_no"],
           badge="reg_no", badge_label="Booking No", store={"sypplyer_name": _hdr_names},
           children=[_cotton_child()], clean=_no_negative(["mt_qty", "qnty", "lbs_qty", "unit_price", "lc_value"]),
           list_columns=[("Booking", "reg_no"), ("Date", "reg_date"), ("Supplier", _supplier_name), ("PI / S.Cont", "pi_number"),
                         ("L/C", "lc_number"), ("Shipment", "shipment_date")],
           search=["reg_no", "pi_number__icontains", "lc_number__icontains", "sypplyer_name__icontains"],
           order=["-reg_mst_id"], icon="fas fa-calendar-check", group=GROUP),
    # LC_sp_item: the L/C details of a booking (records of TRAN_TYPE 'BOK' / 'LC')
    Screen(key="pr_lc_info", title="L/C Info", oracle="LC_sp_item.fmx", model=P.PrRepMst,
           base_filter={"tran_type__in": ["BOK", "LC"]},
           fields=["reg_no", "reg_date", "sypplyer_code", "pi_number", "pi_date", "lc_send", "nego_status", "lc_number",
                   "lc_date", "bank_code", "shipment_date", "shipped_on", "arrive_date", "pay_date", "sen_peding",
                   "claim_status", "lc_value", "file_no", "comments"],
           labels={**HDR_LABELS, "reg_no": "Booking No", "reg_date": "Booking Date"}, lov=HDR_LOV,
           display=["reg_no", "reg_date"], required=["lc_number"], key_field="reg_mst_id", key_label="ID",
           badge="lc_number", badge_label="L/C", menu_new=False, store={"sypplyer_name": _hdr_names},
           children=[_cotton_child()], clean=_no_negative(["mt_qty", "qnty", "lbs_qty", "unit_price", "lc_value"]),
           list_columns=[("L/C", "lc_number"), ("Booking", "reg_no"), ("Supplier", _supplier_name),
                         ("PI / S.Cont", "pi_number"), ("L/C Date", "lc_date"), ("Arrival", "arrive_date")],
           search=["lc_number__icontains", "pi_number__icontains", "reg_no", "sypplyer_name__icontains"],
           order=["-reg_mst_id"], icon="fas fa-file-invoice", group=GROUP,
           note="open a booking from the list and enter its L/C details"),
)


# =========================================================================== procurement planning (RCP_PLANING)

def _plan_line(row):
    """POST-CHANGE: GROUP_NAME / ITEM_NAME / SUPP_NAME; USES_PER := COLOR_QTY*100/QTY_MT;
    TOT_LBS := QTY_MT*1000*2.2046 ; TOTAL_AMNT := TOT_LBS*PRICE."""
    if row.group_code is not None:
        row.group_name = _name(P.CottonGroup, "cotton_mst_id", row.group_code, "cotton_group") or row.group_name
    if row.item_id is not None:
        row.item_name = _name(FM.RcItemInfo, "item_id", row.item_id, "name") or row.item_name
    if row.supp_id is not None:
        row.supp_name = _name(FM.Supplier, "st_supplier_id", row.supp_id, "supp_name") or row.supp_name
    if row.qty_mt and row.color_qty is not None:
        row.uses_per = dec(row.color_qty) * 100 / dec(row.qty_mt)
    if row.tot_lbs in (None, 0) and row.qty_mt:
        row.tot_lbs = dec(row.qty_mt) * 1000 * Decimal("2.2046")
    if row.tot_lbs is not None and row.price is not None:
        row.total_amnt = dec(row.tot_lbs) * dec(row.price)
    return row.item_name


register(Screen(
    key="pr_planning", title="Procurement Planning", oracle="RCP_PLANING.fmx", model=P.RcpPlaningMst,
    fields=["rcp_id", "tran_date", "from_date", "to_date", "dayin_qty", "wast_qty", "total_qty", "avg_price", "remarks"],
    labels={"rcp_id": "Planning No", "tran_date": "Date", "from_date": "From", "to_date": "To", "dayin_qty": "Daily Consumption",
            "wast_qty": "Waste Qty", "total_qty": "Total Qty", "avg_price": "Average Price", "remarks": "Remarks"},
    required=["tran_date"], key_field="tran_mst_id", key_label="ID",
    numbers={"rcp_id": lambda o: next_number(P.RcpPlaningMst, "rcp_id")}, display=["rcp_id"], badge="rcp_id",
    badge_label="Planning No",
    children=[Child(P.RcpPlaningDtl, "lines", "Cotton Plan", parent_key="tran_mst_id", link="tran_dtl_id",
                    fields=["group_code", "item_id", "lc_number", "supp_id", "qty_mt", "color_qty", "price", "tot_lbs"],
                    labels={"group_code": "Cotton Group", "item_id": "Cotton", "lc_number": "L/C No", "supp_id": "Supplier",
                            "qty_mt": "Qty (MT)", "color_qty": "Colour Qty", "price": "Price", "tot_lbs": "Total lbs"},
                    lov={"group_code": "pr_rc_group", "item_id": "rc_item", "supp_id": "rc_supplier"},
                    calc={"uses": ("Use %", "v('qty_mt') ? v('color_qty')*100/v('qty_mt') : 0"),
                          "amount": ("Amount", "v('tot_lbs')*v('price')")},
                    convert=[("qty_mt", "tot_lbs", "*", 2204.6, 3)],
                    totals=["qty_mt", "color_qty", "tot_lbs", "amount"], required=["item_id"],
                    store={"item_name": _plan_line})],
    clean=_no_negative(["qty_mt", "color_qty", "price", "tot_lbs"]),
    list_columns=[("Planning No", "rcp_id"), ("Date", "tran_date"), ("From", "from_date"), ("To", "to_date"),
                  ("Remarks", "remarks")],
    search=["remarks__icontains"], order=["-tran_mst_id"], icon="fas fa-chart-line", group=GROUP, delete_children=True,
))


# =========================================================================== supplier bills (SUPP_BILL)

register(Screen(
    key="pr_bill", title="Bill Entry", oracle="bill_info.fmx", model=P.SuppBill, mode="grid",
    fields=["tran_date", "bill_id", "supp_id", "sub_date", "bill_amnt"],
    labels={"tran_date": "Date", "bill_id": "Bill No", "supp_id": "Supplier", "sub_date": "Submit Date", "bill_amnt": "Bill Amount"},
    lov={"supp_id": "st_supplier"}, required=["tran_date", "bill_id", "supp_id"],
    store={"supp_name": lambda r: _name(FM.StSupplier, "st_supplier_id", r.supp_id, "supp_name") or r.supp_name},
    grid_extra=5, grid_filters=[("q", "Bill no", ["bill_id__icontains"], "search"),
                                ("sup", "Supplier", "supp_id", "lov:st_supplier")],
    order=["-tran_date"], icon="fas fa-file-invoice-dollar", group=GROUP,
))


# common: every new record opens with today's date and the next numbers (as the factory screens)
for _s in S.REGISTRY.values():
    if _s.group == GROUP:
        _s.lov = {k: v for k, v in _s.lov.items() if k in _s.fields}
        _s.choices = {k: v for k, v in _s.choices.items() if k in _s.fields}
        if _s.mode == "master" and _s.menu_new:
            _s.key_hidden = True
            _numbering(_s)
        elif _s.mode == "master":
            _s.key_hidden = True
