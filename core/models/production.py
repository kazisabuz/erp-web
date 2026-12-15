"""Generated from the Oracle SMS schema - module: production.

Field names = Oracle column names (lower case) so the data copy maps 1:1.
Every table gets an `id` primary key; Oracle natural keys are kept as unique columns."""
from django.db import models


class McBooking(models.Model):
    ORACLE_TABLE = "MC_BOOKING"
    count_code = models.CharField(max_length=20, blank=True, default="")
    stock = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    total_pi = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    total_lc = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    pmd = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    exis_mc = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    company = models.CharField(max_length=4, blank=True, default="")
    unit = models.CharField(max_length=2, blank=True, default="")
    skfl = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    remarks = models.CharField(max_length=5, blank=True, default="")
    lot_no = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        db_table = "mc_booking"
        verbose_name = "Mc Booking"


class McnBkMaster(models.Model):
    ORACLE_TABLE = "MCN_BK_MASTER"
    mc_bk_mst_id = models.BigIntegerField(null=True, blank=True)
    mcn_bk_date = models.DateField(null=True, blank=True)
    mc_bk_person = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "mcn_bk_master"
        verbose_name = "Mcn Bk Master"


class McnBkMst(models.Model):
    ORACLE_TABLE = "MCN_BK_MST"
    # Relation in data (not enforced in Oracle): MC_BK_MST_MST_ID -> MCN_BK_MASTER.MC_BK_MST_ID
    tran_mst_id = models.BigIntegerField(null=True, blank=True)
    buyer_code = models.CharField(max_length=6, blank=True, default="")
    mc_bk_mst_mst_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "mcn_bk_mst"
        verbose_name = "Mcn Bk Mst"


class McnBkDtl(models.Model):
    ORACLE_TABLE = "MCN_BK_DTL"
    # Relation in data (not enforced in Oracle): TRAN_MST_MST_ID -> MCN_BK_MST.TRAN_MST_ID
    buyer_code = models.CharField(max_length=6, blank=True, default="")
    pi_no = models.CharField(max_length=100, blank=True, default="")
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    pi_mst_id = models.BigIntegerField(null=True, blank=True)
    pi_stat = models.CharField(max_length=20, blank=True, default="")
    pi_st = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        db_table = "mcn_bk_dtl"
        verbose_name = "Mcn Bk Dtl"


class McnBkDtlDtl(models.Model):
    ORACLE_TABLE = "MCN_BK_DTL_DTL"
    # Relation in data (not enforced in Oracle): PI_MST_MST_ID -> MCN_BK_DTL.PI_MST_ID
    mcn_bk_dtl_id = models.BigIntegerField(null=True, blank=True)
    pi_no = models.CharField(max_length=100, blank=True, default="")
    count_code = models.CharField(max_length=6, blank=True, default="")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=6, blank=True, default="")
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    pi_mst_mst_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "mcn_bk_dtl_dtl"
        verbose_name = "Mcn Bk Dtl Dtl"


class CompDtl(models.Model):
    ORACLE_TABLE = "COMP_DTL"
    # Relation in data (not enforced in Oracle): MCN_BK_DTL__DTL_ID -> MCN_BK_DTL_DTL.MCN_BK_DTL_ID
    comp_dtl_id = models.BigIntegerField(null=True, blank=True)
    mcn_bk_dtl_dtl_id = models.BigIntegerField(null=True, blank=True, db_column="mcn_bk_dtl__dtl_id")
    comp = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "comp_dtl"
        verbose_name = "Comp Dtl"


