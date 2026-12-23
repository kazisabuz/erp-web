"""
Factory Module input screens (Oracle S_ERP forms: Raw Cotton Store, Waste Cotton, Yarn Store, Production,
Spare Parts), described for the generic screen engine (sales/screens.py).

One Oracle table often serves several forms that differ only by TRAN_TYPE (e.g. RC_TRAN_MST: RC purchase,
R_RC rest purchase, IS issue, SL sales ...). Each form is a Screen with base_filter={"tran_type": ...}: it lists
only its own records and stamps the type on insert, as the PRE-INSERT triggers did.

Not ported: posting to the accounts tables TRAN_MST/TRAN_DTL (the Accounts module is not part of this project).
"""
from decimal import Decimal

from core.models import EmpInfo
from hrm.models import HrmDept
from sales import screens as S
from sales.screens import Child, Screen, dec, next_number, register

from . import models as F
from .stock import rc_stock, sp_stock, wc_stock, ys_stock

LBS_PER_KG = Decimal("2.2046")


# =========================================================================== lists of values

def _lov(qs, value, label):
    out = []
    for o in qs:
        v = getattr(o, value)
        if v is None:
            continue
        txt = (label(o) if callable(label) else getattr(o, label)) or ""
        out.append((str(v), f"{str(txt).strip()} ({v})"))
    return out


S.LOVS.update({
    "rc_item": lambda: _lov(F.RcItemInfo.objects.order_by("name"), "item_id", "name"),
    "rc_cotton_gp": lambda: _lov(F.RcCottonGp.objects.order_by("cotton_group"), "cotton_mst_id", "cotton_group"),
    # supplier / party / buyer / count lists: one shared master list each (masterdata/models.py)
    "rc_supplier": lambda: _lov(F.Supplier.objects.order_by("supp_name"), "st_supplier_id", "supp_name"),
    "rc_party": lambda: _lov(F.Party.objects.order_by("name"), "party_id", "name"),
    "rc_buyer": lambda: _lov(F.Buyer.objects.exclude(buyer_id=None).order_by("buyer_name"), "buyer_id", "buyer_name"),
    "rc_godown": lambda: _lov(F.RcGodownInfo.objects.order_by("godown_name"), "godown_id", "godown_name"),
    "wc_group": lambda: _lov(F.WcGroup.objects.order_by("wc_group_name"), "wc_group_id", "wc_group_name"),
    "wc_item": lambda: _lov(F.WcItem.objects.order_by("wc_item_name"), "wc_item_id", "wc_item_name"),
    "wc_supplier": lambda: _lov(F.Supplier.objects.order_by("supp_name"), "st_supplier_id", "supp_name"),
    "wc_party": lambda: _lov(F.Party.objects.order_by("name"), "party_id", "name"),
    "ys_count": lambda: _lov(F.Count.objects.exclude(prod_count_id=None).order_by("count_name"), "prod_count_id",
                             lambda o: f"{o.count_name}{' - ' + o.prod_type if o.prod_type else ''}"),
    "ys_party": lambda: _lov(F.Party.objects.order_by("name"), "party_id", "name"),
    "st_group": lambda: _lov(F.StGroup.objects.order_by("group_name"), "st_group_id",
                             lambda o: f"{o.group_code + ' - ' if o.group_code else ''}{o.group_name}"),
    "st_item": lambda: _lov(F.StGroupItem.objects.order_by("item_name"), "st_group_item_id",
                            lambda o: f"{o.item_code + ' - ' if o.item_code else ''}{o.item_name}"),
    "st_unit": lambda: _lov(F.StUnitConvert.objects.order_by("unit_name"), "st_unit_convert_id",
                            lambda o: f"{o.unit_name} = {o.convert_qty or ''} {o.convert_unit}"),
    "st_location": lambda: _lov(F.StLocation.objects.order_by("loc_name"), "st_location_id", "loc_name"),
    "st_supplier": lambda: _lov(F.StSupplier.objects.order_by("supp_name"), "st_supplier_id", "supp_name"),
    # department and employee: HRM (Employee Information / HRM > Setup > Department)
    "fac_dept": lambda: _lov(HrmDept.objects.order_by("dname"), "dept_no", "dname"),
    "fac_shift": lambda: _lov(F.FacShift.objects.order_by("shift_name"), "shift_id", "shift_name"),
    "fac_emp": lambda: S._lov_employee(),
})


def _gv(v):
    """group value as the group list shows it (3.000000 -> '3')."""
    if v in (None, ""):
        return ""
    d = Decimal(str(v))
    return str(int(d)) if d == d.to_integral_value() else str(d)


# item lists that follow a group list (first pick the group, then its items)
S.LOV_PARENT.update({
    "rc_item": ("rc_cotton_gp", lambda: {str(i): _gv(g) for i, g in F.RcItemInfo.objects.values_list("item_id", "cotton_gp")}),
    "wc_item": ("wc_group", lambda: {str(i): _gv(g) for i, g in F.WcItem.objects.values_list("wc_item_id", "wc_group_group_id")}),
    "st_item": ("st_group", lambda: {str(i): _gv(g) for i, g in F.StGroupItem.objects.values_list("st_group_item_id", "group_group_id")}),
})


def _group_store(target, item, model, key, field):
    """store hook: an empty group column takes the group of the chosen item."""
    def fn(row):
        cur, it = getattr(row, target), getattr(row, item)
        if cur in (None, "") and it not in (None, ""):
            g = model.objects.filter(**{key: it}).values_list(field, flat=True).first()
            return int(g) if g is not None else None
        return cur
    return {target: fn}


# =========================================================================== helpers

def prefixed_no(model, field, prefix, type_like=None, field_like=None):
    """NVL(MAX(TO_NUMBER(SUBSTR(col,4,9))),0)+1 -> 'RC-000123' (numbering of the PRE-INSERT/date triggers)."""
    qs = model.objects.all()
    if type_like:
        qs = qs.filter(tran_type__startswith=type_like)
    if field_like:
        qs = qs.filter(**{f"{field}__startswith": field_like})
    best = 0
    for v in qs.values_list(field, flat=True):
        tail = (v or "")[3:12].strip()
        if tail.isdigit():
            best = max(best, int(tail))
    return f"{prefix}{best + 1:06d}"


def text_no(model, field, **filters):
    """NVL(MAX(TO_NUMBER(col)),0)+1 for a text column."""
    best = 0
    for v in model.objects.filter(**filters).values_list(field, flat=True):
        v = str(v or "").strip()
        if v.isdigit():
            best = max(best, int(v))
    return str(best + 1)


def _rows(fs):
    """cleaned_data of the detail lines that are kept."""
    for f in fs.forms:
        cd = getattr(f, "cleaned_data", None) or {}
        if cd and not cd.get("DELETE") and S.row_has_data(f):
            yield cd


def _no_negative(fields):
    """KEY-NEXT-ITEM ...QTY: 'Negative Qnty Not Allowed'."""
    def check(form, sets, obj):
        errs = []
        for fs in sets.values():
            for cd in _rows(fs):
                for f in fields:
                    if f in cd and cd[f] is not None and dec(cd[f]) < 0:
                        errs.append(f"Negative quantity not allowed ({f.replace('_', ' ')}).")
        return sorted(set(errs))
    return check


def _both(*checks):
    def run(form, sets, obj):
        out = []
        for c in checks:
            out += c(form, sets, obj) or []
        return out
    return run


def _name(model, key, value, field):
    if value in (None, ""):
        return ""
    return model.objects.filter(**{key: value}).values_list(field, flat=True).first() or ""


RC_GROUP = "Factory · Raw Cotton Store"
WC_GROUP = "Factory · Waste Cotton"
YS_GROUP = "Factory · Yarn Store"
PR_GROUP = "Factory · Production"
SP_GROUP = "Factory · Spare Parts"


def _setup(key, title, oracle, model, fields, labels, number=None, required=None, order=None, icon="fas fa-list",
           group="", search=None, readonly=None):
    """A setup table as an editable grid; the id column is MAX+1 (the Oracle sequences) on insert."""
    return Screen(
        key=key, title=title, oracle=oracle, model=model, mode="grid", fields=fields, labels=labels,
        required=required or fields[:1],
        numbers={number: (lambda o, m=model, n=number: next_number(m, n))} if number else {},
        grid_readonly=([("Code", (lambda o, n=number: getattr(o, n)))] if number else []) + (readonly or []),
        grid_extra=5, grid_filters=[("q", "Search", search or [f"{fields[0]}__icontains"], "search")],
        order=order or [fields[0]], icon=icon, group=group, note="the code is given on save" if number else "")


# =========================================================================== Raw Cotton Store - setup

register(
    _setup("rc_item", "Cotton Name Information", "ITEM_INFO.fmx", F.RcItemInfo, ["name", "unit", "cotton_gp"],
           {"name": "Cotton Name", "unit": "Unit", "cotton_gp": "Cotton Group"}, number="item_id",
           icon="fas fa-seedling", group=RC_GROUP),
    _setup("rc_cotton_gp", "Cotton Group", "", F.RcCottonGp, ["cotton_group"], {"cotton_group": "Cotton Group"},
           number="cotton_mst_id", icon="fas fa-layer-group", group=RC_GROUP),
    _setup("rc_godown", "Godown Information", "", F.RcGodownInfo, ["godown_name"], {"godown_name": "Godown Name"},
           number="godown_id", icon="fas fa-warehouse", group=RC_GROUP),
)
# the cotton group of an item is picked from its list
S.get("rc_item").lov = {"cotton_gp": "rc_cotton_gp"}


# =========================================================================== Raw Cotton Store - transactions
# Ported from the triggers of rcv_info, REST_RAW_COTTON_PURCHASE, sales_info_store, issu, invisable_loss,
# weight_gain, raw_cotton_do, sales_info and landed_info (S_ERP raw_cotton\FORMS).

RC_MST_LABELS = {
    "tran_date": "Date", "rcv_type": "Receive Type", "supp_id_id": "Supplier", "party_id_id": "Party",
    "ph_no": "Purchase Serial No", "d_o_no": "D.O. No", "emp_id": "Employee", "dept_id": "Department",
    "memo_no": "Memo No", "rt_no": "Return No", "ph_rt": "Purchase Return", "del_emp_id": "Delivered By",
    "get_pass_no": "Gate Pass No", "challan_no": "Challan No", "lc_no": "L/C No", "godown_id": "Godown",
    "rpk": "RPK", "buyer_id": "Buyer", "issue_unit": "Issue Unit", "sr_no": "Sr No",
}
RC_MST_LOV = {"supp_id_id": "rc_supplier", "party_id_id": "rc_party", "emp_id": "fac_emp", "del_emp_id": "fac_emp",
              "dept_id": "fac_dept", "godown_id": "rc_godown", "buyer_id": "rc_buyer"}
