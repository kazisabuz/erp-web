"""Factory module tables (Oracle S_ERP: raw cotton, waste cotton, yarn store, production, spare parts).
Generated from the Oracle DDL - one model per table, same table and column names.
"""
from django.db import models

# Master tables live in masterdata/models.py (one place for all master data); imported here so
# existing code that uses core.models.X / factory.models.X keeps working.
from masterdata.models import (  # noqa: E402,F401
    Bank,
    Buyer,
    CottonGroup,
    Count,
    Dept,
    Designation,
    FacLocation,
    FacParty,
    FacShift,
    Party,
    PayShift,
    ProdBr,
    RcCottonGp,
    RcGodownInfo,
    RcItemInfo,
    Section,
    ShiftIncharge,
    SpPartNo,
    StGroup,
    StGroupItem,
    StLocation,
    StLocationItem,
    StSupplier,
    StUnitConvert,
    Supplier,
    WcGroup,
    WcItem,
    YarnCount,
)


# ====================================================================================================
# Raw Cotton Store
# ====================================================================================================

class RcTranMst(models.Model):
    ORACLE_TABLE = "RC_TRAN_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    tran_type = models.CharField(max_length=5, blank=True, default="")
    supp_id_id = models.BigIntegerField(null=True, blank=True)
    party_id_id = models.BigIntegerField(null=True, blank=True)
    rcv_type = models.CharField(max_length=10, blank=True, default="")
    ph_no = models.CharField(max_length=10, blank=True, default="")
    d_o_no = models.CharField(max_length=12, blank=True, default="")
    emp_id = models.BigIntegerField(null=True, blank=True)
    dept_id = models.BigIntegerField(null=True, blank=True)
    memo_no = models.CharField(max_length=20, blank=True, default="")
    rt_no = models.CharField(max_length=10, blank=True, default="")
    ph_rt = models.CharField(max_length=30, blank=True, default="")
    del_emp_id = models.BigIntegerField(null=True, blank=True)
    get_pass_no = models.CharField(max_length=10, blank=True, default="")
    challan_no = models.CharField(max_length=10, blank=True, default="")
    lc_no = models.CharField(max_length=30, blank=True, default="")
    issue_unit = models.CharField(max_length=20, blank=True, default="")
    godown_id = models.BigIntegerField(null=True, blank=True)
    sr_no = models.CharField(max_length=120, blank=True, default="")
    rpk = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    buyer_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "rc_tran_mst"
        verbose_name = "Rc Tran Mst"


class RcTranDtl(models.Model):
    ORACLE_TABLE = "RC_TRAN_DTL"
    tran_mst_id_id = models.BigIntegerField(null=True, blank=True)
    item_id_id = models.BigIntegerField(null=True, blank=True)
    lot_no = models.CharField(max_length=10, blank=True, default="")
    bales = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    exss_decs = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    remarks = models.CharField(max_length=100, blank=True, default="")
    lvs = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    short = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    ph_bales = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    ph_lbs = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    ph_sr_no = models.CharField(max_length=10, blank=True, default="")
    tr = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    staple_length = models.CharField(max_length=12, blank=True, default="")
    q_a_comment = models.CharField(max_length=30, blank=True, default="")
    grade_no = models.CharField(max_length=12, blank=True, default="")
    lc_no_no = models.CharField(max_length=30, blank=True, default="")
    issue_unit_dtl = models.CharField(max_length=120, blank=True, default="")
    cotton_gp_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "rc_tran_dtl"
        verbose_name = "Rc Tran Dtl"