class UnitDtl(models.Model):
    ORACLE_TABLE = "UNIT_DTL"
    # Relation in data (not enforced in Oracle): COMP_DTL_DTL_ID -> COMP_DTL.COMP_DTL_ID
    comp_dtl_dtl_id = models.BigIntegerField(null=True, blank=True)
    unit = models.CharField(max_length=20, blank=True, default="")
    lot_no = models.CharField(max_length=20, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "unit_dtl"
        verbose_name = "Unit Dtl"


class McnBkStat(models.Model):
    ORACLE_TABLE = "MCN_BK_STAT"
    comp = models.CharField(max_length=50, blank=True, default="")
    unit = models.CharField(max_length=10, blank=True, default="")
    lot = models.CharField(max_length=10, blank=True, default="")
    count_code = models.CharField(max_length=10, blank=True, default="")
    exit_mcn = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        db_table = "mcn_bk_stat"
        verbose_name = "Mcn Bk Stat"


class RevsMcnBkMaster(models.Model):
    ORACLE_TABLE = "REVS_MCN_BK_MASTER"
    mc_bk_mst_id = models.BigIntegerField(null=True, blank=True)
    mcn_bk_date = models.DateField(null=True, blank=True)
    mc_bk_person = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "revs_mcn_bk_master"
        verbose_name = "Revs Mcn Bk Master"


class RevsMcnBkMst(models.Model):
    ORACLE_TABLE = "REVS_MCN_BK_MST"
    # Relation in data (not enforced in Oracle): MC_BK_MST_MST_ID -> REVS_MCN_BK_MASTER.MC_BK_MST_ID
    tran_mst_id = models.BigIntegerField(null=True, blank=True)
    buyer_code = models.CharField(max_length=6, blank=True, default="")
    mc_bk_mst_mst_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "revs_mcn_bk_mst"
        verbose_name = "Revs Mcn Bk Mst"


class RevsMcnBkDtl(models.Model):
    ORACLE_TABLE = "REVS_MCN_BK_DTL"
    # Relation in data (not enforced in Oracle): TRAN_MST_MST_ID -> REVS_MCN_BK_MST.TRAN_MST_ID
    buyer_code = models.CharField(max_length=6, blank=True, default="")
    pi_no = models.CharField(max_length=100, blank=True, default="")
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    pi_mst_id = models.BigIntegerField(null=True, blank=True)
    pi_stat = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        db_table = "revs_mcn_bk_dtl"
        verbose_name = "Revs Mcn Bk Dtl"


class RevsMcnBkDtlDtl(models.Model):
    ORACLE_TABLE = "REVS_MCN_BK_DTL_DTL"
    # Relation in data (not enforced in Oracle): PI_MST_MST_ID -> REVS_MCN_BK_DTL.PI_MST_ID
    mcn_bk_dtl_id = models.BigIntegerField(null=True, blank=True)
    pi_no = models.CharField(max_length=100, blank=True, default="")
    count_code = models.CharField(max_length=6, blank=True, default="")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=6, blank=True, default="")
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    pi_mst_mst_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "revs_mcn_bk_dtl_dtl"
        verbose_name = "Revs Mcn Bk Dtl Dtl"


class RevsCompDtl(models.Model):
    ORACLE_TABLE = "REVS_COMP_DTL"
    # Relation in data (not enforced in Oracle): MCN_BK_DTL__DTL_ID -> REVS_MCN_BK_DTL_DTL.MCN_BK_DTL_ID
    comp_dtl_id = models.BigIntegerField(null=True, blank=True)
    mcn_bk_dtl_dtl_id = models.BigIntegerField(null=True, blank=True, db_column="mcn_bk_dtl__dtl_id")
    comp = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "revs_comp_dtl"
        verbose_name = "Revs Comp Dtl"


class RevsUnitDtl(models.Model):
    ORACLE_TABLE = "REVS_UNIT_DTL"
    # Relation in data (not enforced in Oracle): COMP_DTL_DTL_ID -> REVS_COMP_DTL.COMP_DTL_ID
    comp_dtl_dtl_id = models.BigIntegerField(null=True, blank=True)
    unit = models.CharField(max_length=20, blank=True, default="")
    lot_no = models.CharField(max_length=20, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "revs_unit_dtl"
        verbose_name = "Revs Unit Dtl"


class SkflReqMast(models.Model):
    ORACLE_TABLE = "SKFL_REQ_MAST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    req_no = models.CharField(max_length=30, blank=True, default="")
    count_code = models.CharField(max_length=6, blank=True, default="")
    req_qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    composition = models.CharField(max_length=200, blank=True, default="")
    unit_price = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    currenc = models.CharField(max_length=30, blank=True, default="")
    mcn_stat = models.CharField(max_length=10, blank=True, default="")
    req_stat = models.CharField(max_length=20, blank=True, default="")
    rev_stat = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        db_table = "skfl_req_mast"
        verbose_name = "Skfl Req Mast"

    def __str__(self):
        return str(self.tran_mst_id)


class SkflMcnBkMst(models.Model):
    ORACLE_TABLE = "SKFL_MCN_BK_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    req_person = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "skfl_mcn_bk_mst"
        verbose_name = "Skfl Mcn Bk Mst"

    def __str__(self):
        return str(self.tran_mst_id)


class SkflReqCountDtl(models.Model):
    ORACLE_TABLE = "SKFL_REQ_COUNT_DTL"
    count_mst_id = models.BigIntegerField(unique=True)
    booking = models.ForeignKey("SkflMcnBkMst", to_field="tran_mst_id", db_column="tran_mst_mst_id", on_delete=models.CASCADE)
    count_code = models.CharField(max_length=6, blank=True, default="")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=6, blank=True, default="")
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    mcn_stat = models.CharField(max_length=10, blank=True, default="")
    req_no = models.CharField(max_length=30, blank=True, default="")
    stat = models.CharField(max_length=30, blank=True, default="")

    class Meta:
        db_table = "skfl_req_count_dtl"
        verbose_name = "Skfl Req Count Dtl"

    def __str__(self):
        return str(self.count_mst_id)