RC_DTL_LABELS = {
    "item_id_id": "Cotton Name", "cotton_gp_id": "Cotton Group", "lot_no": "Lot No", "staple_length": "Staple Length",
    "lc_no_no": "L/C No", "ph_sr_no": "Purchase Serial", "ph_bales": "Purchase Bales", "ph_lbs": "Purchase Lbs",
    "bales": "Bales", "lvs": "Lbs", "short": "Short", "tr": "TR", "exss_decs": "Excess",
    "unit_price": "Unit Price", "q_a_comment": "Q.A. Comment", "remarks": "Remarks", "issue_unit_dtl": "Issue Unit",
    "avg_weight": "Avg Weight", "grade_no": "Grade No",
}


def _rc_ph_lov():
    """LOV of PH_SR_NO: the purchase serials (RC_TRAN_MST.PH_NO of TRAN_TYPE 'RC') with their L/C."""
    rows = F.RcTranMst.objects.filter(tran_type="RC").exclude(ph_no="").order_by("-tran_date", "-ph_no")
    return [(r.ph_no, f"{r.ph_no}{'  L/C ' + r.lc_no if r.lc_no else ''}") for r in rows]


S.LOVS["rc_ph"] = _rc_ph_lov
RC_DTL_LOV = {"item_id_id": "rc_item", "cotton_gp_id": "rc_cotton_gp", "ph_sr_no": "rc_ph"}


def _purchase(ph):
    return F.RcTranMst.objects.filter(tran_type="RC", ph_no=ph).first() if ph else None


def _avg_per_bale(ph):
    """KEY-NEXT-ITEM (BALES): v1/v = purchase lbs / purchase bales of the serial (RC + R_RC of L/C receipts)."""
    rc = F.RcTranDtl.objects.filter(tran_mst_id_id__in=F.RcTranMst.objects.filter(tran_type="RC", ph_no=ph)
                                    .values("tran_mst_id"))
    rr = F.RcTranDtl.objects.filter(ph_sr_no=ph, tran_mst_id_id__in=F.RcTranMst.objects.filter(
        tran_type="R_RC", rcv_type="LC").values("tran_mst_id"))
    from django.db.models import Sum
    bales = dec(rc.aggregate(s=Sum("ph_bales"))["s"]) + dec(rr.aggregate(s=Sum("bales"))["s"])
    lbs = dec(rc.aggregate(s=Sum("ph_lbs"))["s"]) + dec(rr.aggregate(s=Sum("lvs"))["s"])
    return (lbs / bales) if bales else None


def _initcap(v):
    return " ".join(w[:1].upper() + w[1:].lower() for w in (v or "").split(" "))


def _rc_line_store(kind):
    """What the Oracle detail triggers fill in on a line (run on save, in this order)."""
    def lc(row):              # SELECT LC_NO INTO :LC_NO_NO FROM RC_TRAN_MST WHERE PH_NO = :PH_SR_NO AND TRAN_TYPE='RC'
        p = _purchase(row.ph_sr_no)
        return p.lc_no if (p and p.lc_no) else row.lc_no_no

    def lvs(row):             # :LVS := ROUND(:BALES * (v1/v)) when not typed
        if row.lvs in (None, 0) and row.bales and row.ph_sr_no and kind in ("IS", "SL", "LS"):
            avg = _avg_per_bale(row.ph_sr_no)
            if avg:
                q = dec(row.bales) * (avg.quantize(Decimal("0.01")) if kind != "IS" else avg)
                row.lvs = q.quantize(Decimal("1") if kind == "IS" else Decimal("0.01"))
        return row.lvs

    def price(row):           # :UNIT_PRICE := (v1/v)
        if row.unit_price in (None, 0) and row.ph_sr_no and kind in ("IS", "SL", "LS", "WG"):
            avg = _avg_per_bale(row.ph_sr_no)
            if avg:
                row.unit_price = avg if kind == "IS" else avg.quantize(Decimal("0.01"))
        return row.unit_price

    def excess(row):          # KEY-NEXT-ITEM (TR): A := NET_WGT - LVS; A>0 -> EXSS_DECS else SHORT := -A
        net = dec(row.ph_lbs) - dec(row.tr)
        a = net - dec(row.lvs)
        row.exss_decs, row.short = (a, None) if a > 0 else (None, -a)
        return row.exss_decs

    st = {}
    if kind not in ("RC", "FL"):
        st["lc_no_no"] = lc
    st["lvs"] = lvs
    st["unit_price"] = price
    if kind == "RC":
        st["exss_decs"] = excess
        st["q_a_comment"] = lambda r: _initcap(r.q_a_comment)          # WHEN-VALIDATE-ITEM: INITCAP
        st["remarks"] = lambda r: _initcap(r.remarks)
    return st


def _rc_child(fields, kind, model=F.RcTranDtl, required=()):
    fields = ["cotton_gp_id"] + [f for f in fields if f != "cotton_gp_id"]      # group first, then its cotton
    calc = {}
    if kind == "RC":                                   # formula items NET_WGT / TOTAL_PRICE
        calc["net_wgt"] = ("Net Wgt", "v('ph_lbs')-v('tr')")
    elif "tr" in fields:
        calc["net_wgt"] = ("Net Wgt", "v('lvs')-v('tr')")
    if "unit_price" in fields:
        calc["amount"] = ("Total", "v('lvs')*v('unit_price')")
    store = {**_group_store("cotton_gp_id", "item_id_id", F.RcItemInfo, "item_id", "cotton_gp"), **_rc_line_store(kind)}
    note = {"IS": "pick the Purchase Serial: L/C, Lbs and Unit Price come from that purchase when left blank",
            "SL": "pick the Purchase Serial: L/C, Lbs and Unit Price come from that purchase when left blank",
            "LS": "pick the Purchase Serial: L/C, Lbs and Unit Price come from that purchase when left blank",
            "RC": "Net Wgt = Purchase Lbs - TR; Excess / Short = Net Wgt - Lbs (worked out on save)"}.get(kind, "")
    return Child(model, "lines", "Cotton Details", parent_key="tran_mst_id", link="tran_mst_id_id", fields=fields,
                 labels=RC_DTL_LABELS, lov={k: v for k, v in RC_DTL_LOV.items() if k in fields}, calc=calc,
                 totals=[f for f in ("ph_bales", "ph_lbs", "bales", "lvs") if f in fields] + (["amount"] if "amount" in calc else []),
                 required=["item_id_id"] + list(required), store=store, note=note)


def _rc_stock_check(label):
    """POST-TEXT-ITEM (BALES / LVS): 'Your Issue Raw Cotton Bales / Quantity Is Greater Then Stock Quantity'."""
    def check(form, sets, obj):
        want = {}
        for cd in _rows(sets["lines"]):
            k = (cd.get("item_id_id"), (cd.get("lot_no") or "").strip())
            lbs = dec(cd.get("lvs"))
            if not lbs and cd.get("ph_sr_no") and cd.get("bales"):
                lbs = dec(cd.get("bales")) * (_avg_per_bale(cd["ph_sr_no"]) or 0)
            b, q = want.get(k, (Decimal(0), Decimal(0)))
            want[k] = (b + dec(cd.get("bales")), q + lbs)
        godown = form.cleaned_data.get("godown_id")
        errs = []
        for (item, lot), (b, q) in want.items():
            if not item:
                continue
            sb, sq = rc_stock(item, lot, godown, exclude_mst=getattr(obj, "tran_mst_id", None))
            name = _name(F.RcItemInfo, "item_id", item, "name") or item
            if b > sb:
                errs.append(f"{name} lot {lot or '-'}: your {label} raw cotton bales ({b:g}) is greater than stock ({sb:g}).")
            if q > sq:
                errs.append(f"{name} lot {lot or '-'}: your {label} raw cotton quantity ({q:,.2f} lbs) is greater than "
                            f"stock ({sq:,.2f} lbs).")
        return errs
    return check


def _rc_ph_valid(check_lc=False):
    """WHEN-VALIDATE-ITEM (PH_SR_NO): must be a purchase serial (TRAN_TYPE 'RC') of the same cotton;
    REST_RAW_COTTON_PURCHASE also: the purchase's L/C must be the L/C of this entry."""
    def check(form, sets, obj):
        errs = []
        for cd in _rows(sets["lines"]):
            ph, item = cd.get("ph_sr_no"), cd.get("item_id_id")
            if not ph:
                continue
            ok = F.RcTranDtl.objects.filter(item_id_id=item, tran_mst_id_id__in=F.RcTranMst.objects.filter(
                tran_type="RC", ph_no=ph).values("tran_mst_id")).exists()
            if not ok:
                errs.append(f"Purchase serial {ph} is not valid for {_name(F.RcItemInfo, 'item_id', item, 'name') or item}: "
                            "pick a valid purchase serial from the list.")
            elif check_lc:
                p = _purchase(ph)
                if p and (p.lc_no or "") != (form.cleaned_data.get("lc_no") or ""):
                    errs.append(f"Purchase serial {ph} doesn't match the L/C No (its L/C is {p.lc_no}). "
                                "Please select the correct L/C No.")
        return errs
    return check


def _rc_do_dup(form, sets, obj):
    """KEY-NEXT-ITEM (D_O_NO) of raw_cotton_do: 'DO no already exist'."""
    do = (form.cleaned_data.get("d_o_no") or "").strip()
    qs = F.RcTranMst.objects.filter(d_o_no=do)
    if obj is not None:
        qs = qs.exclude(pk=obj.pk)
    return ["D.O. No already exists."] if do and qs.exists() else []


def _rc_screen(key, title, oracle, ttype, mst_fields, dtl_fields, numbers=None, required=None, clean=None,
               note="", icon="fas fa-boxes", model=F.RcTranMst, dtl_model=F.RcTranDtl, line_required=(),
               rcv_type=None, badge=""):
    return Screen(
        key=key, title=title, oracle=oracle, model=model, base_filter={"tran_type": ttype},
        fields=mst_fields, labels=dict(RC_MST_LABELS), lov=RC_MST_LOV,
        required=["tran_date"] + (required or []),
        key_field="tran_mst_id", key_label="Tran ID", numbers=numbers or {}, badge=badge,
        badge_label=RC_MST_LABELS.get(badge, ""),
        # PRE-INSERT: :RCV_TYPE := 'LC' (purchase) / 'UP' (landed weight)
        store={"rcv_type": (lambda o, v=rcv_type: o.rcv_type or v)} if rcv_type else {},
        children=[_rc_child(dtl_fields, ttype, dtl_model, line_required)],
        clean=_both(_no_negative(["bales", "lvs", "ph_bales", "ph_lbs"]), *(clean or [])),
        list_columns=[(RC_MST_LABELS[f], f) for f in ("ph_no", "d_o_no", "memo_no", "challan_no") if f in mst_fields]
        + [("Date", "tran_date")]
        + ([("L/C No", "lc_no")] if "lc_no" in mst_fields else [])
        + ([("Supplier", lambda o: _name(F.Supplier, "st_supplier_id", o.supp_id_id, "supp_name"))] if "supp_id_id" in mst_fields else [])
        + ([("Buyer", lambda o: _name(F.Buyer, "buyer_id", o.buyer_id, "buyer_name"))] if "buyer_id" in mst_fields else [])
        + ([("Party", lambda o: _name(F.Party, "party_id", o.party_id_id, "name"))] if "party_id_id" in mst_fields else [])
        + ([("Godown", lambda o: _name(F.RcGodownInfo, "godown_id", o.godown_id, "godown_name"))] if "godown_id" in mst_fields else []),
        search=[f"{f}__icontains" for f in ("ph_no", "d_o_no", "memo_no", "challan_no", "lc_no") if f in mst_fields],
        order=["-tran_date", "-tran_mst_id"], icon=icon, group=RC_GROUP, note=note)