class RcLandedMst(models.Model):
    ORACLE_TABLE = "RC_LANDED_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    tran_type = models.CharField(max_length=5, blank=True, default="")
    supp_id_id = models.BigIntegerField(null=True, blank=True)
    party_id_id = models.BigIntegerField(null=True, blank=True)
    rcv_type = models.CharField(max_length=10, blank=True, default="")
    ph_no = models.CharField(max_length=10, blank=True, default="")
    d_o_no = models.CharField(max_length=12, blank=True, default="")
    emp_id = models.BigIntegerField(null=True, blank=True)
    dept_id = models.BigIntegerField(null=True, blank=True)
    memo_no = models.CharField(max_length=20, blank=True, default="")
    rt_no = models.CharField(max_length=10, blank=True, default="")
    ph_rt = models.CharField(max_length=30, blank=True, default="")
    del_emp_id = models.BigIntegerField(null=True, blank=True)
    get_pass_no = models.CharField(max_length=10, blank=True, default="")
    challan_no = models.CharField(max_length=10, blank=True, default="")
    lc_no = models.CharField(max_length=30, blank=True, default="")
    issue_unit = models.CharField(max_length=20, blank=True, default="")
    godown_id = models.BigIntegerField(null=True, blank=True)
    sr_no = models.CharField(max_length=120, blank=True, default="")
    rpk = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    buyer_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "rc_landed_mst"
        verbose_name = "Rc Landed Mst"


class RcLandedDtl(models.Model):
    ORACLE_TABLE = "RC_LANDED_DTL"
    tran_mst_id_id = models.BigIntegerField(null=True, blank=True)
    item_id_id = models.BigIntegerField(null=True, blank=True)
    lot_no = models.CharField(max_length=10, blank=True, default="")
    bales = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    exss_decs = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    remarks = models.CharField(max_length=100, blank=True, default="")
    lvs = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    short = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    ph_bales = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    ph_lbs = models.DecimalField(max_digits=15, decimal_places=2, null=True, blank=True)
    ph_sr_no = models.CharField(max_length=10, blank=True, default="")
    tr = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    staple_length = models.CharField(max_length=12, blank=True, default="")
    q_a_comment = models.CharField(max_length=30, blank=True, default="")
    grade_no = models.CharField(max_length=12, blank=True, default="")
    lc_no_no = models.CharField(max_length=30, blank=True, default="")
    issue_unit_dtl = models.CharField(max_length=120, blank=True, default="")
    cotton_gp_id = models.BigIntegerField(null=True, blank=True)
    avg_weight = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "rc_landed_dtl"
        verbose_name = "Rc Landed Dtl"


# ====================================================================================================
# Waste Cotton
# ====================================================================================================

class WcTranMst(models.Model):
    ORACLE_TABLE = "WC_TRAN_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    tran_type = models.CharField(max_length=5, blank=True, default="")
    do_no = models.CharField(max_length=15, blank=True, default="")
    ph_no = models.CharField(max_length=15, blank=True, default="")
    party_id_id = models.BigIntegerField(null=True, blank=True)
    remarks = models.CharField(max_length=100, blank=True, default="")
    supp_id = models.BigIntegerField(null=True, blank=True)
    purchase_by = models.BigIntegerField(null=True, blank=True)
    emp_id = models.BigIntegerField(null=True, blank=True)
    memo_no = models.CharField(max_length=15, blank=True, default="")
    gate_pass_no = models.CharField(max_length=10, blank=True, default="")
    challan_no = models.CharField(max_length=10, blank=True, default="")
    dept_id = models.CharField(max_length=10, blank=True, default="")
    rc_ph_no = models.BigIntegerField(null=True, blank=True)
    rt_no = models.CharField(max_length=10, blank=True, default="")
    ph_rt = models.CharField(max_length=10, blank=True, default="")
    truck_no = models.CharField(max_length=50, blank=True, default="")
    unit_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "wc_tran_mst"
        verbose_name = "Wc Tran Mst"


class WcTranDtl(models.Model):
    ORACLE_TABLE = "WC_TRAN_DTL"
    tran_mst_id_id = models.BigIntegerField(null=True, blank=True)
    wc_item_id_id = models.BigIntegerField(null=True, blank=True)
    qnty = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    remarks = models.CharField(max_length=100, blank=True, default="")
    ph_no = models.CharField(max_length=10, blank=True, default="")
    lbs = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    bag = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    bales = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    wc_group_group_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "wc_tran_dtl"
        verbose_name = "Wc Tran Dtl"


class WcSign(models.Model):
    ORACLE_TABLE = "WC_SIGN"
    sign1 = models.CharField(max_length=100, blank=True, default="")
    sign2 = models.CharField(max_length=100, blank=True, default="")
    sign3 = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "wc_sign"
        verbose_name = "Wc Sign"