class SkflCompDtl(models.Model):
    ORACLE_TABLE = "SKFL_COMP_DTL"
    comp_mst_id = models.BigIntegerField(unique=True)
    req_count = models.ForeignKey("SkflReqCountDtl", to_field="count_mst_id", db_column="count_mst_mst_id", on_delete=models.CASCADE)
    comp = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "skfl_comp_dtl"
        verbose_name = "Skfl Comp Dtl"

    def __str__(self):
        return str(self.comp_mst_id)


class SkflUnitDtl(models.Model):
    ORACLE_TABLE = "SKFL_UNIT_DTL"
    comp = models.ForeignKey("SkflCompDtl", to_field="comp_mst_id", db_column="comp_mst_mst_id", on_delete=models.CASCADE)
    unit = models.CharField(max_length=20, blank=True, default="")
    lot_no = models.CharField(max_length=20, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "skfl_unit_dtl"
        verbose_name = "Skfl Unit Dtl"


class RvSkflMcnBkMst(models.Model):
    ORACLE_TABLE = "RV_SKFL_MCN_BK_MST"
    tran_mst_id = models.BigIntegerField(null=True, blank=True)
    tran_date = models.DateField(null=True, blank=True)
    req_person = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "rv_skfl_mcn_bk_mst"
        verbose_name = "Rv Skfl Mcn Bk Mst"


class RvSkflReqCountDtl(models.Model):
    ORACLE_TABLE = "RV_SKFL_REQ_COUNT_DTL"
    # Relation in data (not enforced in Oracle): TRAN_MST_MST_ID -> RV_SKFL_MCN_BK_MST.TRAN_MST_ID
    count_mst_id = models.BigIntegerField(null=True, blank=True)
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    count_code = models.CharField(max_length=6, blank=True, default="")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=6, blank=True, default="")
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    mcn_stat = models.CharField(max_length=10, blank=True, default="")
    req_no = models.CharField(max_length=30, blank=True, default="")
    stat = models.CharField(max_length=30, blank=True, default="")

    class Meta:
        db_table = "rv_skfl_req_count_dtl"
        verbose_name = "Rv Skfl Req Count Dtl"


class RvSkflCompDtl(models.Model):
    ORACLE_TABLE = "RV_SKFL_COMP_DTL"
    # Relation in data (not enforced in Oracle): COUNT_MST_MST_ID -> RV_SKFL_REQ_COUNT_DTL.COUNT_MST_ID
    comp_mst_id = models.BigIntegerField(null=True, blank=True)
    count_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    comp = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "rv_skfl_comp_dtl"
        verbose_name = "Rv Skfl Comp Dtl"