register(
    # rcv_info: PH_NO 'RC-' + LPAD(MAX+1,6,0) (shown when the form opens), duplicate check, buyer + godown required,
    # lot required, RCV_TYPE 'LC', NET_WGT / excess / short, INITCAP comments
    _rc_screen("rc_receive", "Raw Cotton Purchase / Opening", "rcv_info.fmx", "RC",
               ["tran_date", "ph_no", "supp_id_id", "buyer_id", "lc_no", "godown_id", "party_id_id",
                "challan_no", "memo_no", "emp_id", "dept_id"],
               ["item_id_id", "lot_no", "staple_length", "lc_no_no", "ph_bales", "ph_lbs", "bales",
                "lvs", "tr", "exss_decs", "short", "unit_price", "q_a_comment", "remarks"],
               numbers={"ph_no": lambda o: prefixed_no(F.RcTranMst, "ph_no", "RC-", "RC")},
               required=["ph_no", "buyer_id", "godown_id"], line_required=["lot_no"], rcv_type="LC",
               badge="ph_no", icon="fas fa-truck-loading"),
    # REST_RAW_COTTON_PURCHASE: PH_NO 'RR-', dept/buyer/godown required, purchase serial valid + same L/C,
    # bales and lbs required, quantity within the purchase's stock
    _rc_screen("rc_rest_purchase", "Rest of Raw Cotton Purchase", "REST_RAW_COTTON_PURCHASE.fmx", "R_RC",
               ["tran_date", "ph_no", "lc_no", "buyer_id", "godown_id", "dept_id", "supp_id_id", "party_id_id",
                "d_o_no", "emp_id"],
               ["item_id_id", "ph_sr_no", "lot_no", "staple_length", "lc_no_no", "bales", "lvs", "tr", "unit_price",
                "q_a_comment", "remarks"],
               numbers={"ph_no": lambda o: prefixed_no(F.RcTranMst, "ph_no", "RR-", "R_RC")},
               required=["ph_no", "dept_id", "buyer_id", "godown_id"], line_required=["ph_sr_no", "bales", "lvs"],
               clean=[_rc_ph_valid(check_lc=True)], rcv_type="LC", badge="ph_no", icon="fas fa-dolly"),
    # sales_info_store: TRAN_TYPE 'SL', godown required, purchase serial valid, stock check, LVS/UNIT_PRICE from purchase
    _rc_screen("rc_sales_store", "Raw Cotton Sales", "sales_info_store.fmx", "SL",
               ["tran_date", "d_o_no", "party_id_id", "lc_no", "godown_id", "memo_no", "challan_no", "get_pass_no",
                "emp_id", "del_emp_id", "dept_id"],
               ["item_id_id", "ph_sr_no", "lot_no", "staple_length", "lc_no_no", "bales", "lvs", "tr", "unit_price",
                "q_a_comment", "remarks"],
               # PRE-INSERT: CHALLAN_NO / GET_PASS_NO := MAX+1 ; D_O_NO 'IS-' series on the date
               numbers={"d_o_no": lambda o: prefixed_no(F.RcTranMst, "d_o_no", "IS-", "IS"),
                        "challan_no": lambda o: text_no(F.RcTranMst, "challan_no"),
                        "get_pass_no": lambda o: text_no(F.RcTranMst, "get_pass_no")},
               required=["godown_id"], line_required=["ph_sr_no"],
               clean=[_rc_ph_valid(), _rc_stock_check("sales")], badge="challan_no", icon="fas fa-cash-register"),
    # issu: D_O_NO 'IS-', godown/D.O./dept required, purchase serial valid, bales + lbs required, stock check
    _rc_screen("rc_issue", "Raw Cotton Issue", "issu.fmx", "IS",
               ["tran_date", "d_o_no", "godown_id", "dept_id", "issue_unit", "lc_no", "emp_id"],
               ["item_id_id", "ph_sr_no", "lot_no", "staple_length", "lc_no_no", "issue_unit_dtl", "bales", "lvs",
                "unit_price", "q_a_comment", "remarks"],
               numbers={"d_o_no": lambda o: prefixed_no(F.RcTranMst, "d_o_no", "IS-", "IS")},
               required=["d_o_no", "godown_id", "dept_id"], line_required=["ph_sr_no", "bales"],
               clean=[_rc_ph_valid(), _rc_stock_check("issue")], badge="d_o_no", icon="fas fa-sign-out-alt"),
    # invisable_loss: D_O_NO 'RC-' of the 'LS' records, D.O./dept/godown required, purchase serial valid
    _rc_screen("rc_loss", "Invisible Loss Entry", "invisable_loss.fmx", "LS",
               ["tran_date", "d_o_no", "godown_id", "dept_id", "lc_no", "memo_no", "challan_no", "emp_id"],
               ["item_id_id", "ph_sr_no", "lot_no", "staple_length", "lc_no_no", "bales", "lvs", "unit_price", "remarks"],
               numbers={"d_o_no": lambda o: prefixed_no(F.RcTranMst, "d_o_no", "RC-", "LS")},
               required=["d_o_no", "dept_id", "godown_id"], line_required=["ph_sr_no", "bales", "lvs"],
               clean=[_rc_ph_valid(), _rc_stock_check("loss")], badge="d_o_no", icon="fas fa-minus-circle"),
    # weight_gain: same series as Invisible Loss in Oracle (LIKE 'LS%'), D.O./dept/godown required
    _rc_screen("rc_weight_gain", "Weight Gain", "weight_gain.fmx", "WG",
               ["tran_date", "d_o_no", "godown_id", "dept_id", "lc_no", "challan_no", "emp_id"],
               ["item_id_id", "ph_sr_no", "lot_no", "staple_length", "lc_no_no", "bales", "lvs", "unit_price", "remarks"],
               numbers={"d_o_no": lambda o: prefixed_no(F.RcTranMst, "d_o_no", "RC-", "WG")},
               required=["d_o_no", "dept_id", "godown_id"], line_required=["ph_sr_no", "bales", "lvs"],
               clean=[_rc_ph_valid()], badge="d_o_no", icon="fas fa-plus-circle",
               note="Oracle took this number from the Invisible Loss (LS) series; here weight gain has its own series"),
    # raw_cotton_do: D_O_NO typed, must not exist; purchase serial valid
    _rc_screen("rc_do", "Raw Cotton D.O.", "raw_cotton_do.fmx", "DO",
               ["tran_date", "d_o_no", "party_id_id", "lc_no", "memo_no", "challan_no", "get_pass_no", "emp_id"],
               ["item_id_id", "ph_sr_no", "lot_no", "bales", "lvs", "tr", "unit_price", "remarks"],
               required=["d_o_no"], line_required=["ph_sr_no"], clean=[_rc_do_dup, _rc_ph_valid()],
               badge="d_o_no", icon="fas fa-file-signature"),
    # sales_info: MEMO_NO 'SL-' and D_O_NO 'RC-' of the 'A_SL' records, party + D.O. required, purchase serial valid
    _rc_screen("rc_sale_do", "Raw Cotton Sale D.O.", "sales_info.fmx", "A_SL",
               ["tran_date", "d_o_no", "memo_no", "party_id_id", "lc_no", "emp_id"],
               ["item_id_id", "ph_sr_no", "lot_no", "bales", "lvs", "unit_price", "remarks"],
               numbers={"memo_no": lambda o: prefixed_no(F.RcTranMst, "memo_no", "SL-", "A_SL"),
                        "d_o_no": lambda o: prefixed_no(F.RcTranMst, "d_o_no", "RC-", "A_SL")},
               required=["party_id_id", "d_o_no"], line_required=["ph_sr_no"], clean=[_rc_ph_valid()],
               badge="d_o_no", icon="fas fa-file-invoice-dollar",
               note="the journal voucher the Oracle form posted to the accounts is not made here"),
    # landed_info: RC_LANDED_MST, TRAN_TYPE 'FL', PH_NO 'FL-', RCV_TYPE 'UP', buyer/purchase serial/godown required
    _rc_screen("rc_landed", "Actual Landed Weight Entry", "landed_info.fmx", "FL",
               ["tran_date", "ph_no", "supp_id_id", "buyer_id", "lc_no", "godown_id", "party_id_id", "challan_no",
                "emp_id", "dept_id"],
               ["item_id_id", "lot_no", "staple_length", "lc_no_no", "ph_bales", "ph_lbs", "bales", "lvs", "avg_weight",
                "tr", "exss_decs", "short", "remarks"],
               numbers={"ph_no": lambda o: prefixed_no(F.RcLandedMst, "ph_no", "FL-", "FL")},
               required=["ph_no", "buyer_id", "godown_id"], model=F.RcLandedMst, dtl_model=F.RcLandedDtl,
               rcv_type="UP", badge="ph_no", icon="fas fa-balance-scale"),
)


def _landed_refresh(obj, request):
    """BTN.REFRESH of landed_info.fmb: the earlier receipts of the same supplier, L/C, godown and buyer get their
    Lbs from the average landed weight: purchase (RC) PH_LBS = ROUND(PH_BALES * avg weight); L/C receive (R_RC)
    LVS and PH_LBS = ROUND(BALES * avg weight). Only lines that have bales and lbs are changed (as in Oracle).
    One landed line with an avg weight applies to every item; several lines apply to their own item (and lot)."""
    from decimal import ROUND_HALF_UP
    need = [lbl for f, lbl in (("supp_id_id", "supplier"), ("lc_no", "L/C no"), ("godown_id", "godown"),
                               ("buyer_id", "buyer")) if getattr(obj, f) in (None, "")]
    if need:
        raise ValueError("Please check lc no, godown, and buyer name (missing: " + ", ".join(need) + ").")
    avgs = [ln for ln in F.RcLandedDtl.objects.filter(tran_mst_id_id=obj.tran_mst_id) if ln.avg_weight]
    if not avgs:
        raise ValueError("Enter the Avg Weight on the lines and save first.")
    kinds = dict(F.RcTranMst.objects.filter(tran_type__in=["RC", "R_RC"], supp_id_id=obj.supp_id_id, lc_no=obj.lc_no,
                                            godown_id=obj.godown_id, buyer_id=obj.buyer_id)
                 .values_list("tran_mst_id", "tran_type"))
    one = len(avgs) == 1
    n = 0

    def rnd(v):
        return Decimal(v).quantize(Decimal("1"), rounding=ROUND_HALF_UP)

    for d in F.RcTranDtl.objects.filter(tran_mst_id_id__in=list(kinds)).exclude(bales=None).exclude(lvs=None):
        ln = avgs[0] if one else next((a for a in avgs if a.item_id_id == d.item_id_id
                                       and (not a.lot_no or a.lot_no == d.lot_no)), None)
        if ln is None:
            continue
        avg = Decimal(ln.avg_weight)
        if kinds.get(d.tran_mst_id_id) == "RC":
            if d.ph_bales is None:
                continue
            d.ph_lbs = rnd(d.ph_bales * avg)
            d.save(update_fields=["ph_lbs"])
        else:
            d.lvs = d.ph_lbs = rnd(d.bales * avg)
            d.save(update_fields=["lvs", "ph_lbs"])
        n += 1
    return f"Successfully updated your previous receive by avg landed weight ({n} line(s))."


