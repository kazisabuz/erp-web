"""
Make the factory and procurement entry forms show the same fields as the Oracle forms.

Checked item by item against the .fmb files (tools/form_layout.py: an item is shown when it is placed on a
canvas): fields the Oracle form does not show are taken off the web form, fields it shows are added.
  header  remove : not shown in Oracle -> not on the web form (the column and its data stay in the table)
  lines   remove : not shown in Oracle, nothing fills it -> not on the line
  lines   hide   : not shown in Oracle but filled / used (copied from the header, worked out) -> hidden input
  add / display  : shown in Oracle -> on the web form (display = read-only, filled on save)
Kept on purpose although Oracle has no item of that name: the group before the item (asked for), the date and
unit list of the spare parts requisition, names shown through a list (supplier, party, item, count).
"""
from decimal import Decimal

from factory import models as F
from factory.stock import ys_stock
from procurement import models as P
from sales import screens as S
from sales.screens import dec

LAYOUT = {
    # ------------------------------------------------------------------ Raw cotton
    "rc_receive": {"header": {"remove": ["challan_no", "memo_no"], "add": ["rpk"]},
                   "lines": {"hide": ["lc_no_no"]}},
    "rc_rest_purchase": {"header": {"remove": ["d_o_no"]}, "lines": {"remove": ["remarks"]}},
    "rc_sales_store": {"header": {"remove": ["lc_no"]}, "lines": {"hide": ["unit_price"]}},
    "rc_issue": {"header": {"remove": ["lc_no"]}, "lines": {"hide": ["issue_unit_dtl"]}},
    "rc_loss": {"header": {"remove": ["lc_no", "memo_no", "challan_no"]}, "lines": {"add": ["q_a_comment"]}},
    "rc_weight_gain": {"header": {"remove": ["lc_no", "challan_no"]}, "lines": {"add": ["q_a_comment"]}},
    "rc_do": {"header": {"remove": ["lc_no", "memo_no", "challan_no", "get_pass_no"]}, "lines": {"hide": ["unit_price"]}},
    "rc_sale_do": {"header": {"remove": ["lc_no"]}},
    "rc_landed": {"header": {"remove": ["challan_no"], "add": ["rpk"]},
                  "lines": {"hide": ["lc_no_no"], "remove": ["exss_decs", "short", "remarks"]}},
    # ------------------------------------------------------------------ Waste cotton
    "wc_receive": {"header": {"remove": ["do_no", "remarks"]}, "lines": {"remove": ["ph_no", "remarks"]}},
    "wc_purchase": {"header": {"remove": ["do_no"]}, "lines": {"remove": ["ph_no", "remarks"]}},
    "wc_do": {"header": {"remove": ["unit_id", "gate_pass_no", "memo_no", "challan_no"]}},
    "wc_sales_store": {"lines": {"remove": ["ph_no", "remarks"]}},
    "wc_weight_gain": {"header": {"remove": ["do_no", "memo_no"]}, "lines": {"remove": ["ph_no", "remarks"]}},
    "wc_issue": {"header": {"remove": ["do_no", "memo_no", "gate_pass_no", "challan_no", "remarks"]},
                 "lines": {"remove": ["ph_no", "remarks"]}},
    "wc_sale_do": {"header": {"remove": ["memo_no", "remarks"]}, "lines": {"remove": ["ph_no", "remarks"]}},
    # ------------------------------------------------------------------ Yarn store (STOCK: shown in Oracle)
    "ys_receive": {"header": {"remove": ["do_no", "ch_no", "gp_no", "lc_no"]}},
    "ys_sales_store": {"header": {"remove": ["lc_date"]}, "lines": {"stock": True}},
    "ys_return": {"header": {"remove": ["gp_no", "dept_name"]}},
    "ys_replace": {"header": {"remove": ["r_type", "ch_no", "gp_no"]}, "lines": {"remove": ["rate"], "stock": True}},
    "ys_compensation": {"header": {"remove": ["r_type", "dept_name"]},
                        "lines": {"remove": ["rp_pkt", "rep_kg", "rep_lbs"], "stock": True}},
    "ys_recone": {"header": {"remove": ["party_type", "do_no", "pi_no", "ch_no", "gp_no", "dept_name"]},
                  "lines": {"stock": True}},
    "ys_sample": {"header": {"remove": ["party_type", "do_no", "rt_no"]}, "lines": {"stock": True}},
    "ys_replace_nosale": {"header": {"remove": ["r_type", "ch_no", "gp_no"]}, "lines": {"remove": ["rate"], "stock": True}},
    "ys_add": {"header": {"remove": ["do_no", "lc_no"]}, "lines": {"remove": ["rate"]}},
    "ys_deduct": {"header": {"remove": ["do_no", "pi_no"]}, "lines": {"stock": True}},
    "ys_sale_do": {"header": {"remove": ["ch_no", "gp_no"]}, "lines": {"remove": ["lot_no"], "stock": True}},
    # ------------------------------------------------------------------ Production / spare parts
    "prod_production": {"header": {"remove": ["prod_type"]}},
    "sp_location_item": {"header": {"remove": ["floor_no"]}},
    "sp_item": {"header": {"remove": ["unit_name", "rate", "re_order_level", "entry_date"]}},
    "sp_purchase": {"lines": {"remove": ["qty", "r_for"]}},
    "sp_issue": {"header": {"remove": ["req_no"]}, "lines": {"remove": ["r_for", "req_no_2"]}},
    "sp_return": {"header": {"remove": ["sr_no"]}, "lines": {"remove": ["qty", "r_for"]}},
    "sp_gate_pass": {"header": {"remove": ["do_no"]}},
    # ------------------------------------------------------------------ Procurement
    "pr_requisition": {"lines": {"remove": ["item_dtl"]}},
    "pr_appr_store": {"header": {"display": ["ed_ev", "ed_ev_comm", "md_ev", "md_ev_comm"]},
                      "lines": {"remove": ["item_dtl", "req_date"]}},
    "pr_appr_ed": {"header": {"display": ["md_ev", "md_ev_comm"]}, "lines": {"remove": ["item_dtl", "req_date"]}},
    "pr_appr_md": {"lines": {"remove": ["item_dtl", "req_date"]}},
    "pr_appr_final": {"header": {"display": ["req_type"]}, "lines": {"hide": ["unit_price"]}},
    "pr_normal_purchase": {"header": {"remove": ["ord_no", "work_or_date"], "display": ["reg_date", "req_type"],
                                      "add": ["remarks"]},
                           "lines": {"remove": ["item_dtl", "stock"]}},
    "pr_work_order": {"header": {"remove": ["pur_date"], "display": ["reg_date"], "add": ["remarks"]},
                      "conds": {"remove": ["sl_no"]}},
    "pr_export_purchase": {"header": {"remove": ["work_or_date", "ed_date"], "display": ["reg_date"]}},
    "pr_booking": {"header": {"remove": ["pi_number", "pi_date", "lc_send", "lc_number", "lc_date", "shipment_date",
                                         "shipped_on", "arrive_date", "file_no"]},
                   "lines": {"remove": ["status"]}},
    "pr_lc_info": {"header": {"remove": ["lc_send"]}, "lines": {"remove": ["status"], "display": ["pur_qnty"]}},
    "pr_planning": {"header": {"remove": ["rcp_id", "total_qty", "avg_price"]},
                    "lines": {"hide": ["tot_lbs"], "display": ["uses_per"]}},
}

