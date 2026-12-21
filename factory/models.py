"""Factory module tables (Oracle S_ERP: raw cotton, waste cotton, yarn store, production, spare parts).
Generated from the Oracle DDL - one model per table, same table and column names.
"""
from django.db import models


# ====================================================================================================
# Raw Cotton Store
# ====================================================================================================

class RcItemInfo(models.Model):
    ORACLE_TABLE = "RC_ITEM_INFO"
    item_id = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=100, blank=True, default="")
    unit = models.CharField(max_length=10, blank=True, default="")
    cotton_gp = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "rc_item_info"
        verbose_name = "Rc Item Info"


class RcCottonGp(models.Model):
    ORACLE_TABLE = "RC_COTTON_GP"
    cotton_mst_id = models.BigIntegerField(unique=True)
    cotton_group = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "rc_cotton_gp"
        verbose_name = "Rc Cotton Gp"


class RcSupplier(models.Model):
    ORACLE_TABLE = "RC_SUPPLIER"
    supp_id = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=100, blank=True, default="")
    addr = models.CharField(max_length=200, blank=True, default="")
    phone = models.CharField(max_length=50, blank=True, default="")
    e_mail = models.CharField(max_length=100, blank=True, default="")
    web_site = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "rc_supplier"
        verbose_name = "Rc Supplier"


class RcPartyInfo(models.Model):
    ORACLE_TABLE = "RC_PARTY_INFO"
    party_id = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=100, blank=True, default="")
    addr = models.CharField(max_length=200, blank=True, default="")
    phone = models.CharField(max_length=100, blank=True, default="")
    e_mail = models.CharField(max_length=100, blank=True, default="")
    website = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "rc_party_info"
        verbose_name = "Rc Party Info"


class RcBuyerInfo(models.Model):
    ORACLE_TABLE = "RC_BUYER_INFO"
    buyer_id = models.BigIntegerField(unique=True)
    buyer_name = models.CharField(max_length=120, blank=True, default="")
    address = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "rc_buyer_info"
        verbose_name = "Rc Buyer Info"


class RcGodownInfo(models.Model):
    ORACLE_TABLE = "RC_GODOWN_INFO"
    godown_id = models.BigIntegerField(unique=True)
    godown_name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "rc_godown_info"
        verbose_name = "Rc Godown Info"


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

class WcGroup(models.Model):
    ORACLE_TABLE = "WC_GROUP"
    wc_group_id = models.BigIntegerField(unique=True)
    wc_group_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "wc_group"
        verbose_name = "Wc Group"


class WcItem(models.Model):
    ORACLE_TABLE = "WC_ITEM"
    wc_item_id = models.BigIntegerField(unique=True)
    wc_item_name = models.CharField(max_length=200, blank=True, default="")
    unit = models.CharField(max_length=20, blank=True, default="")
    wc_group_group_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "wc_item"
        verbose_name = "Wc Item"


class WcSuppInfo(models.Model):
    ORACLE_TABLE = "WC_SUPP_INFO"
    supp_id = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=120, blank=True, default="")
    address = models.CharField(max_length=200, blank=True, default="")
    email = models.CharField(max_length=100, blank=True, default="")
    wibsite = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "wc_supp_info"
        verbose_name = "Wc Supp Info"


class WcParty(models.Model):
    ORACLE_TABLE = "WC_PARTY"
    wc_party_id = models.BigIntegerField(unique=True)
    party_name = models.CharField(max_length=100, blank=True, default="")
    addr = models.CharField(max_length=200, blank=True, default="")
    phone = models.CharField(max_length=10, blank=True, default="")
    e_mail = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "wc_party"
        verbose_name = "Wc Party"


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

class ProdCount(models.Model):
    ORACLE_TABLE = "PROD_COUNT"
    prod_count_id = models.BigIntegerField(unique=True)
    prod_count = models.CharField(max_length=100, blank=True, default="")
    prod_type = models.CharField(max_length=50, blank=True, default="")
    lbs_op_bal = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)
    pkt_op_bal = models.BigIntegerField(null=True, blank=True)
    kg_op_bal = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)
    prod_sub_type = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "prod_count"
        verbose_name = "Prod Count"


class YsParty(models.Model):
    ORACLE_TABLE = "YS_PARTY"
    party_id = models.BigIntegerField(unique=True)
    party_name = models.CharField(max_length=150, blank=True, default="")
    address = models.CharField(max_length=200, blank=True, default="")
    phone = models.CharField(max_length=50, blank=True, default="")
    fax = models.CharField(max_length=50, blank=True, default="")
    email = models.CharField(max_length=50, blank=True, default="")
    web = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "ys_party"
        verbose_name = "Ys Party"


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


class ProdBr(models.Model):
    ORACLE_TABLE = "PROD_BR"
    pur_code = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "prod_br"
        verbose_name = "Prod Br"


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


class FacShift(models.Model):
    ORACLE_TABLE = "SHIFT"
    shift_id = models.BigIntegerField(unique=True)
    shift_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "shift"
        verbose_name = "Shift"