S.get("rc_landed").actions = [
    ("refresh", "Update previous receives by avg weight", "fas fa-sync-alt",
     "Update the Lbs of the earlier purchase / receive lines of this supplier, L/C, godown and buyer "
     "from the avg landed weight?", _landed_refresh)]


# =========================================================================== Waste Cotton

register(
    _setup("wc_group", "Waste Cotton Group", "", F.WcGroup, ["wc_group_name"], {"wc_group_name": "Group Name"},
           number="wc_group_id", icon="fas fa-layer-group", group=WC_GROUP),
    _setup("wc_item", "Waste Cotton Name Information", "ITEM_INFO.fmx", F.WcItem,
           ["wc_item_name", "unit", "wc_group_group_id"],
           {"wc_item_name": "Waste Cotton Name", "unit": "Unit", "wc_group_group_id": "Group"},
           number="wc_item_id", icon="fas fa-recycle", group=WC_GROUP),
    _setup("wc_drop_dust", "Drop / Dust Daily", "wast_drop_dust.fmx", F.WcDropDustDaily,
           ["dr_date", "delv_by_id", "bag", "weight"],
           {"dr_date": "Date", "delv_by_id": "Delivered By", "bag": "Bag", "weight": "Weight"},
           number="drop_dust_id", order=["-dr_date"], icon="fas fa-wind", group=WC_GROUP, search=["dr_date__icontains"]),
)
S.get("wc_item").lov = {"wc_group_group_id": "wc_group"}
S.get("wc_drop_dust").lov = {"delv_by_id": "fac_emp"}

WC_MST_LABELS = {"tran_date": "Date", "do_no": "D.O. No", "ph_no": "Purchase Serial No", "party_id_id": "Party",
                 "remarks": "Remarks", "supp_id": "Supplier", "purchase_by": "Purchase By", "emp_id": "Employee",
                 "memo_no": "Memo No", "gate_pass_no": "Gate Pass No", "challan_no": "Challan No",
                 "dept_id": "Department", "truck_no": "Truck No", "unit_id": "Unit", "rt_no": "Return No"}
WC_MST_LOV = {"party_id_id": "wc_party", "supp_id": "wc_supplier", "emp_id": "fac_emp", "purchase_by": "fac_emp"}


def _wc_kg_lbs(row):
    """KEY-NEXT-ITEM (QNTY): LBS := QNTY*2.2046 ; KEY-NEXT-ITEM (LBS): QNTY := LBS/2.2046."""
    if row.lbs in (None, 0) and row.qnty:
        row.lbs = (dec(row.qnty) * LBS_PER_KG).quantize(Decimal("0.001"))
    elif row.qnty in (None, 0) and row.lbs:
        row.qnty = (dec(row.lbs) / LBS_PER_KG).quantize(Decimal("0.001"))
    return row.lbs


def _wc_child(required=()):
    return Child(F.WcTranDtl, "lines", "Waste Cotton Details", parent_key="tran_mst_id", link="tran_mst_id_id",
                 fields=["wc_group_group_id", "wc_item_id_id", "ph_no", "bales", "bag", "qnty", "lbs", "unit_price",
                         "remarks"],
                 labels={"wc_group_group_id": "Group", "wc_item_id_id": "Waste Cotton", "ph_no": "Purchase No",
                         "bales": "Bales", "bag": "Bag", "lbs": "Lbs", "qnty": "Qnty (kg)", "unit_price": "Unit Price",
                         "remarks": "Remarks"},
                 lov={"wc_group_group_id": "wc_group", "wc_item_id_id": "wc_item"},
                 calc={"amount": ("Total", "v('qnty')*v('unit_price')")},          # formula item TOTAL = QNTY*UNIT_PRICE
                 totals=["bales", "bag", "qnty", "lbs", "amount"], required=["wc_item_id_id"] + list(required),
                 store={**_group_store("wc_group_group_id", "wc_item_id_id", F.WcItem, "wc_item_id", "wc_group_group_id"),
                        "lbs": _wc_kg_lbs},
                 convert=[("qnty", "lbs", "*", 2.2046, 3), ("lbs", "qnty", "/", 2.2046, 3)],
                 note="type Qnty (kg) and Lbs is filled in, or Lbs and Qnty is filled in (1 kg = 2.2046 lbs)")


def _wc_stock_check(label):
    """WHEN-VALIDATE-ITEM (QNTY) of sales.fmx: 'Your Sales is Greater Then Stock'."""
    def check(form, sets, obj):
        want = {}
        for cd in _rows(sets["lines"]):
            if cd.get("wc_item_id_id"):
                q = dec(cd.get("qnty")) or dec(cd.get("lbs")) / LBS_PER_KG
                want[cd["wc_item_id_id"]] = want.get(cd["wc_item_id_id"], Decimal(0)) + q
        errs = []
        for item, q in want.items():
            st = wc_stock(item, exclude_mst=getattr(obj, "tran_mst_id", None))
            if q > st:
                errs.append(f"{_name(F.WcItem, 'wc_item_id', item, 'wc_item_name') or item}: your {label} ({q:,.3f}) "
                            f"is greater than stock ({st:,.3f}).")
        return errs
    return check


def _wc_screen(key, title, oracle, ttype, fields, numbers=None, required=None, clean=None, icon="fas fa-recycle",
               note="", line_required=(), badge=""):
    return Screen(
        key=key, title=title, oracle=oracle, model=F.WcTranMst, base_filter={"tran_type": ttype},
        fields=fields, labels=dict(WC_MST_LABELS), lov=WC_MST_LOV, required=["tran_date"] + (required or []),
        key_field="tran_mst_id", key_label="Tran ID", numbers=numbers or {}, badge=badge,
        badge_label=WC_MST_LABELS.get(badge, ""),
        children=[_wc_child(line_required)],
        clean=_both(_no_negative(["qnty", "lbs", "bales", "bag", "unit_price"]), *(clean or [])),
        list_columns=[(WC_MST_LABELS[f], f) for f in ("ph_no", "do_no", "memo_no", "challan_no") if f in fields]
        + [("Date", "tran_date")]
        + ([("Party", lambda o: _name(F.Party, "party_id", o.party_id_id, "name"))] if "party_id_id" in fields else [])
        + ([("Supplier", lambda o: _name(F.Supplier, "st_supplier_id", o.supp_id, "supp_name"))] if "supp_id" in fields else []),
        search=[f"{f}__icontains" for f in ("ph_no", "do_no", "memo_no", "challan_no") if f in fields],
        order=["-tran_date", "-tran_mst_id"], icon=icon, group=WC_GROUP, note=note)


def _gate_pass_6(o):
    """KEY-NEXT-ITEM (TRAN_DATE) of wast_do: GATE_PASS_NO := LPAD(MAX+1, 6, 0)."""
    return text_no(F.WcTranMst, "gate_pass_no").zfill(6)


register(
    # rcv: PH_NO 'WC-' (M.R.R. no), unit required
    _wc_screen("wc_receive", "Waste Cotton Receive From Mill", "rcv.fmx", "RC",
               ["tran_date", "ph_no", "unit_id", "emp_id", "supp_id", "do_no", "remarks"],
               numbers={"ph_no": lambda o: prefixed_no(F.WcTranMst, "ph_no", "WC-", "RC")},
               required=["ph_no", "unit_id"], badge="ph_no", icon="fas fa-industry"),
    # purches: PH_NO 'WC-', supplier + employee required
    _wc_screen("wc_purchase", "Waste Cotton Purchase", "purches.fmx", "PH",
               ["tran_date", "ph_no", "supp_id", "emp_id", "party_id_id", "do_no"],
               numbers={"ph_no": lambda o: prefixed_no(F.WcTranMst, "ph_no", "WC-", "PH")},
               required=["ph_no", "supp_id", "emp_id"], badge="ph_no", icon="fas fa-shopping-cart"),
    # wast_do: GATE_PASS_NO LPAD(MAX+1,6,0); item required
    _wc_screen("wc_do", "Waste Cotton D.O.", "wast_do.fmx", "DO",
               ["tran_date", "do_no", "party_id_id", "unit_id", "gate_pass_no", "memo_no", "challan_no", "emp_id",
                "remarks"],
               numbers={"gate_pass_no": _gate_pass_6}, required=["do_no", "party_id_id"], badge="do_no",
               icon="fas fa-file-signature"),
    # wast_sales_store: MEMO_NO 'SL-', CHALLAN_NO / GATE_PASS_NO MAX+1
    _wc_screen("wc_sales_store", "Waste Cotton Sales", "wast_sales_store.fmx", "SL",
               ["tran_date", "memo_no", "do_no", "party_id_id", "challan_no", "gate_pass_no", "truck_no", "emp_id",
                "remarks"],
               numbers={"memo_no": lambda o: prefixed_no(F.WcTranMst, "memo_no", "SL-", "SL"),
                        "challan_no": lambda o: text_no(F.WcTranMst, "challan_no"),
                        "gate_pass_no": lambda o: text_no(F.WcTranMst, "gate_pass_no")},
               clean=[_wc_stock_check("sales")], badge="memo_no", icon="fas fa-cash-register"),
    # wt_gain: PH_NO 'WC-', employee required
    _wc_screen("wc_weight_gain", "Waste Cotton Weight Gain", "wt_gain.fmx", "WG",
               ["tran_date", "ph_no", "emp_id", "supp_id", "party_id_id", "do_no", "memo_no"],
               numbers={"ph_no": lambda o: prefixed_no(F.WcTranMst, "ph_no", "WC-", "WG")},
               required=["ph_no", "emp_id"], badge="ph_no", icon="fas fa-plus-circle",
               note="Oracle took this number from the Purchase (PH) series; here weight gain has its own series"),
    # issue_unit_wise: PH_NO 'WC-' (M.R.R. no), unit required
    _wc_screen("wc_issue", "Waste Cotton Issue", "issue_unit_wise.fmx", "IS",
               ["tran_date", "ph_no", "unit_id", "do_no", "party_id_id", "memo_no", "gate_pass_no", "challan_no",
                "emp_id", "supp_id", "remarks"],
               numbers={"ph_no": lambda o: prefixed_no(F.WcTranMst, "ph_no", "WC-", "IS")},
               required=["ph_no", "unit_id"], clean=[_wc_stock_check("issue")], badge="ph_no",
               icon="fas fa-sign-out-alt",
               note="Oracle took this number from the Receive (RC) series; here issues have their own series"),
    # sales.fmx: MEMO_NO 'SL-', DO_NO 'WC-', D.O. + quantity required, sale within stock
    _wc_screen("wc_sale_do", "Waste Cotton Sales D.O.", "sales.fmx", "A_SL",
               ["tran_date", "do_no", "memo_no", "party_id_id", "emp_id", "remarks"],
               numbers={"memo_no": lambda o: prefixed_no(F.WcTranMst, "memo_no", "SL-", field_like="SL"),
                        "do_no": lambda o: prefixed_no(F.WcTranMst, "do_no", "WC-", "A_SL")},
               required=["do_no", "party_id_id"], line_required=["qnty"], clean=[_wc_stock_check("sales")],
               badge="do_no", icon="fas fa-file-invoice-dollar",
               note="the journal voucher the Oracle form posted to the accounts is not made here"),
)