LABELS = {"rpk": "RPK", "q_a_comment": "Q.A. Comment", "stock": "Stock (on save)", "ed_ev": "ED Approval",
          "ed_ev_comm": "ED Comment", "md_ev": "MD Approval", "md_ev_comm": "MD Comment", "req_type": "Req. Type",
          "reg_date": "Requisition Date", "remarks": "Remarks", "uses_per": "Uses %", "pur_qnty": "Purchase Qty"}


def _strip(seq, names):
    return [x for x in seq if (x[0] if isinstance(x, (tuple, list)) else x) not in names]


def _header(s, cfg):
    rm = set(cfg.get("remove", []))
    s.fields = [f for f in s.fields if f not in rm]
    s.required = [f for f in s.required if f not in rm]
    s.display = [f for f in s.display if f not in rm]
    s.lov = {k: v for k, v in (s.lov or {}).items() if k not in rm}
    s.choices = {k: v for k, v in (s.choices or {}).items() if k not in rm}
    s.calc = {k: v for k, v in (s.calc or {}).items() if not any(f"'{f}'" in v[1] for f in rm)}
    if s.layout:
        for sec in s.layout:
            sec["fields"] = _strip(sec["fields"], rm)
        s.layout = [sec for sec in s.layout if sec["fields"]]
    new = [f for f in cfg.get("add", []) + cfg.get("display", []) if f not in s.fields]
    s.fields = s.fields + new
    s.display = s.display + [f for f in cfg.get("display", []) if f not in s.display]
    s.labels = {**{f: LABELS.get(f, f.replace("_", " ").title()) for f in new}, **s.labels}
    if s.layout and new:
        s.layout[-1]["fields"] = list(s.layout[-1]["fields"]) + [(f, 4) for f in new]