class RvSkflUnitDtl(models.Model):
    ORACLE_TABLE = "RV_SKFL_UNIT_DTL"
    # Relation in data (not enforced in Oracle): COMP_MST_MST_ID -> RV_SKFL_COMP_DTL.COMP_MST_ID
    comp_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    unit = models.CharField(max_length=20, blank=True, default="")
    lot_no = models.CharField(max_length=20, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "rv_skfl_unit_dtl"
        verbose_name = "Rv Skfl Unit Dtl"


class McnProd(models.Model):
    ORACLE_TABLE = "MCN_PROD"
    comp_id = models.BigIntegerField(unique=True)
    count_code = models.CharField(max_length=6, blank=True, default="")
    comp_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "mcn_prod"
        verbose_name = "Mcn Prod"

    def __str__(self):
        return str(self.comp_id)


class UnitProd(models.Model):
    ORACLE_TABLE = "UNIT_PROD"
    mcn_prod = models.ForeignKey("McnProd", to_field="comp_id", db_column="comp_comp_id", on_delete=models.CASCADE)
    unit = models.CharField(max_length=20, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "unit_prod"
        verbose_name = "Unit Prod"


class CompTargt(models.Model):
    ORACLE_TABLE = "COMP_TARGT"
    comp = models.CharField(max_length=100, blank=True, default="")
    unit = models.CharField(max_length=10, blank=True, default="")
    targt_value = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "comp_targt"
        verbose_name = "Comp Targt"


class CountStockMst(models.Model):
    ORACLE_TABLE = "COUNT_STOCK_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    comp = models.CharField(max_length=20, blank=True, default="")
    unit = models.CharField(max_length=10, blank=True, default="")
    prod_type = models.CharField(max_length=120, blank=True, default="")
    qa = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "count_stock_mst"
        verbose_name = "Count Stock Mst"

    def __str__(self):
        return str(self.tran_mst_id)


class CountStockDtl(models.Model):
    ORACLE_TABLE = "COUNT_STOCK_DTL"
    stock = models.ForeignKey("CountStockMst", to_field="tran_mst_id", db_column="tran_mst_mst_id", on_delete=models.CASCADE)
    count_code = models.CharField(max_length=6, blank=True, default="")
    ope_num = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    ope_ret = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    rcv_num = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    rcv_ret = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    del_num = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    del_ret = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    clos_num = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    clos_ret = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    lot_no = models.CharField(max_length=10, blank=True, default="")
    ref_per = models.CharField(max_length=10, blank=True, default="")
    q_a = models.CharField(max_length=30, blank=True, default="")
    remarks = models.CharField(max_length=200, blank=True, default="")
    ratio = models.CharField(max_length=20, blank=True, default="")
    rc_date = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "count_stock_dtl"
        verbose_name = "Count Stock Dtl"


class PerDayProdMst(models.Model):
    ORACLE_TABLE = "PER_DAY_PROD_MST"
    tran_mst_id = models.BigIntegerField(null=True, blank=True)
    company = models.CharField(max_length=20, blank=True, default="")
    unit = models.CharField(max_length=10, blank=True, default="")
    emp_name = models.CharField(max_length=150, blank=True, default="")
    tran_date = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "per_day_prod_mst"
        verbose_name = "Per Day Prod Mst"


class PerDayProdDtl(models.Model):
    ORACLE_TABLE = "PER_DAY_PROD_DTL"
    # Relation in data (not enforced in Oracle): TRAN_MST_MST_ID -> PER_DAY_PROD_MST.TRAN_MST_ID
    group_code = models.IntegerField(null=True, blank=True)
    prod_qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "per_day_prod_dtl"
        verbose_name = "Per Day Prod Dtl"


class OrderCollecMst(models.Model):
    ORACLE_TABLE = "ORDER_COLLEC_MST"
    tran_mst_id = models.BigIntegerField(null=True, blank=True)
    ord_c_date = models.DateField(null=True, blank=True)
    prod_per_day = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "order_collec_mst"
        verbose_name = "Order Collec Mst"


class OrderCollecDtl(models.Model):
    ORACLE_TABLE = "ORDER_COLLEC_DTL"
    # Relation in data (not enforced in Oracle): TRAN_MST_MST_ID -> ORDER_COLLEC_MST.TRAN_MST_ID
    tran_mst_mst_id = models.BigIntegerField(null=True, blank=True)
    count_code = models.BigIntegerField(null=True, blank=True)
    all_stock = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    col_stock = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    wh_stock = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    all_outst = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    col_outst = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    wh_outst = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    st_aft_d_all = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    st_aft_d_col = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    st_aft_d_wh = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    pi_await_all = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    pi_await_col = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    pi_await_wh = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "order_collec_dtl"
        verbose_name = "Order Collec Dtl"


class OrdCollStat(models.Model):
    ORACLE_TABLE = "ORD_COLL_STAT"
    pdate = models.DateField(null=True, blank=True)
    state = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        db_table = "ord_coll_stat"
        verbose_name = "Ord Coll Stat"


class OutOpBal(models.Model):
    ORACLE_TABLE = "OUT_OP_BAL"
    count_code = models.CharField(max_length=20, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "out_op_bal"
        verbose_name = "Out Op Bal"


class PiProdMst(models.Model):
    ORACLE_TABLE = "PI_PROD_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    emp_code = models.CharField(max_length=6, blank=True, default="")

    class Meta:
        db_table = "pi_prod_mst"
        verbose_name = "Pi Prod Mst"

    def __str__(self):
        return str(self.tran_mst_id)


class PiProdDtl(models.Model):
    ORACLE_TABLE = "PI_PROD_DTL"
    pi_prod = models.ForeignKey("PiProdMst", to_field="tran_mst_id", db_column="tran_mst_mst_id", on_delete=models.CASCADE)
    pi_number = models.CharField(max_length=30, blank=True, default="")

    class Meta:
        db_table = "pi_prod_dtl"
        verbose_name = "Pi Prod Dtl"
