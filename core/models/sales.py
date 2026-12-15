"""Generated from the Oracle SMS schema - module: sales.

Field names = Oracle column names (lower case) so the data copy maps 1:1.
Every table gets an `id` primary key; Oracle natural keys are kept as unique columns."""
from django.db import models


class PiMaster(models.Model):
    ORACLE_TABLE = "PI_MASTER"
    pi_number = models.CharField(max_length=50, unique=True)
    pi_sr = models.BigIntegerField(null=True, blank=True)
    pi_date = models.DateField(null=True, blank=True)
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    validity_date = models.DateField(null=True, blank=True)
    at_sight = models.CharField(max_length=20, blank=True, default="")
    bank = models.ForeignKey("Bank", to_field="bank_code", db_column="bank_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    delivery_period = models.CharField(max_length=250, blank=True, default="")
    over_due = models.CharField(max_length=20, blank=True, default="")
    payment_type = models.CharField(max_length=20, blank=True, default="")
    status = models.CharField(max_length=2, blank=True, default="")
    remarks1 = models.CharField(max_length=500, blank=True, default="")
    remarks2 = models.CharField(max_length=500, blank=True, default="")
    company_name = models.CharField(max_length=4, blank=True, default="")
    remarks3 = models.CharField(max_length=500, blank=True, default="")
    remarks4 = models.CharField(max_length=500, blank=True, default="")
    remarks5 = models.CharField(max_length=500, blank=True, default="")
    libor = models.CharField(max_length=50, blank=True, default="")
    nego_bank = models.ForeignKey("Bank", to_field="bank_code", db_column="nego_bank_cdoe", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    mc_stat = models.CharField(max_length=20, blank=True, default="")
    rev_state = models.CharField(max_length=20, blank=True, default="")
    rev_mc_stat = models.CharField(max_length=20, blank=True, default="")
    byr_req = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "pi_master"
        verbose_name = "Pi Master"

    def __str__(self):
        return str(self.pi_number)


class PiDetail(models.Model):
    ORACLE_TABLE = "PI_DETAILS"
    pi = models.ForeignKey("PiMaster", to_field="pi_number", db_column="pi_number", on_delete=models.CASCADE, related_name="details")
    yarn_count = models.ForeignKey("YarnCount", to_field="count_code", db_column="count_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=6, blank=True, default="")
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    hs_code = models.CharField(max_length=10, blank=True, default="")
    count_pr_id = models.BigIntegerField(null=True, blank=True)
    rep = models.CharField(max_length=10, blank=True, default="")
    bag = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "pi_details"
        verbose_name = "Pi Details"


class AdPiDetails(models.Model):
    ORACLE_TABLE = "AD_PI_DETAILS"
    ad_count_name = models.CharField(max_length=100, blank=True, default="")
    ad_count_discription = models.CharField(max_length=200, blank=True, default="")
    ad_no_of_kg = models.BigIntegerField(null=True, blank=True)
    ad_unit_price = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    ad_curren = models.CharField(max_length=10, blank=True, default="")
    ad_pi_number = models.CharField(max_length=200, blank=True, default="")
    ad_count_code = models.BigIntegerField(null=True, blank=True)
    ad_total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    ad_lc_number = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "ad_pi_details"
        verbose_name = "Ad Pi Details"


class RepCount(models.Model):
    ORACLE_TABLE = "REP_COUNT"
    count_pr_id = models.BigIntegerField(null=True, blank=True)
    pi_number = models.CharField(max_length=25, blank=True, default="")
    count_code = models.CharField(max_length=6, blank=True, default="")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=6, blank=True, default="")
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    hs_code = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        db_table = "rep_count"
        verbose_name = "Rep Count"


class ValPi(models.Model):
    ORACLE_TABLE = "VAL_PI"
    tran_date = models.DateField(null=True, blank=True)
    pi_no = models.CharField(max_length=20, blank=True, default="")
    status = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        db_table = "val_pi"
        verbose_name = "Val Pi"


class LcMaster(models.Model):
    ORACLE_TABLE = "LC_MASTER"
    lc_number = models.CharField(max_length=200, unique=True)
    lc_date = models.DateField()
    lc_value = models.DecimalField(max_digits=20, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=10, blank=True, default="")
    lc_rec_date = models.DateField(null=True, blank=True)
    shipment_date = models.DateField(null=True, blank=True)
    payment_mode = models.CharField(max_length=20, blank=True, default="")
    remarks = models.CharField(max_length=200, blank=True, default="")
    status = models.CharField(max_length=2, blank=True, default="")
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    company_name = models.CharField(max_length=4, blank=True, default="")
    expire_date = models.DateField(null=True, blank=True)
    ovr_due = models.CharField(max_length=120, blank=True, default="")
    lbr = models.CharField(max_length=30, blank=True, default="")
    matur_opt = models.CharField(max_length=100, blank=True, default="")
    lc_prd = models.CharField(max_length=20, blank=True, default="")
    orgn_lc_no = models.CharField(max_length=20, blank=True, default="")
    mast_lcn_no = models.CharField(max_length=300, blank=True, default="")
    exp_fab_lc_no = models.CharField(max_length=300, blank=True, default="")
    orign_lc_rcv_dt = models.DateField(null=True, blank=True)
    tenor = models.CharField(max_length=20, blank=True, default="")
    amnt = models.CharField(max_length=100, blank=True, default="")
    amnt_date = models.DateField(null=True, blank=True)
    amnt_type = models.CharField(max_length=50, blank=True, default="")
    total_amnt = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    lc_type = models.CharField(max_length=50, blank=True, default="")
    tfo_raw = models.CharField(max_length=15, blank=True, default="")
    adv_bank_cd = models.CharField(max_length=10, blank=True, default="")
    lc_op_bank_cd = models.CharField(max_length=20, blank=True, default="")
    germent_qnt = models.BigIntegerField(null=True, blank=True)
    germents_item = models.CharField(max_length=100, blank=True, default="")
    unit_qnt = models.CharField(max_length=10, blank=True, default="")
    sl_no = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "lc_master"
        verbose_name = "Lc Master"

    def __str__(self):
        return str(self.lc_number)


class LcDetail(models.Model):
    ORACLE_TABLE = "LC_DETAIL"
    # Relation in data (not enforced in Oracle): PI_NUMBER -> PI_MASTER.PI_NUMBER (kept as text: some LCs may cite PIs not in PI_MASTER)
    lc = models.ForeignKey("LcMaster", to_field="lc_number", db_column="lc_number", on_delete=models.CASCADE, related_name="pis")
    pi_number = models.CharField(max_length=50, blank=True, default="")
    pi_value = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)

    class Meta:
        db_table = "lc_detail"
        verbose_name = "Lc Detail"


class LcAmntDtl(models.Model):
    ORACLE_TABLE = "LC_AMNT_DTL"
    lc = models.ForeignKey("LcMaster", to_field="lc_number", db_column="lc_number", on_delete=models.CASCADE, related_name="amendments")
    lc_issu_date = models.DateField(null=True, blank=True)
    amnt_correc = models.CharField(max_length=30, blank=True, default="")
    amnt_no = models.CharField(max_length=10, blank=True, default="")
    amnt_date = models.DateField(null=True, blank=True)
    remarks = models.CharField(max_length=50, blank=True, default="")
    org_rcv_dt = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "lc_amnt_dtl"
        verbose_name = "Lc Amnt Dtl"


class LcDel(models.Model):
    ORACLE_TABLE = "LC_DEL"
    # Relation in data (not enforced in Oracle): LC_NUMBER -> LC_MASTER.LC_NUMBER, DO_NO -> DO_MASTER.DO_NUMBER
    lc_number = models.CharField(max_length=20, blank=True, default="")
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    del_date = models.DateField(null=True, blank=True)
    challan_no = models.CharField(max_length=30, blank=True, default="")
    lot_no = models.CharField(max_length=30, blank=True, default="")
    do_no = models.CharField(max_length=30, blank=True, default="")
    yarn_count = models.ForeignKey("YarnCount", to_field="count_code", db_column="count_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    adv_adjust = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    adjust_date = models.DateField(null=True, blank=True)
    rate_per_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=20, blank=True, default="")
    unit = models.CharField(max_length=6, blank=True, default="")
    status = models.CharField(max_length=20, blank=True, default="")
    remarks = models.CharField(max_length=100, blank=True, default="")
    company_name = models.CharField(max_length=4, blank=True, default="")
    rep_date = models.DateField(null=True, blank=True)
    rep_status = models.CharField(max_length=20, blank=True, default="")
    real_lc_com = models.CharField(max_length=30, blank=True, default="")
    do_date = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "lc_del"
        verbose_name = "Lc Del"


class DoMaster(models.Model):
    ORACLE_TABLE = "DO_MASTER"
    # Relation in data (not enforced in Oracle): LC_NUMBER -> LC_MASTER, PI_NO may hold several PI numbers
    do_code = models.DecimalField(max_digits=20, decimal_places=2, unique=True)
    do_number = models.CharField(max_length=50, blank=True, default="")
    do_date = models.DateField()
    lc_number = models.CharField(max_length=30, blank=True, default="")
    lc_date = models.DateField(null=True, blank=True)
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    type = models.CharField(max_length=6, blank=True, default="")
    company_name = models.CharField(max_length=4, blank=True, default="")
    count_type = models.CharField(max_length=50, blank=True, default="")
    aprov_stat = models.CharField(max_length=50, blank=True, default="")
    remarks = models.CharField(max_length=200, blank=True, default="")
    pi_no = models.CharField(max_length=1010, blank=True, default="")
    pi_date = models.DateField(null=True, blank=True)
    comments = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "do_master"
        verbose_name = "Do Master"

    def __str__(self):
        return str(self.do_code)


class DoDetail(models.Model):
    ORACLE_TABLE = "DO_DETAIL"
    delivery_order = models.ForeignKey("DoMaster", to_field="do_code", db_column="do_code", on_delete=models.CASCADE, related_name="details")
    yarn_count = models.ForeignKey("YarnCount", to_field="count_code", db_column="count_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    rate_per_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=20, blank=True, default="")
    pi_no = models.CharField(max_length=50, blank=True, default="")
    bag = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    rate_lbs = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    lbs = models.FloatField(null=True, blank=True)
    pi_date = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "do_detail"
        verbose_name = "Do Detail"


class DoCountChDt(models.Model):
    ORACLE_TABLE = "DO_COUNT_CH_DT"
    delivery_order = models.ForeignKey("DoMaster", to_field="do_code", db_column="ch_do_code", on_delete=models.CASCADE, related_name="challan_counts")
    ch_pi_no = models.CharField(max_length=100, blank=True, default="")
    ch_count_code = models.BigIntegerField(null=True, blank=True)
    ch_count_name = models.CharField(max_length=100, blank=True, default="")
    ch_no_of_kg = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    ch_bag = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    c_rate_per_kg = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    ch_curren = models.CharField(max_length=10, blank=True, default="")
    ch_do_number = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "do_count_ch_dt"
        verbose_name = "Do Count Ch Dt"


class DoExtra(models.Model):
    ORACLE_TABLE = "DO_EXTRA"
    do_no = models.CharField(max_length=10, blank=True, default="")
    buyer_code = models.CharField(max_length=10, blank=True, default="")
    comp = models.CharField(max_length=100, blank=True, default="")
    lc_number = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "do_extra"
        verbose_name = "Do Extra"


class TempDo(models.Model):
    ORACLE_TABLE = "TEMP_DO"
    d_code = models.DecimalField(max_digits=20, decimal_places=2, null=True, blank=True)
    do_num = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "temp_do"
        verbose_name = "Temp Do"


class ApprovStatus(models.Model):
    ORACLE_TABLE = "APPROV_STATUS"
    apr_stat = models.CharField(max_length=20, blank=True, default="")
    fdate = models.DateField(null=True, blank=True)
    tdate = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "approv_status"
        verbose_name = "Approv Status"