# =========================================================================== Yarn Store

PROD_TYPES = ["EXPORT", "LOCAL", "ROTOR"]
register(
)

YS_MST_LABELS = {"tran_date": "Date", "emp_emp_id": "Employee", "do_no": "D.O. No", "ch_no": "Challan No",
                 "gp_no": "Gate Pass No", "rt_no": "Return No", "mr_no": "M.R. No", "party_party_id": "Party",
                 "remark": "Remarks", "r_type": "Replace Type", "pi_no": "PI No", "lc_no": "L/C No",
                 "party_name": "Party Name", "address": "Address", "party_type": "Party Type",
                 "dept_name": "Department", "del_place": "Delivery Place", "lc_date": "L/C Date", "do_date": "D.O. Date",
                 "imo": "IMO"}
YS_DTL_LABELS = {"prod_count_count_id": "Count", "lot_no": "Lot No", "pkt_qty": "Pkt", "kg_qty": "Kg", "lbs_qty": "Lbs",
                 "rate": "Rate", "stock": "Stock (lbs)", "rp_pkt": "Replace Pkt", "rep_lbs": "Replace Lbs",
                 "rep_kg": "Replace Kg", "rep_tran": "Replace Tran"}


def _kg_lbs(row):
    """KEY-NEXT-ITEM PKT/KG/LBS: KG := PKT*50 (receive), LBS := ROUND(KG*2.2046,3), KG := ROUND(LBS/2.2046,3)."""
    if row.kg_qty in (None, 0) and row.pkt_qty and row.lbs_qty in (None, 0):
        row.kg_qty = Decimal(row.pkt_qty) * 50
    if row.lbs_qty in (None, 0) and row.kg_qty:
        row.lbs_qty = (dec(row.kg_qty) * LBS_PER_KG).quantize(Decimal("0.001"))
    elif row.kg_qty in (None, 0) and row.lbs_qty:
        row.kg_qty = (dec(row.lbs_qty) / LBS_PER_KG).quantize(Decimal("0.001"))
    # KEY-NEXT-ITEM (REP_KG): REP_LBS := ROUND(REP_KG*2.2046,3)
    if row.rep_lbs in (None, 0) and row.rep_kg:
        row.rep_lbs = (dec(row.rep_kg) * LBS_PER_KG).quantize(Decimal("0.001"))
    elif row.rep_kg in (None, 0) and row.rep_lbs:
        row.rep_kg = (dec(row.rep_lbs) / LBS_PER_KG).quantize(Decimal("0.001"))
    return row.lbs_qty


YS_CONVERT = [("kg_qty", "lbs_qty", "*", 2.2046, 3), ("lbs_qty", "kg_qty", "/", 2.2046, 3),
              ("rep_kg", "rep_lbs", "*", 2.2046, 3), ("rep_lbs", "rep_kg", "/", 2.2046, 3)]


def _ys_child(fields, with_stock=False, pkt=False):
    store = {"lbs_qty": _kg_lbs}
    if with_stock:
        store["stock"] = lambda r: ys_stock(r.prod_count_count_id) if r.prod_count_count_id else None
    return Child(F.YsTranDtl, "lines", "Count Details", parent_key="ys_tran_mst_id", link="ys_tran_mst_mst_id",
                 fields=fields, labels=YS_DTL_LABELS, lov={"prod_count_count_id": "ys_count"},
                 calc={"amount": ("Amount", "v('lbs_qty')*v('rate')")} if "rate" in fields else {},
                 totals=[f for f in ("pkt_qty", "kg_qty", "lbs_qty") if f in fields] + (["amount"] if "rate" in fields else []),
                 auto_id="ys_tran_dtl_id", store=store, required=["prod_count_count_id"],
                 # Receive_Entry: KG := PKT*50 ; all: LBS := ROUND(KG*2.2046,3), KG := ROUND(LBS/2.2046,3)
                 convert=([("pkt_qty", "kg_qty", "*", 50, 3)] if pkt else []) + [c for c in YS_CONVERT
                                                                                  if c[0] in fields and c[1] in fields],
                 note="type Kg and Lbs is filled in (or Lbs and Kg is filled in); 1 kg = 2.2046 lbs"
                      + ("; Pkt x 50 = Kg" if pkt else ""))


def _ys_stock_check(label):
    """KEY-NEXT-ITEM (KG_QTY/LBS_QTY): 'Deliver Qnty is Greater then Stock Qnty' / 'Stock Limited.'"""
    def check(form, sets, obj):
        want = {}
        for cd in _rows(sets["lines"]):
            c = cd.get("prod_count_count_id")
            if not c:
                continue
            lbs = dec(cd.get("lbs_qty")) or dec(cd.get("kg_qty")) * LBS_PER_KG
            want[c] = want.get(c, Decimal(0)) + lbs
        errs = []
        for c, q in want.items():
            st = ys_stock(c, exclude_mst=getattr(obj, "ys_tran_mst_id", None))
            if q > st:
                errs.append(f"Count {_name(F.Count, 'prod_count_id', c, 'count_name') or c}: {label} "
                            f"{q:,.3f} lbs is greater than stock {st:,.3f} lbs.")
        return errs
    return check


def _ys_party_name(obj):
    return obj.party_name or _name(F.Party, "party_id", obj.party_party_id, "name")


YS_BADGE = {"RCV": "mr_no", "ADD": "mr_no", "SALE": "ch_no", "CM": "ch_no", "RT": "rt_no"}


def _ys_screen(key, title, oracle, ttype, fields, dtl, numbers=None, required=None, clean=None, stock=False,
               icon="fas fa-dolly-flatbed", note="", pkt=False):
    labels = dict(YS_MST_LABELS)
    badge = YS_BADGE.get(ttype, "do_no")
    return Screen(
        key=key, title=title, oracle=oracle, model=F.YsTranMst, base_filter={"tran_type": ttype},
        fields=fields, labels=labels, lov={"party_party_id": "ys_party", "emp_emp_id": "fac_emp"},
        choices={"party_type": ["LC", "CASH"]}, required=["tran_date"] + (required or []),
        key_field="ys_tran_mst_id", key_label="Tran ID", numbers=numbers or {},
        badge=badge, badge_label=YS_MST_LABELS[badge],
        store={"party_name": _ys_party_name} if "party_party_id" in fields else {},
        children=[_ys_child(dtl, with_stock=stock, pkt=pkt)],
        # KEY-NEXT-ITEM (PKT/KG/LBS/REP_KG/REP_LBS/RATE): 'Negative Qnty Not Allowed'
        clean=_both(_no_negative(["pkt_qty", "kg_qty", "lbs_qty", "rate", "rp_pkt", "rep_kg", "rep_lbs"]), *(clean or [])),
        list_columns=[(YS_MST_LABELS[f], f) for f in ("mr_no", "rt_no", "ch_no", "do_no", "gp_no", "lc_no") if f in fields]
        + [("Date", "tran_date"), ("Party", _ys_party_name)],
        search=[f"{f}__icontains" for f in ("do_no", "lc_no", "pi_no", "party_name") if f in fields + ["party_name"]],
        order=["-tran_date", "-ys_tran_mst_id"], icon=icon, group=YS_GROUP, note=note)


YS_DTL = ["prod_count_count_id", "lot_no", "pkt_qty", "kg_qty", "lbs_qty", "rate"]
YS_REP = YS_DTL + ["rp_pkt", "rep_kg", "rep_lbs"]
YS_RCV = ["prod_count_count_id", "lot_no", "pkt_qty", "kg_qty", "lbs_qty"]          # Receive_Entry: no rate