class WcDropDust(models.Model):
    ORACLE_TABLE = "WC_DROP_DUST"
    drop_item_id = models.BigIntegerField(null=True, blank=True)
    process = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    un_process = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    tran_date = models.DateField(null=True, blank=True)
    dust = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)

    class Meta:
        db_table = "wc_drop_dust"
        verbose_name = "Wc Drop Dust"


class WcDropDustDaily(models.Model):
    ORACLE_TABLE = "DROP_DUST"
    drop_dust_id = models.BigIntegerField(unique=True)
    dr_date = models.DateField(null=True, blank=True)
    delv_by_id = models.BigIntegerField(null=True, blank=True)
    bag = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    weight = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "drop_dust"
        verbose_name = "Drop Dust"


# ====================================================================================================
# Yarn Store
# ====================================================================================================

class YsTranMst(models.Model):
    ORACLE_TABLE = "YS_TRAN_MST"
    ys_tran_mst_id = models.BigIntegerField(unique=True)
    emp_emp_id = models.BigIntegerField(null=True, blank=True)
    do_no = models.CharField(max_length=20, blank=True, default="")
    ch_no = models.BigIntegerField(null=True, blank=True)
    gp_no = models.BigIntegerField(null=True, blank=True)
    rt_no = models.BigIntegerField(null=True, blank=True)
    mr_no = models.BigIntegerField(null=True, blank=True)
    party_party_id = models.BigIntegerField(null=True, blank=True)
    tran_date = models.DateField(null=True, blank=True)
    tran_type = models.CharField(max_length=50, blank=True, default="")
    remark = models.CharField(max_length=150, blank=True, default="")
    r_type = models.CharField(max_length=20, blank=True, default="")
    pi_no = models.CharField(max_length=100, blank=True, default="")
    lc_no = models.CharField(max_length=20, blank=True, default="")
    party_name = models.CharField(max_length=200, blank=True, default="")
    address = models.CharField(max_length=200, blank=True, default="")
    party_type = models.CharField(max_length=20, blank=True, default="")
    dept_name = models.CharField(max_length=50, blank=True, default="")
    del_place = models.CharField(max_length=120, blank=True, default="")
    lc_date = models.DateField(null=True, blank=True)
    do_date = models.DateField(null=True, blank=True)
    imo = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        db_table = "ys_tran_mst"
        verbose_name = "Ys Tran Mst"


class YsTranDtl(models.Model):
    ORACLE_TABLE = "YS_TRAN_DTL"
    ys_tran_dtl_id = models.BigIntegerField(null=True, blank=True)
    ys_tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    prod_count_count_id = models.BigIntegerField(null=True, blank=True)
    pkt_qty = models.BigIntegerField(null=True, blank=True)
    lbs_qty = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)
    rate = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)
    kg_qty = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)
    stock = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    rp_pkt = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    rep_lbs = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    rep_kg = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    rep_tran = models.CharField(max_length=20, blank=True, default="")
    lot_no = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        db_table = "ys_tran_dtl"
        verbose_name = "Ys Tran Dtl"


class YarnSign(models.Model):
    ORACLE_TABLE = "YARN_SIGN"
    sign1 = models.CharField(max_length=100, blank=True, default="")
    sign2 = models.CharField(max_length=100, blank=True, default="")
    sign3 = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "yarn_sign"
        verbose_name = "Yarn Sign"


class ByerInfo(models.Model):
    ORACLE_TABLE = "BYER_INFO"
    byer_code = models.IntegerField(unique=True)
    byer_name = models.CharField(max_length=50, blank=True, default="")
    byer_address = models.CharField(max_length=100, blank=True, default="")
    type = models.CharField(max_length=10, blank=True, default="")
    user_id = models.CharField(max_length=25, blank=True, default="")
    action_dt = models.DateField(null=True, blank=True)
    byer_bank_name = models.CharField(max_length=50, blank=True, default="")
    byer_bank_address = models.CharField(max_length=100, blank=True, default="")
    byer_short_name = models.CharField(max_length=10, blank=True, default="")
    delivery_site = models.CharField(max_length=20, blank=True, default="")
    delivery_site_address = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "byer_info"
        verbose_name = "Byer Info"