def _lines(c, cfg):
    rm = set(cfg.get("remove", []))
    c.fields = [f for f in c.fields if f not in rm]
    c.required = [f for f in c.required if f not in rm]
    c.totals = [f for f in c.totals if f not in rm]
    c.lov = {k: v for k, v in (c.lov or {}).items() if k not in rm}
    c.calc = {k: v for k, v in (c.calc or {}).items() if not any(f"'{f}'" in v[1] for f in rm)}
    c.choices = {k: v for k, v in (c.choices or {}).items() if k not in rm}
    c.totals = [t for t in c.totals if t in c.fields or t in c.calc]
    c.hide = list(c.hide) + [f for f in cfg.get("hide", []) if f in c.fields]
    new = [f for f in cfg.get("add", []) + cfg.get("display", []) if f not in c.fields]
    if cfg.get("stock") and "stock" not in c.fields:
        new.append("stock")
        c.store = {**c.store, "stock": lambda r: ys_stock(r.prod_count_count_id) if r.prod_count_count_id else None}
    c.fields = c.fields + new
    c.display = list(c.display) + [f for f in cfg.get("display", []) + (["stock"] if cfg.get("stock") else [])
                                   if f not in c.display]
    c.labels = {**c.labels, **{f: LABELS.get(f, f.replace("_", " ").title()) for f in new}}


for _key, _cfg in LAYOUT.items():
    _s = S.get(_key)
    if _s is None:
        continue
    if "header" in _cfg:
        _header(_s, _cfg["header"])
    for _c in _s.children or []:
        if _c.prefix in _cfg:
            _lines(_c, _cfg[_c.prefix])


# ---------------------------------------------------------------------- values Oracle fills in on hidden items
def _copy_header(model, src, dst):
    """'Copy value from item' RC_TRAN_MST.<src>: the line takes the header's value."""
    def fn(row):
        if getattr(row, dst) not in (None, ""):
            return getattr(row, dst)
        return model.objects.filter(tran_mst_id=row.tran_mst_id_id).values_list(src, flat=True).first() or ""
    return fn


for _key, _model in (("rc_receive", F.RcTranMst), ("rc_landed", F.RcLandedMst)):
    _c = S.get(_key).children[0]
    _c.store = {**_c.store, "lc_no_no": _copy_header(_model, "lc_no", "lc_no_no")}      # LC_NO_NO <- RC_TRAN_MST.LC_NO
_c = S.get("rc_issue").children[0]
_c.store = {**_c.store, "issue_unit_dtl": _copy_header(F.RcTranMst, "issue_unit", "issue_unit_dtl")}


def _planning_totals(obj, request, is_new):
    """SAVE_BTN of RCP_PLANING: TOTAL_QTY := SUM(QTY_MT); AVG_PRICE := SUM(TOTAL_AMNT) / SUM(TOT_LBS)."""
    lines = P.RcpPlaningDtl.objects.filter(tran_dtl_id=obj.tran_mst_id)
    mt = sum((dec(x.qty_mt) for x in lines), Decimal(0))
    lbs = sum((dec(x.tot_lbs) for x in lines), Decimal(0))
    amt = sum((dec(x.total_amnt) for x in lines), Decimal(0))
    P.RcpPlaningMst.objects.filter(pk=obj.pk).update(total_qty=mt, avg_price=(amt / lbs) if lbs else None)


_pl = S.get("pr_planning")
_prev = _pl.after_save
_pl.after_save = (lambda o, r, n: (_prev(o, r, n) if _prev else None, _planning_totals(o, r, n)))