register(
    _ys_screen("ys_receive", "Yarn Receive Entry", "Receive_Entry.fmx", "RCV",
               ["tran_date", "mr_no", "do_no", "ch_no", "gp_no", "dept_name", "lc_no", "emp_emp_id", "remark"], YS_RCV,
               pkt=True,
               # MR_NO := NVL(MAX(MR_NO),0)+1 WHERE TRAN_TYPE='RCV'
               numbers={"mr_no": lambda o: next_number(F.YsTranMst, "mr_no", tran_type="RCV")},
               icon="fas fa-truck-loading"),
    _ys_screen("ys_sales_store", "Yarn Sales Entry", "Sales_Entry_store.fmx", "SALE",
               ["tran_date", "party_party_id", "party_type", "do_no", "do_date", "pi_no", "lc_no", "lc_date", "ch_no",
                "gp_no", "del_place", "imo", "emp_emp_id", "remark"], YS_DTL,
               # GP_NO / CH_NO := MAX+1 WHERE TRAN_TYPE='SALE'
               numbers={"gp_no": lambda o: next_number(F.YsTranMst, "gp_no", tran_type="SALE"),
                        "ch_no": lambda o: next_number(F.YsTranMst, "ch_no", tran_type="SALE")},
               required=["party_party_id"], clean=[_ys_stock_check("Delivery")], stock=True,
               icon="fas fa-cash-register"),
    _ys_screen("ys_return", "Yarn Return Entry", "Return_Entry.fmx", "RT",
               ["tran_date", "rt_no", "party_party_id", "do_no", "ch_no", "gp_no", "lc_no", "dept_name", "emp_emp_id",
                "remark"], YS_DTL,
               numbers={"rt_no": lambda o: next_number(F.YsTranMst, "rt_no", tran_type="RT")},
               icon="fas fa-undo"),
    _ys_screen("ys_replace", "Yarn Replacement", "YARN_REPLACE.fmx", "REP",
               ["tran_date", "party_party_id", "party_type", "r_type", "do_no", "pi_no", "lc_no", "ch_no", "gp_no",
                "emp_emp_id", "remark"], YS_REP, stock=True, icon="fas fa-exchange-alt",
               note="the accounts lines the Oracle form updated are not changed here"),
    _ys_screen("ys_compensation", "Yarn Compensation", "COMPANSATION.fmx", "CM",
               ["tran_date", "party_party_id", "party_type", "r_type", "do_no", "pi_no", "lc_no", "ch_no", "gp_no",
                "dept_name", "emp_emp_id", "remark"], YS_REP,
               # CH_NO / GP_NO := NVL(MAX(..),0)+1 FROM YS_TRAN_MST
               numbers={"ch_no": lambda o: next_number(F.YsTranMst, "ch_no"),
                        "gp_no": lambda o: next_number(F.YsTranMst, "gp_no")},
               clean=[_ys_stock_check("Compensation")], stock=True, icon="fas fa-hand-holding"),
    _ys_screen("ys_recone", "Yarn Recon / Damage", "RECONE.fmx", "RCL",
               ["tran_date", "party_party_id", "party_type", "do_no", "pi_no", "lc_no", "ch_no", "gp_no", "dept_name",
                "emp_emp_id", "remark"], YS_DTL, clean=[_ys_stock_check("Recon/Damage")], stock=True,
               icon="fas fa-heart-broken"),
    _ys_screen("ys_sample", "Yarn Sample Entry", "SAMPLE_ENTRY.fmx", "SM",
               ["tran_date", "party_party_id", "party_name", "address", "party_type", "do_no", "ch_no", "gp_no", "rt_no",
                "emp_emp_id", "remark"], YS_DTL, stock=True, icon="fas fa-vial"),
    _ys_screen("ys_replace_nosale", "Yarn Replacement (Without Sales)", "NO_SALES_YARN_REPLACE.fmx", "REP",
               ["tran_date", "party_party_id", "party_type", "r_type", "do_no", "pi_no", "lc_no", "ch_no", "gp_no",
                "emp_emp_id", "remark"], YS_REP, stock=True, icon="fas fa-exchange-alt",
               note="same records as Yarn Replacement (TRAN_TYPE 'REP'), as in Oracle"),
    _ys_screen("ys_add", "Yarn Add Entry", "Add_Entry.fmx", "ADD",
               ["tran_date", "mr_no", "party_party_id", "do_no", "lc_no", "emp_emp_id", "remark"], YS_DTL,
               numbers={"mr_no": lambda o: next_number(F.YsTranMst, "mr_no", tran_type="ADD")},
               icon="fas fa-plus-square"),
    _ys_screen("ys_deduct", "Yarn Deduct Entry", "deduct_entry.fmx", "DDC",
               ["tran_date", "party_party_id", "do_no", "pi_no", "lc_no", "emp_emp_id", "remark"], YS_DTL,
               clean=[_ys_stock_check("Deduct")], stock=True, icon="fas fa-minus-square"),
    _ys_screen("ys_sale_do", "Yarn Sales D.O.", "Sales_Entry.fmx", "A_SALE",
               ["tran_date", "party_party_id", "do_no", "pi_no", "lc_no", "ch_no", "gp_no", "emp_emp_id", "remark"],
               YS_DTL, required=["party_party_id", "do_no"], icon="fas fa-file-invoice-dollar",
               note="the journal voucher the Oracle form posted to the accounts is not made here"),
)


# =========================================================================== Production

register(
    _setup("prod_br", "Interruption Purpose", "Prod_intarup_Entry.fmx", F.ProdBr, ["name"], {"name": "Purpose"},
           number="pur_code", icon="fas fa-pause-circle", group=PR_GROUP),
    _setup("prod_shift_incharge", "Shift Incharge", "prod_shift_incharge.fmx", F.ShiftIncharge, ["name"],
           {"name": "Incharge Name"}, icon="fas fa-user-clock", group=PR_GROUP),
    _setup("prod_shift", "Shift", "", F.FacShift, ["shift_name"], {"shift_name": "Shift Name"},
           number="shift_id", icon="fas fa-clock", group=PR_GROUP),
    _setup("prod_pay_shift", "Shift Names (Reports)", "", F.PayShift, ["shift_name"], {"shift_name": "Shift Name"},
           number="shift_id", icon="fas fa-clock", group=PR_GROUP),
)


def _prod_qty(row):
    """POST-CHANGE PROD_QTY: PROD_QTY_KG := PROD_QTY/2.2046; PROD_QTY_KG: PROD_QTY := PROD_QTY_KG*2.2046."""
    if row.prod_qty in (None, 0) and row.prod_qty_kg:
        row.prod_qty = (dec(row.prod_qty_kg) * LBS_PER_KG).quantize(Decimal("0.001"))
    elif row.prod_qty and row.prod_qty_kg in (None, 0):
        row.prod_qty_kg = (dec(row.prod_qty) / LBS_PER_KG).quantize(Decimal("0.001"))
    return row.prod_qty


def _prod_check(form, sets, obj):
    """PROD_PKT / PROD_QTY 'Cannot be Blank'."""
    errs = []
    for cd in _rows(sets["lines"]):
        if cd.get("prod_pkt") in (None, ""):
            errs.append("Production PKT cannot be blank.")
        if not cd.get("prod_qty") and not cd.get("prod_qty_kg"):
            errs.append("Production Qty cannot be blank.")
    return sorted(set(errs))


register(Screen(
    key="prod_production", title="Production", oracle="prod_production.fmx", model=F.ProdMst,
    fields=["prod_date", "prod_type"], labels={"prod_date": "Production Date", "prod_type": "Production Type"},
    choices={"prod_type": PROD_TYPES}, required=["prod_date"],
    key_field="prod_mst_id", key_label="Production ID", key_hidden=True, badge="prod_date", badge_label="Production Date",
    children=[Child(F.ProdDtl, "lines", "Production Details", parent_key="prod_mst_id", link="prod_mst_mst_id",
                    fields=["prod_count_id", "prod_pkt", "prod_qty", "prod_qty_kg"],
                    labels={"prod_count_id": "Count", "prod_pkt": "Pkt", "prod_qty": "Qty (lbs)",
                            "prod_qty_kg": "Qty (kg)"},
                    lov={"prod_count_id": "ys_count"}, totals=["prod_pkt", "prod_qty", "prod_qty_kg"],
                    # POST-CHANGE: PROD_QTY_KG := PROD_QTY/2.2046 ; PROD_QTY := PROD_QTY_KG*2.2046
                    convert=[("prod_qty", "prod_qty_kg", "/", 2.2046, 3), ("prod_qty_kg", "prod_qty", "*", 2.2046, 3)],
                    auto_id="prod_dtl_id", required=["prod_count_id"],
                    store={"prod_qty": _prod_qty,
                           "prod_count": lambda r: _name(F.Count, "prod_count_id", r.prod_count_id, "count_name")},
                    note="type Lbs and Kg is filled in, or Kg and Lbs is filled in (1 kg = 2.2046 lbs)")],
    clean=_both(_prod_check, _no_negative(["prod_pkt", "prod_qty", "prod_qty_kg"])),
    list_columns=[("Date", "prod_date"), ("Type", "prod_type")],
    search=["prod_type__icontains"], order=["-prod_date", "-prod_mst_id"], icon="fas fa-cogs", group=PR_GROUP,
    delete_children=True,
))


# =========================================================================== Spare Parts - setup

register(
    _setup("sp_unit", "Unit Convert", "sp_convert_unit.fmx", F.StUnitConvert, ["unit_name", "convert_unit", "convert_qty"],
           {"unit_name": "Unit Name", "convert_unit": "Convert Unit", "convert_qty": "Convert Qty"},
           number="st_unit_convert_id", icon="fas fa-ruler-combined", group=SP_GROUP),
    _setup("sp_location", "Store Location", "sp_location_name.fmx", F.StLocation,
           ["loc_name", "address", "floor_no", "incharge_emp_id"],
           {"loc_name": "Location Name", "address": "Address", "floor_no": "Floor No", "incharge_emp_id": "Incharge"},
           number="st_location_id", icon="fas fa-map-marker-alt", group=SP_GROUP),
    _setup("sp_location_item", "Items Locations", "location_setup.fmx", F.StLocationItem,
           ["st_location_id", "st_group_group_id_id", "item_code", "floor_no", "incharge_emp_id"],
           {"st_location_id": "Location", "st_group_group_id_id": "Group", "item_code": "Item Code",
            "floor_no": "Floor No", "incharge_emp_id": "Incharge"},
           icon="fas fa-map-pin", group=SP_GROUP, order=["st_location_id", "item_code"], search=["item_code__icontains"]),
    _setup("sp_part_no", "Items Part No", "sp_part_no.fmx", F.SpPartNo,
           ["part_name", "group_group_id2", "st_group_item_id_id2"],
           {"part_name": "Part No", "group_group_id2": "Group", "st_group_item_id_id2": "Item"},
           number="part_id", icon="fas fa-barcode", group=SP_GROUP),
    Screen(key="sp_user", title="Module Related Employee", oracle="sp_user_info.fmx", model=EmpInfo, mode="grid",
           fields=["e_name", "degnation"], labels={"e_name": "Employee Name", "degnation": "Designation"},
           required=["e_name"], numbers={"emp_id": lambda o: next_number(EmpInfo, "emp_id")},
           grid_readonly=[("ID", lambda o: o.emp_id)], grid_extra=5,
           grid_filters=[("q", "Name", ["e_name__icontains"], "search")], order=["e_name"],
           icon="fas fa-id-badge", group=SP_GROUP, note="the employees used as Received By / Incharge in the factory screens"),
)
S.get("sp_location").lov = {"incharge_emp_id": "fac_emp"}
S.get("sp_location_item").lov = {"st_location_id": "st_location", "st_group_group_id_id": "st_group",
                                 "incharge_emp_id": "fac_emp"}
S.get("sp_part_no").lov = {"group_group_id2": "st_group", "st_group_item_id_id2": "st_item"}


def _part_store(field, src_model, key, src_field):
    return lambda o: _name(src_model, key, getattr(o, field), src_field)


S.get("sp_part_no").store = {"item_name": _part_store("st_group_item_id_id2", F.StGroupItem, "st_group_item_id", "item_name"),
                             "item_code": _part_store("st_group_item_id_id2", F.StGroupItem, "st_group_item_id", "item_code"),
                             "group_name": _part_store("group_group_id2", F.StGroup, "st_group_id", "group_name")}
S.get("sp_location_item").store = {
    "loc_name": _part_store("st_location_id", F.StLocation, "st_location_id", "loc_name"),
    "address": _part_store("st_location_id", F.StLocation, "st_location_id", "address")}

def _sp_item_code(row):
    """PRE-INSERT (ST_GROUP_ITEM): ITEM_CODE := SUBSTR(group_code,1,4) || (MAX(SUBSTR(item_code,5))+1)."""
    if row.item_code:
        return row.item_code
    gc = _name(F.StGroup, "st_group_id", row.group_group_id, "group_code") or ""
    best = int(gc[4:]) if gc[4:].isdigit() else 0
    for c in F.StGroupItem.objects.filter(group_group_id=row.group_group_id).values_list("item_code", flat=True):
        if c and c[4:].isdigit():
            best = max(best, int(c[4:]))
    return f"{gc[:4]}{best + 1}"