# ====================================================================================================
# Production
# ====================================================================================================

class ProdMst(models.Model):
    ORACLE_TABLE = "PROD_MST"
    prod_mst_id = models.BigIntegerField(unique=True)
    prod_date = models.DateField(null=True, blank=True)
    prod_type = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "prod_mst"
        verbose_name = "Prod Mst"


class ProdDtl(models.Model):
    ORACLE_TABLE = "PROD_DTL"
    prod_dtl_id = models.BigIntegerField(unique=True)
    prod_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    prod_qty = models.DecimalField(max_digits=12, decimal_places=4, null=True, blank=True)
    prod_count = models.CharField(max_length=50, blank=True, default="")
    prod_pkt = models.BigIntegerField(null=True, blank=True)
    prod_count_id = models.BigIntegerField(null=True, blank=True)
    prod_qty_kg = models.DecimalField(max_digits=12, decimal_places=4, null=True, blank=True)

    class Meta:
        db_table = "prod_dtl"
        verbose_name = "Prod Dtl"


class ProdBrMst(models.Model):
    ORACLE_TABLE = "PROD_BR_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    shift_id_id = models.BigIntegerField(null=True, blank=True)
    prod_dept = models.CharField(max_length=30, blank=True, default="")
    prod_type = models.CharField(max_length=30, blank=True, default="")

    class Meta:
        db_table = "prod_br_mst"
        verbose_name = "Prod Br Mst"


class ProdBrDtl(models.Model):
    ORACLE_TABLE = "PROD_BR_DTL"
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    pur_code_code = models.BigIntegerField(null=True, blank=True)
    amount = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "prod_br_dtl"
        verbose_name = "Prod Br Dtl"


class TranMstRing(models.Model):
    ORACLE_TABLE = "TRAN_MST_RING"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    shift_id_id = models.BigIntegerField(null=True, blank=True)
    run_shift_name = models.CharField(max_length=50, blank=True, default="")
    name = models.CharField(max_length=120, blank=True, default="")
    run_pr_min = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    tpi = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    prod_type = models.CharField(max_length=30, blank=True, default="")

    class Meta:
        db_table = "tran_mst_ring"
        verbose_name = "Tran Mst Ring"


class TranDtlRing(models.Model):
    ORACLE_TABLE = "TRAN_DTL_RING"
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    count_id_id = models.BigIntegerField(null=True, blank=True)
    mc_qty = models.BigIntegerField(null=True, blank=True)
    r_spl_qty = models.BigIntegerField(null=True, blank=True)
    idl_spl_qty = models.BigIntegerField(null=True, blank=True)
    prod_kg = models.BigIntegerField(null=True, blank=True)
    sum_prod_kg = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "tran_dtl_ring"
        verbose_name = "Tran Dtl Ring"


class TranMstCone(models.Model):
    ORACLE_TABLE = "TRAN_MST_CONE"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    shift_id_id = models.BigIntegerField(null=True, blank=True)
    run_shift = models.CharField(max_length=30, blank=True, default="")

    class Meta:
        db_table = "tran_mst_cone"
        verbose_name = "Tran Mst Cone"


class TranDtlCone(models.Model):
    ORACLE_TABLE = "TRAN_DTL_CONE"
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    count_id_id = models.BigIntegerField(null=True, blank=True)
    mc_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    r_spl_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    con_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    prod_lbs = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    sum_prod_lbs = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "tran_dtl_cone"
        verbose_name = "Tran Dtl Cone"


class TranMstRotton(models.Model):
    ORACLE_TABLE = "TRAN_MST_ROTTON"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    shift_id_id = models.BigIntegerField(null=True, blank=True)
    name = models.CharField(max_length=50, blank=True, default="")
    run_shift_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "tran_mst_rotton"
        verbose_name = "Tran Mst Rotton"


class TranDtlRotton(models.Model):
    ORACLE_TABLE = "TRAN_DTL_ROTTON"
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    count_id_id = models.BigIntegerField(null=True, blank=True)
    prod_kg = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "tran_dtl_rotton"
        verbose_name = "Tran Dtl Rotton"


# ====================================================================================================
# Spare Parts
# ====================================================================================================

