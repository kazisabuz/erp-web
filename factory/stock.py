"""Stock balances of the factory stores, as the Oracle forms worked them out before an issue or sale.

Raw cotton  - KEY-NEXT-ITEM (RC_TRAN_DTL.STAPLE_LENGTH) of issu/sales_info_store:
              receive (RC: PH_BALES/PH_LBS, R_RC and WG: BALES/LVS) - issue (IS) - sale (SL)
Waste cotton - WST_CL: (RC + PH [+ WG]) - (SL + IS) on QNTY
Yarn        - YS_STOCK_VIEW: PROD_COUNT.LBS_OP_BAL + RCV + RT - SALE on LBS_QTY
Spare parts - STOCK_VIEW: OPBAL + PURCHASE + RETURN - ISSUE on ACTUAL_RECV_QTY
"""
from decimal import Decimal

from django.db.models import Sum

from . import models as F

Z = Decimal(0)


def _sum(qs, field):
    return qs.aggregate(s=Sum(field))["s"] or Z


# --------------------------------------------------------------------------- raw cotton

def rc_stock(item, lot, godown=None, exclude_mst=None):
    """(bales, lbs) of a cotton item / lot (optionally in one godown)."""
    def mst(*types):
        q = F.RcTranMst.objects.filter(tran_type__in=types)
        if godown not in (None, ""):
            q = q.filter(godown_id=godown)
        if exclude_mst is not None:
            q = q.exclude(tran_mst_id=exclude_mst)
        return q.values("tran_mst_id")

    rows = F.RcTranDtl.objects.filter(item_id_id=item)
    if lot not in (None, ""):
        rows = rows.filter(lot_no=lot)

    def part(types, field):
        return _sum(rows.filter(tran_mst_id_id__in=mst(*types)), field)

    bales = part(["RC"], "ph_bales") + part(["R_RC", "WG"], "bales") - part(["IS", "SL"], "bales")
    lbs = (part(["RC"], "ph_lbs") + part(["R_RC", "WG"], "lvs")
           - part(["IS", "SL"], "lvs") - part(["SL"], "ph_lbs"))
    return bales, lbs


# --------------------------------------------------------------------------- waste cotton

def wc_stock(item, exclude_mst=None):
    def part(types):
        m = F.WcTranMst.objects.filter(tran_type__in=types)
        if exclude_mst is not None:
            m = m.exclude(tran_mst_id=exclude_mst)
        return _sum(F.WcTranDtl.objects.filter(wc_item_id_id=item, tran_mst_id_id__in=m.values("tran_mst_id")), "qnty")
    return part(["RC", "PH", "WG"]) - part(["SL", "IS"])


# --------------------------------------------------------------------------- yarn store

def ys_stock(count, exclude_mst=None):
    """Lbs in stock of a count (YS_STOCK_VIEW)."""
    op = F.ProdCount.objects.filter(prod_count_id=count).values_list("lbs_op_bal", flat=True).first() or Z

    def part(types):
        m = F.YsTranMst.objects.filter(tran_type__in=types)
        if exclude_mst is not None:
            m = m.exclude(ys_tran_mst_id=exclude_mst)
        return _sum(F.YsTranDtl.objects.filter(prod_count_count_id=count,
                                               ys_tran_mst_mst_id__in=m.values("ys_tran_mst_id")), "lbs_qty")
    return op + part(["RCV", "RT"]) - part(["SALE"])


# --------------------------------------------------------------------------- spare parts

def sp_stock(item, exclude_mst=None):
    """STOCK_VIEW.BALANCE of an item."""
    def part(types):
        m = F.StTranMst.objects.filter(tran_type__in=types)
        if exclude_mst is not None:
            m = m.exclude(st_tran_mst_id=exclude_mst)
        return _sum(F.StTranDtl.objects.filter(item_item_id=item, tran_mst_mst_id__in=m.values("st_tran_mst_id")),
                    "actual_recv_qty")
    return part(["OPBAL", "PURCHASE", "RETURN"]) - part(["ISSUE"])