def _sp_group_check(form, sets, obj):
    """Duplicate group code (KEY-NEXT-ITEM GROUP_CODE), duplicate item code / item name (ST_GROUP_ITEM)."""
    errs = []
    gc = (form.cleaned_data.get("group_code") or "").strip()
    qs = F.StGroup.objects.filter(group_code=gc)
    if obj is not None:
        qs = qs.exclude(pk=obj.pk)
    if gc and qs.exists():
        errs.append("Duplicate group code. Please enter another group code.")
    codes, names = set(), set()
    for f in sets["items"].forms:
        cd = getattr(f, "cleaned_data", None) or {}
        if not cd or cd.get("DELETE") or not S.row_has_data(f):
            continue
        pk = f.instance.pk
        code, name = (cd.get("item_code") or "").strip(), (cd.get("item_name") or "").strip().lower()
        if code and (code in codes or F.StGroupItem.objects.filter(item_code=code).exclude(pk=pk).exists()):
            errs.append(f"Duplicate item code {code}.")
        if name and (name in names or F.StGroupItem.objects.filter(item_name__iexact=name).exclude(pk=pk).exists()):
            errs.append(f"Duplicate item name {cd.get('item_name')}.")
        codes.add(code); names.add(name)
    return errs


# sp_group_item.fmx had the group (ST_GROUP) and its items (ST_GROUP_ITEM) on one form; here they are two forms.
def _sp_group_dups(form, sets, obj):
    """KEY-NEXT-ITEM (GROUP_CODE): 'Duplicate Group Name. Please Enter Another Group Name'."""
    errs, seen = [], set()
    for f in sets["rows"].forms:
        cd = getattr(f, "cleaned_data", None) or {}
        if not cd or cd.get("DELETE") or not S.row_has_data(f):
            continue
        gc = (cd.get("group_code") or "").strip()
        if gc and (gc in seen or F.StGroup.objects.filter(group_code=gc).exclude(pk=f.instance.pk).exists()):
            errs.append(f"Duplicate group code {gc}. Please enter another group code.")
        seen.add(gc)
    return errs


def _sp_item_dups(form, sets, obj):
    """WHEN-VALIDATE-ITEM (ITEM_CODE): 'Duplicate Item Code'; KEY-NEXT-ITEM (PART_NUMBER): 'Duplicate Item Name'."""
    errs, codes, names = [], set(), set()
    for f in sets["rows"].forms:
        cd = getattr(f, "cleaned_data", None) or {}
        if not cd or cd.get("DELETE") or not S.row_has_data(f):
            continue
        pk = f.instance.pk
        code, name = (cd.get("item_code") or "").strip(), (cd.get("item_name") or "").strip().lower()
        if code and (code in codes or F.StGroupItem.objects.filter(item_code=code).exclude(pk=pk).exists()):
            errs.append(f"Duplicate item code {code}.")
        if name and (name in names or F.StGroupItem.objects.filter(item_name__iexact=name).exclude(pk=pk).exists()):
            errs.append(f"Duplicate item name {cd.get('item_name')}.")
        codes.add(code); names.add(name)
    return errs


register(
    Screen(key="sp_group", title="Group Entry", oracle="sp_group_item.fmx", model=F.StGroup, mode="grid",
           fields=["group_code", "group_name"], labels={"group_code": "Group Code", "group_name": "Group Name"},
           required=["group_code", "group_name"],
           numbers={"st_group_id": lambda o: next_number(F.StGroup, "st_group_id")},   # PRE-INSERT: MAX+1
           grid_extra=5, grid_filters=[("q", "Group code or name", ["group_code__icontains", "group_name__icontains"], "search")],
           order=["group_code"], clean=_sp_group_dups, icon="fas fa-sitemap", group=SP_GROUP),
    Screen(key="sp_item", title="Item Entry", oracle="sp_group_item.fmx", model=F.StGroupItem, mode="grid",
           fields=["group_group_id", "item_code", "item_name", "part_number", "unit_name", "st_convert_convert_id",
                   "rate", "re_order_level", "location", "entry_date"],
           labels={"group_group_id": "Group", "item_code": "Item Code", "item_name": "Item Name", "part_number": "Part No",
                   "unit_name": "Unit", "st_convert_convert_id": "Convert Unit", "rate": "Rate",
                   "re_order_level": "Re-order Level", "location": "Location", "entry_date": "Entry Date"},
           lov={"group_group_id": "st_group", "st_convert_convert_id": "st_unit"},
           required=["group_group_id", "item_name"],
           numbers={"st_group_item_id": lambda o: next_number(F.StGroupItem, "st_group_item_id")},
           store={"item_name": lambda r: _initcap(r.item_name), "item_code": _sp_item_code},
           grid_extra=5,
           grid_filters=[("grp", "Group", "group_group_id", "lov:st_group"),
                         ("q", "Item code or name", ["item_code__icontains", "item_name__icontains"], "search")],
           order=["group_group_id", "item_code"], clean=_sp_item_dups, icon="fas fa-boxes", group=SP_GROUP,
           note="pick the group first; Item Code = first 4 characters of the group code + next number when left blank"),
)


# =========================================================================== Spare Parts - transactions

def _conv_qty(unit_id):
    return dec(_name(F.StUnitConvert, "st_unit_convert_id", unit_id, "convert_qty")) or Decimal(1)


def _actual(row):
    """POST-CHANGE (CONVERT_UNIT_QTY): ACTUAL_RECV_QTY := CONVERT_QTY of the unit * CONVERT_UNIT_QTY."""
    if row.actual_recv_qty in (None, 0) and row.convert_unit_qty:
        row.actual_recv_qty = _conv_qty(row.unit_id) * dec(row.convert_unit_qty)
    return row.actual_recv_qty


def _req_qty(row):
    """ST_REQ_DTL: REQ_QTY := CONVERT_QTY * CONVERT_UNIT_QTY."""
    if row.req_qty in (None, 0) and row.convert_unit_qty:
        row.req_qty = _conv_qty(row.unit_id) * dec(row.convert_unit_qty)
    return row.req_qty


SP_MST_LABELS = {"tran_date": "Date", "challan_no": "Challan No", "mrr_no": "M.R.R. No", "recv_emp_emp_id": "Received By",
                 "issue_dept_id": "Department", "sr_no": "Sr No", "remarks": "Remarks", "req_no": "Requisition No",
                 "loc_id": "Store Location", "st_supplier_id": "Supplier", "return_no": "Return No",
                 "using_unit_id_mst": "Using Unit", "name_unit": "Unit Name", "sr_no_sl": "Issue Sl No"}
SP_DTL_LABELS = {"group_group_id": "Group", "item_item_id": "Item", "unit_id": "Unit", "qty": "Challan Qty",
                 "convert_unit_qty": "Qty (unit)", "actual_recv_qty": "Actual Qty", "rate": "Rate", "r_for": "Reason / For",
                 "opbal": "Stock", "req_no_2": "Req No", "using_unit_id_dtl": "Using Unit"}


def _sp_child(fields, stock=False):
    store = {**_group_store("group_group_id", "item_item_id", F.StGroupItem, "st_group_item_id", "group_group_id"),
             "actual_recv_qty": _actual}
    if stock:
        store["opbal"] = lambda r: sp_stock(r.item_item_id) if r.item_item_id else None
    return Child(F.StTranDtl, "lines", "Items", parent_key="st_tran_mst_id", link="tran_mst_mst_id", fields=fields,
                 labels=SP_DTL_LABELS, lov={"group_group_id": "st_group", "item_item_id": "st_item", "unit_id": "st_unit"},
                 calc={"amount": ("Amount", "v('actual_recv_qty')*v('rate')")} if "rate" in fields else {},
                 totals=["actual_recv_qty"] + (["amount"] if "rate" in fields else []),
                 auto_id="st_tran_dtl_id", store=store, required=["item_item_id"],
                 note="Actual Qty = unit's convert qty x Qty (unit) when left blank")


def _sp_stock_check(form, sets, obj):
    """KEY-NEXT-ITEM (CONVERT_UNIT_QTY / ACTUAL_RECV_QTY): 'You can not Issue Greater Than Stock'."""
    want = {}
    for cd in _rows(sets["lines"]):
        item = cd.get("item_item_id")
        if not item:
            continue
        q = dec(cd.get("actual_recv_qty")) or _conv_qty(cd.get("unit_id")) * dec(cd.get("convert_unit_qty"))
        want[item] = want.get(item, Decimal(0)) + q
    errs = []
    for item, q in want.items():
        st = sp_stock(item, exclude_mst=getattr(obj, "st_tran_mst_id", None))
        if q > st:
            errs.append(f"{_name(F.StGroupItem, 'st_group_item_id', item, 'item_name') or item}: "
                        f"you can not issue {q:g}, greater than stock {st:g}.")
    return errs


SP_BADGE = {"PURCHASE": "mrr_no", "ISSUE": "sr_no_sl", "RETURN": "return_no", "OPBAL": "tran_date"}


def _sp_req_limit(form, sets, obj):
    """WHEN-VALIDATE-ITEM (ACTUAL_RECV_QTY) of sp_purchase: received (before + now) must not pass the requisition qty."""
    from django.db.models import Sum
    errs = []
    for cd in _rows(sets["lines"]):
        req, item = cd.get("req_no_2"), cd.get("item_item_id")
        if req in (None, "") or not item:
            continue
        req_no = str(int(dec(req)))
        wanted = F.StReqDtl.objects.filter(item_item_id=item, req_mst_mst_id__in=F.StReqMst.objects.filter(
            req_no=req_no).values("st_req_mst_id")).aggregate(s=Sum("req_qty"))["s"]
        if wanted is None:
            continue
        before = F.StTranDtl.objects.filter(req_no_2=req, item_item_id=item, tran_mst_mst_id__in=F.StTranMst.objects.filter(
            tran_type="PURCHASE").exclude(st_tran_mst_id=getattr(obj, "st_tran_mst_id", None)).values("st_tran_mst_id"))
        v1 = dec(before.aggregate(s=Sum("actual_recv_qty"))["s"])
        now = dec(cd.get("actual_recv_qty")) or _conv_qty(cd.get("unit_id")) * dec(cd.get("convert_unit_qty"))
        if v1 + now > dec(wanted):
            errs.append(f"{_name(F.StGroupItem, 'st_group_item_id', item, 'item_name') or item}: received quantity more "
                        f"than requisition {req_no} quantity ({dec(wanted):g}). Previous receive quantity {v1:g}.")
    return errs


def _sp_sr_dup(form, sets, obj):
    """KEY-NEXT-ITEM (SR_NO) of sp_issue2: 'Duplicate SR No.'"""
    sr = (form.cleaned_data.get("sr_no") or "").strip()
    qs = F.StTranMst.objects.filter(tran_type="ISSUE", sr_no=sr)
    if obj is not None:
        qs = qs.exclude(pk=obj.pk)
    return ["Duplicate SR No."] if sr and qs.exists() else []


def _sp_positive(form, sets, obj):
    """WHEN-VALIDATE-ITEM (CONVERT_UNIT_QTY) of sp_return: 'Please Insert The Positive Value'."""
    return ["Please insert a positive Qty (unit) on every line."] if any(
        dec(cd.get("convert_unit_qty")) <= 0 for cd in _rows(sets["lines"])) else []