class StReqMst(models.Model):
    ORACLE_TABLE = "ST_REQ_MST"
    st_req_mst_id = models.BigIntegerField(unique=True)
    req_date = models.DateField(null=True, blank=True)
    req_no = models.CharField(max_length=25, blank=True, default="")
    req_dept_id = models.BigIntegerField(null=True, blank=True)
    req_emp_id = models.BigIntegerField(null=True, blank=True)
    remarks = models.CharField(max_length=100, blank=True, default="")
    unit_name = models.CharField(max_length=120, blank=True, default="")
    using_unit_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "st_req_mst"
        verbose_name = "St Req Mst"


class StReqDtl(models.Model):
    ORACLE_TABLE = "ST_REQ_DTL"
    st_req_dtl_id = models.BigIntegerField(unique=True)
    req_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    group_group_id = models.BigIntegerField(null=True, blank=True)
    item_item_id = models.BigIntegerField(null=True, blank=True)
    req_qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    convert_unit_qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    unit_id = models.BigIntegerField(null=True, blank=True)
    part_no = models.CharField(max_length=50, blank=True, default="")
    unit_id_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "st_req_dtl"
        verbose_name = "St Req Dtl"


class StTranMst(models.Model):
    ORACLE_TABLE = "ST_TRAN_MST"
    st_tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    challan_no = models.CharField(max_length=25, blank=True, default="")
    mrr_no = models.CharField(max_length=25, blank=True, default="")
    recv_emp_emp_id = models.BigIntegerField(null=True, blank=True)
    issue_dept_id = models.BigIntegerField(null=True, blank=True)
    sr_no = models.CharField(max_length=25, blank=True, default="")
    tran_type = models.CharField(max_length=15, blank=True, default="")
    remarks = models.CharField(max_length=100, blank=True, default="")
    req_no = models.CharField(max_length=25, blank=True, default="")
    loc_id = models.BigIntegerField(null=True, blank=True)
    st_supplier_id = models.BigIntegerField(null=True, blank=True)
    return_no = models.CharField(max_length=25, blank=True, default="")
    using_unit_id_mst = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    name_unit = models.CharField(max_length=120, blank=True, default="")
    sr_no_sl = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "st_tran_mst"
        verbose_name = "St Tran Mst"


class StTranDtl(models.Model):
    ORACLE_TABLE = "ST_TRAN_DTL"
    st_tran_dtl_id = models.BigIntegerField(unique=True)
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    group_group_id = models.BigIntegerField(null=True, blank=True)
    item_item_id = models.BigIntegerField(null=True, blank=True)
    qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    rate = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    actual_recv_qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    convert_unit_qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    r_for = models.CharField(max_length=10, blank=True, default="")
    unit_id = models.BigIntegerField(null=True, blank=True)
    opbal = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    req_no_2 = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    using_unit_id_dtl = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "st_tran_dtl"
        verbose_name = "St Tran Dtl"


class SpGetMst(models.Model):
    ORACLE_TABLE = "SP_GET_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tr_date = models.DateField(null=True, blank=True)
    party = models.CharField(max_length=100, blank=True, default="")
    addr = models.CharField(max_length=200, blank=True, default="")
    remarks = models.CharField(max_length=200, blank=True, default="")
    do_no = models.CharField(max_length=200, blank=True, default="")
    get_pass_no = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    challan_no = models.CharField(max_length=20, blank=True, default="")
    get_way = models.CharField(max_length=20, blank=True, default="")
    rruck_no = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "sp_get_mst"
        verbose_name = "Sp Get Mst"


class SpGetDtl(models.Model):
    ORACLE_TABLE = "SP_GET_DTL"
    tran_mst_id_id = models.BigIntegerField(null=True, blank=True)
    item = models.CharField(max_length=100, blank=True, default="")
    unit = models.CharField(max_length=20, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "sp_get_dtl"
        verbose_name = "Sp Get Dtl"


# ====================================================================================================
# Shared
# ====================================================================================================


# audit columns (created_on, created_by, ip_address) on every model above - see core/audit.py
from core.audit import add_audit_fields  # noqa: E402
add_audit_fields(__name__)
