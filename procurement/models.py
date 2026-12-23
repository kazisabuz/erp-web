"""Procurement tables (Oracle SMS procurement module).
No DDL backup existed: the structure was rebuilt from the Oracle Forms (block items with their data type
and length) and the SQL in the form triggers and reports (tools/infer_tables.py).
Detail tables keep the Oracle link columns: PR_REG_DTL.REG_DTL_ID / WORK_OREDER_COND.REG_DTL_ID ->
PR_REP_MST.REG_MST_ID, RCP_PLANING_DTL.TRAN_DTL_ID -> RCP_PLANING_MST.TRAN_MST_ID.
"""
from django.db import models

# Master tables live in masterdata/models.py (one place for all master data); imported here so
# existing code that uses core.models.X / factory.models.X keeps working.
from masterdata.models import (  # noqa: E402,F401
    Bank,
    Buyer,
    CondEntry,
    CottonGroup,
    Count,
    Party,
    SuppCatagory,
    Supplier,
    YarnCount,
)


# ====================================================================================================
# Procurement
# ====================================================================================================

class PrRepMst(models.Model):
    ORACLE_TABLE = "PR_REP_MST"
    reg_mst_id = models.BigIntegerField(unique=True)
    reg_no = models.CharField(max_length=200, blank=True, default="")
    reg_date = models.DateField(null=True, blank=True)
    reg_dept = models.CharField(max_length=50, blank=True, default="")
    req_person = models.CharField(max_length=50, blank=True, default="")
    remarks = models.CharField(max_length=200, blank=True, default="")
    store_mgr = models.CharField(max_length=100, blank=True, default="")
    ed_ev = models.CharField(max_length=100, blank=True, default="")
    md_ev = models.CharField(max_length=100, blank=True, default="")
    store_mgr_comm = models.CharField(max_length=100, blank=True, default="")
    ed_ev_comm = models.CharField(max_length=100, blank=True, default="")
    md_ev_comm = models.CharField(max_length=100, blank=True, default="")
    req_type = models.CharField(max_length=20, blank=True, default="")
    sypplyer_code = models.BigIntegerField(null=True, blank=True)
    sypplyer_name = models.CharField(max_length=300, blank=True, default="")
    work_or_date = models.DateField(null=True, blank=True)
    ed_date = models.DateField(null=True, blank=True)
    lc_send = models.DateField(null=True, blank=True)
    pi_number = models.CharField(max_length=50, blank=True, default="")
    pi_date = models.DateField(null=True, blank=True)
    nego_status = models.CharField(max_length=10, blank=True, default="")
    lc_number = models.CharField(max_length=30, blank=True, default="")
    lc_date = models.DateField(null=True, blank=True)
    bank_code = models.CharField(max_length=10, blank=True, default="")
    shipment_date = models.DateField(null=True, blank=True)
    shipped_on = models.DateField(null=True, blank=True)
    lc_value = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    arrive_date = models.DateField(null=True, blank=True)
    file_no = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    eta_ship_date = models.DateField(null=True, blank=True)
    eta_lc_date = models.DateField(null=True, blank=True)
    comments = models.CharField(max_length=100, blank=True, default="")
    tran_type = models.CharField(max_length=10, blank=True, default="")
    bank_name = models.CharField(max_length=200, blank=True, default="")
    pay_date = models.DateField(null=True, blank=True)
    sen_peding = models.CharField(max_length=100, blank=True, default="")
    claim_status = models.CharField(max_length=200, blank=True, default="")
    pur_date = models.DateField(null=True, blank=True)
    ord_no = models.CharField(max_length=100, blank=True, default="")
    subject = models.CharField(max_length=200, blank=True, default="")
    discount = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    total_disct = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    grand_total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    attention = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "pr_rep_mst"
        verbose_name = "Pr Rep Mst"


class PrRegDtl(models.Model):
    ORACLE_TABLE = "PR_REG_DTL"
    reg_dtl_id = models.BigIntegerField(null=True, blank=True)
    group_group_id = models.BigIntegerField(null=True, blank=True)
    group_name = models.CharField(max_length=50, blank=True, default="")
    item_item_id = models.BigIntegerField(null=True, blank=True)
    item_name = models.CharField(max_length=200, blank=True, default="")
    item_dtl = models.CharField(max_length=300, blank=True, default="")
    mt_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    pur_qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    lbs_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    unit = models.CharField(max_length=20, blank=True, default="")
    unit_price = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    gr_total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    status = models.CharField(max_length=4, blank=True, default="")
    brand_name = models.CharField(max_length=500, blank=True, default="")
    cut_orijin = models.CharField(max_length=500, blank=True, default="")
    sub_total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    stock = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    item_n = models.CharField(max_length=100, blank=True, default="")
    unit_id = models.BigIntegerField(null=True, blank=True)
    req_date = models.DateField(null=True, blank=True)
    sl_no = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "pr_reg_dtl"
        verbose_name = "Pr Reg Dtl"


class WorkOrederCond(models.Model):
    ORACLE_TABLE = "WORK_OREDER_COND"
    reg_dtl_id = models.BigIntegerField(null=True, blank=True)
    sl_no = models.BigIntegerField(null=True, blank=True)
    conditoin = models.CharField(max_length=500, blank=True, default="")
    cond_state = models.CharField(max_length=2, blank=True, default="")

    class Meta:
        db_table = "work_oreder_cond"
        verbose_name = "Work Oreder Cond"


class RcpPlaningMst(models.Model):
    ORACLE_TABLE = "RCP_PLANING_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    rcp_id = models.BigIntegerField(null=True, blank=True)
    tran_date = models.DateField(null=True, blank=True)
    wast_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    dayin_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    remarks = models.CharField(max_length=500, blank=True, default="")
    total_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    from_date = models.DateField(null=True, blank=True)
    to_date = models.DateField(null=True, blank=True)
    avg_price = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "rcp_planing_mst"
        verbose_name = "Rcp Planing Mst"


class RcpPlaningDtl(models.Model):
    ORACLE_TABLE = "RCP_PLANING_DTL"
    tran_dtl_id = models.BigIntegerField(null=True, blank=True)
    group_code = models.BigIntegerField(null=True, blank=True)
    group_name = models.CharField(max_length=200, blank=True, default="")
    item_id = models.BigIntegerField(null=True, blank=True)
    item_name = models.CharField(max_length=200, blank=True, default="")
    supp_id = models.BigIntegerField(null=True, blank=True)
    lc_number = models.CharField(max_length=200, blank=True, default="")
    supp_name = models.CharField(max_length=200, blank=True, default="")
    qty_mt = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    color_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    uses_per = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    price = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    sum_mt_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    tot_lbs = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    total_amnt = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "rcp_planing_dtl"
        verbose_name = "Rcp Planing Dtl"


class SuppBill(models.Model):
    ORACLE_TABLE = "SUPP_BILL"
    tran_date = models.DateField(null=True, blank=True)
    bill_id = models.CharField(max_length=200, blank=True, default="")
    sub_date = models.DateField(null=True, blank=True)
    bill_amnt = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    supp_id = models.BigIntegerField(null=True, blank=True)
    supp_name = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "supp_bill"
        verbose_name = "Supp Bill"


# audit columns (created_on, created_by, ip_address) on every model above - see core/audit.py
from core.audit import add_audit_fields  # noqa: E402
add_audit_fields(__name__)