class PayShift(models.Model):
    """PAY_SHIFT: the shift names the production reports print (A / B / C)."""
    ORACLE_TABLE = "PAY_SHIFT"
    shift_id = models.BigIntegerField(null=True, blank=True)
    shift_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "pay_shift"
        verbose_name = "Pay Shift"


class ShiftIncharge(models.Model):
    ORACLE_TABLE = "SHIFT_INCHARGE"
    name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "shift_incharge"
        verbose_name = "Shift Incharge"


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

class StGroup(models.Model):
    ORACLE_TABLE = "ST_GROUP"
    st_group_id = models.BigIntegerField(unique=True)
    group_name = models.CharField(max_length=50, blank=True, default="")
    group_code = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        db_table = "st_group"
        verbose_name = "St Group"


class StGroupItem(models.Model):
    ORACLE_TABLE = "ST_GROUP_ITEM"
    st_group_item_id = models.BigIntegerField(unique=True)
    group_group_id = models.BigIntegerField(null=True, blank=True)
    item_name = models.CharField(max_length=100, blank=True, default="")
    unit_name = models.CharField(max_length=50, blank=True, default="")
    rate = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    re_order_level = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    st_convert_convert_id = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    opbal = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    entry_date = models.DateField(null=True, blank=True)
    convert_unit_qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    item_code = models.CharField(max_length=25, blank=True, default="")
    part_number = models.CharField(max_length=120, blank=True, default="")
    location = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "st_group_item"
        verbose_name = "St Group Item"


class StUnitConvert(models.Model):
    ORACLE_TABLE = "ST_UNIT_CONVERT"
    st_unit_convert_id = models.BigIntegerField(unique=True)
    unit_name = models.CharField(max_length=50, blank=True, default="")
    convert_unit = models.CharField(max_length=50, blank=True, default="")
    convert_qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)

    class Meta:
        db_table = "st_unit_convert"
        verbose_name = "St Unit Convert"


class StLocation(models.Model):
    ORACLE_TABLE = "ST_LOCATION"
    st_location_id = models.BigIntegerField(unique=True)
    loc_name = models.CharField(max_length=50, blank=True, default="")
    address = models.CharField(max_length=100, blank=True, default="")
    floor_no = models.CharField(max_length=25, blank=True, default="")
    incharge_emp_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "st_location"
        verbose_name = "St Location"


class StLocationItem(models.Model):
    ORACLE_TABLE = "ST_LOCATION_ITEM"
    st_location_id = models.BigIntegerField(null=True, blank=True)
    loc_name = models.CharField(max_length=50, blank=True, default="")
    address = models.CharField(max_length=100, blank=True, default="")
    floor_no = models.CharField(max_length=25, blank=True, default="")
    incharge_emp_id = models.BigIntegerField(null=True, blank=True)
    item_code = models.CharField(max_length=30, blank=True, default="")
    st_group_group_id_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "st_location_item"
        verbose_name = "St Location Item"


class StSupplier(models.Model):
    ORACLE_TABLE = "ST_SUPPLIER"
    st_supplier_id = models.BigIntegerField(unique=True)
    supp_name = models.CharField(max_length=50, blank=True, default="")
    supp_address = models.CharField(max_length=100, blank=True, default="")
    supp_phone = models.CharField(max_length=25, blank=True, default="")
    supp_email = models.CharField(max_length=25, blank=True, default="")
    supp_web = models.CharField(max_length=25, blank=True, default="")

    class Meta:
        db_table = "st_supplier"
        verbose_name = "St Supplier"


class SpPartNo(models.Model):
    ORACLE_TABLE = "SP_PART_NO"
    part_id = models.BigIntegerField(null=True, blank=True)
    part_name = models.CharField(max_length=50, blank=True, default="")
    item_name = models.CharField(max_length=50, blank=True, default="")
    group_name = models.CharField(max_length=50, blank=True, default="")
    item_code = models.CharField(max_length=50, blank=True, default="")
    st_group_item_id_id2 = models.BigIntegerField(null=True, blank=True)
    group_group_id2 = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "sp_part_no"
        verbose_name = "Sp Part No"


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

class Dept(models.Model):
    ORACLE_TABLE = "DEPT"
    dept_id = models.BigIntegerField(unique=True)
    dept_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "dept"
        verbose_name = "Dept"


class Section(models.Model):
    ORACLE_TABLE = "SECTION"
    sec_id = models.BigIntegerField(unique=True)
    sec_name = models.CharField(max_length=50, blank=True, default="")
    dept_id_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "section"
        verbose_name = "Section"


class Designation(models.Model):
    ORACLE_TABLE = "DESIGNATION"
    desig_id = models.BigIntegerField(unique=True)
    desig_name = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "designation"
        verbose_name = "Designation"


class FacLocation(models.Model):
    ORACLE_TABLE = "LOCATION"
    loc_id = models.BigIntegerField(unique=True)
    loc_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "location"
        verbose_name = "Location"


class FacParty(models.Model):
    ORACLE_TABLE = "PARTY"
    party_id = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=120, blank=True, default="")
    email = models.CharField(max_length=100, blank=True, default="")
    addr = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "party"
        verbose_name = "Party"