def _sp_screen(key, title, oracle, ttype, fields, dtl, numbers=None, required=None, clean=None, stock=False,
               icon="fas fa-tools", note=""):
    labels = dict(SP_MST_LABELS)
    badge = SP_BADGE[ttype]
    return Screen(
        key=key, title=title, oracle=oracle, model=F.StTranMst, base_filter={"tran_type": ttype},
        fields=fields, labels=labels,
        lov={"recv_emp_emp_id": "fac_emp", "issue_dept_id": "fac_dept", "loc_id": "st_location",
             "st_supplier_id": "st_supplier"},
        required=["tran_date"] + (required or []), key_field="st_tran_mst_id", key_label="Tran ID",
        badge=badge, badge_label=SP_MST_LABELS[badge],
        numbers=numbers or {}, children=[_sp_child(dtl, stock)],
        clean=_both(_no_negative(["qty", "convert_unit_qty", "actual_recv_qty"]), *(clean or [])),
        list_columns=[(SP_MST_LABELS[f], f) for f in ("mrr_no", "sr_no_sl", "return_no", "challan_no", "req_no") if f in fields]
        + [("Date", "tran_date")]
        + ([("Supplier", lambda o: _name(F.StSupplier, "st_supplier_id", o.st_supplier_id, "supp_name"))]
           if "st_supplier_id" in fields else []),
        search=[f"{f}__icontains" for f in ("mrr_no", "challan_no", "req_no", "return_no", "remarks") if f in fields],
        order=["-tran_date", "-st_tran_mst_id"], icon=icon, group=SP_GROUP, note=note)


register(
    _sp_screen("sp_opbal", "Spare Parts Opening Balance", "sp_opbal.fmx", "OPBAL",
               ["tran_date", "loc_id", "remarks"],
               ["group_group_id", "item_item_id", "unit_id", "convert_unit_qty", "actual_recv_qty", "rate"],
               icon="fas fa-door-open"),
    _sp_screen("sp_purchase", "Spare Parts Purchase Entry", "sp_purchase.fmx", "PURCHASE",
               ["tran_date", "mrr_no", "challan_no", "st_supplier_id", "req_no", "loc_id", "recv_emp_emp_id",
                "issue_dept_id", "name_unit", "remarks"],
               ["group_group_id", "item_item_id", "unit_id", "qty", "convert_unit_qty", "actual_recv_qty", "rate",
                "req_no_2", "r_for"],
               # MRR_NO := NVL(MAX(TO_NUMBER(MRR_NO)),0)+1 WHERE TRAN_TYPE='PURCHASE'
               numbers={"mrr_no": lambda o: text_no(F.StTranMst, "mrr_no", tran_type="PURCHASE")},
               required=["mrr_no"], clean=[_sp_req_limit], icon="fas fa-shopping-cart"),
    _sp_screen("sp_issue", "Spare Parts Issue Entry", "sp_issue2.fmx", "ISSUE",
               ["tran_date", "sr_no_sl", "sr_no", "req_no", "issue_dept_id", "recv_emp_emp_id", "loc_id", "name_unit",
                "remarks"],
               ["group_group_id", "item_item_id", "unit_id", "convert_unit_qty", "actual_recv_qty", "rate", "r_for",
                "req_no_2", "opbal"],
               # SR_NO_SL := NVL(MAX(SR_NO_SL),0)+1
               numbers={"sr_no_sl": lambda o: next_number(F.StTranMst, "sr_no_sl")},
               required=["issue_dept_id", "sr_no", "name_unit"], clean=[_sp_sr_dup, _sp_stock_check], stock=True,
               icon="fas fa-sign-out-alt"),
    _sp_screen("sp_return", "Spare Parts Return Entry", "sp_return.fmx", "RETURN",
               ["tran_date", "return_no", "sr_no", "issue_dept_id", "recv_emp_emp_id", "loc_id", "name_unit", "remarks"],
               ["group_group_id", "item_item_id", "unit_id", "qty", "convert_unit_qty", "actual_recv_qty", "rate", "r_for"],
               clean=[_sp_positive], icon="fas fa-undo"),
)
S.get("sp_issue").children[0].labels = {**SP_DTL_LABELS, "opbal": "Stock (on save)"}

# the Using Unit list of sp_req.fmb and its number (USING_UNIT_ID)
USING_UNITS = {"MCTML-1": 1, "MCTML-2": 2, "MCTML-3": 3, "PCTML": 4, "MKML": 5, "MTML": 6, "Sonali Twisting": 8,
               "Cvil": 9, "ASUCHEM": 10}

register(Screen(
    key="sp_req", title="Spare Parts Requisition Entry", oracle="sp_req.fmx", model=F.StReqMst,
    fields=["req_date", "req_no", "req_dept_id", "req_emp_id", "unit_name", "remarks"],
    labels={"req_date": "Requisition Date", "req_no": "Requisition No", "req_dept_id": "Department",
            "req_emp_id": "Requisition By", "unit_name": "Using Unit", "remarks": "Remarks"},
    lov={"req_dept_id": "fac_dept", "req_emp_id": "fac_emp"}, required=["req_date", "req_no", "req_dept_id", "req_emp_id"],
    choices={"unit_name": list(USING_UNITS)},
    # WHEN-LIST-CHANGED ST_REQ_MST.UNIT_USING: the unit's number (any other unit 7)
    store={"using_unit_id": lambda o: USING_UNITS.get(o.unit_name, 7) if o.unit_name else None},
    key_hidden=True, badge="req_no", badge_label="Requisition No",
    key_field="st_req_mst_id", key_label="Req ID",
    numbers={"req_no": lambda o: text_no(F.StReqMst, "req_no")},
    children=[Child(F.StReqDtl, "lines", "Items", parent_key="st_req_mst_id", link="req_mst_mst_id",
                    fields=["group_group_id", "item_item_id", "part_no", "unit_id", "convert_unit_qty", "req_qty"],
                    labels={"group_group_id": "Group", "item_item_id": "Item", "part_no": "Part No", "unit_id": "Unit",
                            "convert_unit_qty": "Qty (unit)", "req_qty": "Req Qty"},
                    lov={"group_group_id": "st_group", "item_item_id": "st_item", "unit_id": "st_unit"},
                    totals=["req_qty"], auto_id="st_req_dtl_id",
                    store={**_group_store("group_group_id", "item_item_id", F.StGroupItem, "st_group_item_id",
                                          "group_group_id"), "req_qty": _req_qty},
                    required=["item_item_id"])],
    list_columns=[("Req No", "req_no"), ("Date", "req_date"),
                  ("Department", lambda o: _name(F.Dept, "dept_id", o.req_dept_id, "dept_name"))],
    search=["req_no__icontains", "remarks__icontains"], order=["-req_date", "-st_req_mst_id"],
    icon="fas fa-clipboard-list", group=SP_GROUP,
))

register(Screen(
    key="sp_gate_pass", title="General Gate Pass", oracle="SP_GATE_PASS.fmx", model=F.SpGetMst,
    fields=["tr_date", "get_pass_no", "challan_no", "party", "addr", "do_no", "get_way", "rruck_no", "remarks"],
    labels={"tr_date": "Date", "get_pass_no": "Gate Pass No", "challan_no": "Challan No", "party": "Party",
            "addr": "Address", "do_no": "D.O. No", "get_way": "Gate Way", "rruck_no": "Truck No", "remarks": "Remarks"},
    required=["tr_date", "party", "get_pass_no"], key_field="tran_mst_id", key_label="Tran ID",
    key_hidden=True, badge="get_pass_no", badge_label="Gate Pass No",
    # PRE-INSERT: GET_PASS_NO / CHALLAN_NO := NVL(MAX(..),0)+1
    numbers={"get_pass_no": lambda o: next_number(F.SpGetMst, "get_pass_no"),
             "challan_no": lambda o: text_no(F.SpGetMst, "challan_no")},
    children=[Child(F.SpGetDtl, "lines", "Goods", parent_key="tran_mst_id", link="tran_mst_id_id",
                    fields=["item", "unit", "qnty"], labels={"item": "Item", "unit": "Unit", "qnty": "Qnty"},
                    totals=["qnty"], required=["item"])],
    list_columns=[("Gate Pass", "get_pass_no"), ("Date", "tr_date"), ("Challan", "challan_no"),
                  ("Party", "party")],
    search=["party__icontains", "challan_no__icontains", "do_no__icontains"], order=["-tr_date", "-tran_mst_id"],
    icon="fas fa-door-closed", group=SP_GROUP, delete_children=True,
))


# =========================================================================== common to every factory form

def _numbering(screen):
    """The Oracle forms show the next serial (PH_NO, D_O_NO, MR_NO ...) as soon as the date is entered, and the
    user may change it. Here: a new record opens with the next numbers and today's date filled in. On save a number
    that another record took in the meantime is replaced by the next free one; on an existing record a number that
    another record already has is refused (the forms' duplicate checks)."""
    numbers, date_fields = dict(screen.numbers), [f for f in screen.fields if f.endswith("date")][:1]
    own_initial = screen.initial

    def initial(request):
        from datetime import date
        out = dict(own_initial(request) if own_initial else {})
        for f in date_fields:
            out.setdefault(f, date.today())
        for f, fn in numbers.items():
            if f in screen.fields:
                out.setdefault(f, fn(None))
        return out

    def renumber(form, sets, obj):
        errs = []
        for f, fn in numbers.items():
            v = getattr(form.instance, f, None)
            if v in (None, ""):
                continue
            taken = screen.queryset().filter(**{f: v})
            if obj is not None:
                taken = taken.exclude(pk=obj.pk)
            if not taken.exists():
                continue
            if obj is None:                      # new record: someone saved this number first -> next one
                setattr(form.instance, f, fn(None))
            elif str(getattr(screen.model.objects.get(pk=obj.pk), f) or "") != str(v):   # changed to a used number
                errs.append(f"{screen.labels.get(f, f)} {v} already exists.")
        return errs

    screen.initial = initial
    screen.clean = _both(renumber, screen.clean) if screen.clean else renumber


for _s in S.REGISTRY.values():
    if not _s.group.startswith("Factory"):
        continue
    # shared LOV / choice maps: keep only the fields each screen shows
    _s.lov = {k: v for k, v in _s.lov.items() if k in _s.fields}
    _s.choices = {k: v for k, v in _s.choices.items() if k in _s.fields}
    # Purchase Serial No is a display item: generated, not typed
    if _s.mode == "master" and "ph_no" in _s.numbers and "ph_no" in _s.fields:
        _s.display = ["ph_no"]
        _s.required = [f for f in _s.required if f != "ph_no"]
    if _s.mode == "master":
        _s.key_hidden = True                     # TRAN_MST_ID etc. are internal ids (MAX+1), hidden in the forms
        _s.delete_children = True                # BTN.DELETE: delete the detail lines, then the master
        _numbering(_s)
