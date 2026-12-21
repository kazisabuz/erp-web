"""
All Django models of the Marketing ERP, generated from the Oracle schema SMS (80 tables).

* Table / column names = Oracle names in lower case (data copy maps 1:1).
* Every table has an `id` primary key; Oracle natural keys are kept as unique columns.
* Sections: MASTERS, SALES (PI/LC/DO), EXPORT DOCS, PRODUCTION, LOGISTICS.
"""
from django.conf import settings
from django.db import models


# ============================================================================
# MASTERS
# ============================================================================


class Bank(models.Model):
    ORACLE_TABLE = "BANK"
    bank_code = models.CharField(max_length=6, unique=True)
    bank_name = models.CharField(max_length=100, blank=True, default="")
    bank_address = models.CharField(max_length=200, blank=True, default="")
    bank_short_name = models.CharField(max_length=20, blank=True, default="")
    swift_cd = models.CharField(max_length=20, blank=True, default="")
    branch_name = models.CharField(max_length=100, blank=True, default="")
    bank_type_code = models.BigIntegerField(null=True, blank=True)
    bank_address1 = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        db_table = "bank"
        verbose_name = "Bank"

    def __str__(self):
        return f"{self.bank_code} - {self.bank_name}"


class BankTypeInfo(models.Model):
    ORACLE_TABLE = "BANK_TYPE_INFO"
    bank_type_name = models.CharField(max_length=30, blank=True, default="")
    bank_type_code = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "bank_type_info"
        verbose_name = "Bank Type Info"


class Buyer(models.Model):
    ORACLE_TABLE = "BUYER"
    # Relation in data (not enforced in Oracle): GP_CODE -> GROUP_INFO.GP_CODE
    buyer_code = models.CharField(max_length=6, unique=True)
    buyer_name = models.CharField(max_length=100, blank=True, default="")
    buyer_address = models.CharField(max_length=200, blank=True, default="")
    buyer_tel = models.CharField(max_length=40, blank=True, default="")
    buyer_email = models.CharField(max_length=40, blank=True, default="")
    gp_code = models.BigIntegerField(null=True, blank=True)
    empname = models.CharField(max_length=120, blank=True, default="")
    fax_no = models.CharField(max_length=20, blank=True, default="")
    com_person = models.CharField(max_length=30, blank=True, default="")
    trader_person = models.CharField(max_length=30, blank=True, default="")
    buyer_address1 = models.CharField(max_length=200, blank=True, default="")
    buyer_address2 = models.CharField(max_length=200, blank=True, default="")
    cont_preson = models.CharField(max_length=100, blank=True, default="")
    cont_person1 = models.CharField(max_length=100, blank=True, default="")
    buyer_tel1 = models.BigIntegerField(null=True, blank=True)
    buyer_email1 = models.CharField(max_length=30, blank=True, default="")
    buyer_remark = models.CharField(max_length=200, blank=True, default="")
    # NEW: replaces the hard-coded buyer list in PI_ENTRY (buyers that always use Islami Bank)
    default_nego_bank = models.ForeignKey("Bank", to_field="bank_code", db_column="default_nego_bank_code", on_delete=models.SET_NULL, null=True, blank=True, related_name="+")

    class Meta:
        db_table = "buyer"
        verbose_name = "Buyer"

    def __str__(self):
        return f"{self.buyer_code} - {self.buyer_name}"


class YarnCount(models.Model):
    ORACLE_TABLE = "COUNT"
    # Relation in data (not enforced in Oracle): CNT_GP_CODE -> COUNT_GROUP.CNT_GP_CODE
    count_code = models.CharField(max_length=6, unique=True)
    count_name = models.CharField(max_length=50, blank=True, default="")
    count_details = models.CharField(max_length=100, blank=True, default="")
    cnt_gp_code = models.BigIntegerField(null=True, blank=True)
    hs_code = models.CharField(max_length=15, blank=True, default="")

    class Meta:
        db_table = "count"
        verbose_name = "Count"

    def __str__(self):
        return f"{self.count_code} - {self.count_name}"


class CountGroup(models.Model):
    ORACLE_TABLE = "COUNT_GROUP"
    cnt_gp_code = models.BigIntegerField(null=True, blank=True)
    name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "count_group"
        verbose_name = "Count Group"


class GroupInfo(models.Model):
    ORACLE_TABLE = "GROUP_INFO"
    gp_code = models.BigIntegerField(null=True, blank=True)
    gp_name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "group_info"
        verbose_name = "Group Info"


class Employee(models.Model):
    ORACLE_TABLE = "EMPLOYEE"
    emp_code = models.CharField(max_length=6, unique=True)
    emp_name = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "employee"
        verbose_name = "Employee"

    def __str__(self):
        return f"{self.emp_code} - {self.emp_name}"


class EmpInfo(models.Model):
    ORACLE_TABLE = "EMP_INFO"
    emp_id = models.BigIntegerField(null=True, blank=True)
    e_name = models.CharField(max_length=120, blank=True, default="")
    degnation = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        db_table = "emp_info"
        verbose_name = "Emp Info"


class CompanyInfo(models.Model):
    ORACLE_TABLE = "COMPANY_INFO"
    com_name = models.CharField(max_length=120, blank=True, default="")
    comp_sort = models.CharField(max_length=30, blank=True, default="")
    address = models.CharField(max_length=200, blank=True, default="")
    phone = models.CharField(max_length=20, blank=True, default="")
    fax = models.CharField(max_length=20, blank=True, default="")
    email = models.CharField(max_length=100, blank=True, default="")
    fac_addr = models.CharField(max_length=200, blank=True, default="")
    fac_phone = models.CharField(max_length=12, blank=True, default="")
    fac_email = models.CharField(max_length=200, blank=True, default="")
    com_id = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "company_info"
        verbose_name = "Company Info"


class CompLogo(models.Model):
    ORACLE_TABLE = "COMP_LOGO"
    com_id = models.CharField(max_length=20, blank=True, default="")
    cm_pic = models.BinaryField(null=True, blank=True)

    class Meta:
        db_table = "comp_logo"
        verbose_name = "Comp Logo"


class CondInfo(models.Model):
    ORACLE_TABLE = "COND_INFO"
    con_discr = models.CharField(max_length=500, blank=True, default="")
    stat = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        db_table = "cond_info"
        verbose_name = "Cond Info"


class OrdMonth(models.Model):
    ORACLE_TABLE = "ORD_MONTH"
    ord_no = models.BigIntegerField(null=True, blank=True)
    m_name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "ord_month"
        verbose_name = "Ord Month"


class FacVahiclInfo(models.Model):
    ORACLE_TABLE = "FAC_VAHICL_INFO"
    vahicale_no = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        db_table = "fac_vahicl_info"
        verbose_name = "Fac Vahicl Info"


class VahicleInfo(models.Model):
    ORACLE_TABLE = "VAHICLE_INFO"
    vahcle_no = models.CharField(max_length=40, blank=True, default="")
    code = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "vahicle_info"
        verbose_name = "Vahicle Info"


# ============================================================================
# SALES
# ============================================================================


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
    company_name = models.CharField(max_length=30, blank=True, default="")   # = COMPANY_INFO.COMP_SORT (was 4 in Oracle)
    remarks3 = models.CharField(max_length=500, blank=True, default="")
    remarks4 = models.CharField(max_length=500, blank=True, default="")
    remarks5 = models.CharField(max_length=500, blank=True, default="")
    libor = models.CharField(max_length=50, blank=True, default="")
    nego_bank = models.ForeignKey("Bank", to_field="bank_code", db_column="nego_bank_cdoe", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    mc_stat = models.CharField(max_length=20, blank=True, default="")
    rev_state = models.CharField(max_length=20, blank=True, default="")
    rev_mc_stat = models.CharField(max_length=20, blank=True, default="")
    byr_req = models.CharField(max_length=50, blank=True, default="")
    # NEW (not in Oracle): who entered the PI and when. Set by sales.services.save_pi for new PIs;
    # empty for PIs imported from Oracle.
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
                                   editable=False, related_name="+", db_column="created_by")
    created_at = models.DateTimeField(null=True, blank=True, editable=False)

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
    company_name = models.CharField(max_length=30, blank=True, default="")   # = COMPANY_INFO.COMP_SORT (was 4 in Oracle)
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
    # NEW (not in Oracle): who entered the LC and when (set by sales.lc_services.save_lc)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
                                   editable=False, related_name="+", db_column="created_by")
    created_at = models.DateTimeField(null=True, blank=True, editable=False)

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
    company_name = models.CharField(max_length=30, blank=True, default="")   # = COMPANY_INFO.COMP_SORT (was 4 in Oracle)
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
    company_name = models.CharField(max_length=30, blank=True, default="")   # = COMPANY_INFO.COMP_SORT (was 4 in Oracle)
    count_type = models.CharField(max_length=50, blank=True, default="")
    aprov_stat = models.CharField(max_length=50, blank=True, default="")
    remarks = models.CharField(max_length=200, blank=True, default="")
    pi_no = models.CharField(max_length=1010, blank=True, default="")
    pi_date = models.DateField(null=True, blank=True)
    comments = models.CharField(max_length=200, blank=True, default="")
    # NEW (not in Oracle) - audit: who entered the DO, when, and from which computer (set by sales.do_services.save_do)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
                                   editable=False, related_name="+", db_column="created_by")
    created_on = models.DateTimeField(null=True, blank=True, editable=False)
    ip_address = models.GenericIPAddressField(null=True, blank=True, editable=False)

    class Meta:
        db_table = "do_master"
        verbose_name = "Do Master"

    def __str__(self):
        return f"{self.do_number} ({self.company_name})" if self.do_number else str(self.do_code)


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


# ============================================================================
# EXPORT DOCS
# ============================================================================


class BillMaster(models.Model):
    ORACLE_TABLE = "BILL_MASTER"
    inv_code = models.DecimalField(max_digits=10, decimal_places=4, unique=True)
    invoice_no = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    invoice_date = models.DateField()
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    lc_number = models.CharField(max_length=30, blank=True, default="")
    lc_date = models.DateField(null=True, blank=True)
    company_name = models.CharField(max_length=30, blank=True, default="")   # = COMPANY_INFO.COMP_SORT (was 4 in Oracle)

    class Meta:
        db_table = "bill_master"
        verbose_name = "Bill Master"

    def __str__(self):
        return str(self.inv_code)


class BillDet(models.Model):
    ORACLE_TABLE = "BILL_DET"
    bill = models.ForeignKey("BillMaster", to_field="inv_code", db_column="inv_code", on_delete=models.CASCADE, related_name="do_lines")
    do_number = models.BigIntegerField(null=True, blank=True)
    do_date = models.DateField(null=True, blank=True)
    challan_no = models.CharField(max_length=30, blank=True, default="")
    del_date = models.DateField(null=True, blank=True)
    adjust_qty = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)

    class Meta:
        db_table = "bill_det"
        verbose_name = "Bill Det"


class BillDetail(models.Model):
    ORACLE_TABLE = "BILL_DETAIL"
    bill = models.ForeignKey("BillMaster", to_field="inv_code", db_column="inv_code", on_delete=models.CASCADE, related_name="details")
    yarn_count = models.ForeignKey("YarnCount", to_field="count_code", db_column="count_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    no_of_kg = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    rate_per_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        db_table = "bill_detail"
        verbose_name = "Bill Detail"


class BillExchange(models.Model):
    ORACLE_TABLE = "BILL_EXCHANGE"
    inv_no = models.CharField(max_length=100, unique=True)
    inv_date = models.DateField(null=True, blank=True)
    bill_exch = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    curren = models.CharField(max_length=10, blank=True, default="")
    sight = models.CharField(max_length=10, blank=True, default="")
    neg_bank = models.ForeignKey("Bank", to_field="bank_code", db_column="neg_bank_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    cust_code = models.CharField(max_length=6, blank=True, default="")
    drawn_under = models.CharField(max_length=200, blank=True, default="")
    mast_lc = models.CharField(max_length=200, blank=True, default="")
    mast_lc_date = models.DateField(null=True, blank=True)
    export_fab_lc = models.CharField(max_length=200, blank=True, default="")
    buy_bank = models.ForeignKey("Bank", to_field="bank_code", db_column="buy_bank_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    sub_lc = models.CharField(max_length=200, blank=True, default="")
    remarks = models.CharField(max_length=500, blank=True, default="")
    master_lc = models.CharField(max_length=200, blank=True, default="")
    total_bag = models.CharField(max_length=20, blank=True, default="")
    proforma_inv = models.CharField(max_length=200, blank=True, default="")
    remarks_truck = models.CharField(max_length=1000, blank=True, default="")
    certi_origin = models.CharField(max_length=200, blank=True, default="")
    type_of_doc = models.CharField(max_length=50, blank=True, default="")
    sub_lc1 = models.CharField(max_length=200, blank=True, default="")
    tot_bg = models.CharField(max_length=20, blank=True, default="")
    serial_no = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "bill_exchange"
        verbose_name = "Bill Exchange"

    def __str__(self):
        return str(self.inv_no)


class BillExchangeDet(models.Model):
    ORACLE_TABLE = "BILL_EXCHANGE_DET"
    bill_exchange = models.ForeignKey("BillExchange", to_field="inv_no", db_column="inv_no", on_delete=models.CASCADE)
    yarn_count = models.ForeignKey("YarnCount", to_field="count_code", db_column="count_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    no_bags = models.DecimalField(max_digits=8, decimal_places=2, null=True, blank=True)
    kgs_bag = models.DecimalField(max_digits=4, decimal_places=2, null=True, blank=True)
    unit_price = models.DecimalField(max_digits=8, decimal_places=4, null=True, blank=True)
    tot_qty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "bill_exchange_det"
        verbose_name = "Bill Exchange Det"


class DocRec(models.Model):
    ORACLE_TABLE = "DOC_REC"
    company_name = models.CharField(max_length=30, blank=True, default="")   # = COMPANY_INFO.COMP_SORT (was 4 in Oracle)
    com_inv = models.CharField(max_length=30, blank=True, default="")
    doc_date = models.DateField(null=True, blank=True)
    lc_number = models.CharField(max_length=50, blank=True, default="")
    bank = models.ForeignKey("Bank", to_field="bank_code", db_column="bank_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    sight = models.CharField(max_length=20, blank=True, default="")
    nego_date = models.DateField(null=True, blank=True)
    expairy_date = models.DateField(null=True, blank=True)
    lc_qty = models.DecimalField(max_digits=12, decimal_places=4, null=True, blank=True)
    del_qty = models.DecimalField(max_digits=12, decimal_places=4, null=True, blank=True)
    del_com_date = models.DateField(null=True, blank=True)
    buyer_sub_date = models.DateField(null=True, blank=True)
    amount = models.DecimalField(max_digits=20, decimal_places=4, null=True, blank=True)
    curren = models.CharField(max_length=20, blank=True, default="")
    employee = models.ForeignKey("Employee", to_field="emp_code", db_column="emp_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    doc_rec_date = models.DateField(null=True, blank=True)
    remarks = models.CharField(max_length=100, blank=True, default="")
    count_name = models.CharField(max_length=200, blank=True, default="")
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    daily_rcv_date = models.DateField(null=True, blank=True)
    appl_bank = models.ForeignKey("Bank", to_field="bank_code", db_column="appl_bank_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    lc_date = models.DateField(null=True, blank=True)
    bdoc_sub_date = models.DateField(null=True, blank=True)
    baccept_date = models.DateField(null=True, blank=True)
    maturity_date = models.DateField(null=True, blank=True)
    p_reliz_date = models.DateField(null=True, blank=True)
    p_reliz_amnt = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    isu_b_char_disc = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    isu_b_char_tel = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    isu_b_char_hndl = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    isu_b_char_reim = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    isu_b_char_othr = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    adv_b_char_hand = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    adv_b_char_stan = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    adv_b_char_tax = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    adv_b_char_lcd = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    adv_b_char_othr = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    adjust_claim = models.CharField(max_length=20, blank=True, default="")
    overdue_int = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    bank_ref = models.CharField(max_length=50, blank=True, default="")
    over_due_amnt = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    discrip = models.CharField(max_length=50, blank=True, default="")
    bk_remarks = models.CharField(max_length=300, blank=True, default="")
    bk_file_no = models.CharField(max_length=50, blank=True, default="")
    mtma_date = models.DateField(null=True, blank=True)
    reg_serial_no = models.CharField(max_length=100, blank=True, default="")
    # Columns used by M_DOCS_ENTRY / Relice_ENTRY but missing from the DDL export: if your Oracle DOC_REC has them,
    # import_oracle copies them; otherwise they start empty.
    full_bil_id = models.CharField("Full bill ID", max_length=60, blank=True, default="")
    reg_inv_no = models.CharField("Reg invoice no", max_length=150, blank=True, default="")
    # Columns read by Oracle reports (Realise_rep, pamnt_trukar) but missing from the DDL export
    ex_rate_or_loss = models.DecimalField("Exchange rate gain/loss", max_digits=24, decimal_places=6, null=True, blank=True)
    sales_return = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    bkdoc_sub_date = models.DateField("Bank doc sub date (old)", null=True, blank=True)
    bk_accept_date = models.DateField("Bank accept date (old)", null=True, blank=True)
    payment_date = models.DateField(null=True, blank=True)
    btma_sub_date = models.DateField("BTMA sub date", null=True, blank=True)
    btma_rcv_date = models.DateField("BTMA rcv date", null=True, blank=True)
    tran_id = models.BigIntegerField(null=True, blank=True)
    deposit = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    con_rate = models.DecimalField("Conversion rate", max_digits=24, decimal_places=6, null=True, blank=True)
    conv_rate = models.DecimalField("Converted amount", max_digits=24, decimal_places=6, null=True, blank=True)
    ex_rate_agt_loss = models.DecimalField("Exchange rate loss", max_digits=24, decimal_places=6, null=True, blank=True)
    total = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    lc_rcv = models.DecimalField("L/C received", max_digits=24, decimal_places=6, null=True, blank=True)
    variance = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "doc_rec"
        verbose_name = "Doc Rec"


class DocPi(models.Model):
    ORACLE_TABLE = "DOC_PI"
    # Relation in data (not enforced in Oracle): INV_NO -> BILL_EXCHANGE.INV_NO, PI_NO -> PI_MASTER.PI_NUMBER
    inv_no = models.CharField(max_length=100, blank=True, default="")
    pi_no = models.CharField(max_length=30, blank=True, default="")
    pi_date = models.DateField(null=True, blank=True)

    class Meta:
        db_table = "doc_pi"
        verbose_name = "Doc Pi"


class MonthlyStatement(models.Model):
    ORACLE_TABLE = "MONTHLY_STATEMENT"
    file_no = models.BigIntegerField(null=True, blank=True)
    buyer_code = models.CharField(max_length=6, blank=True, default="")
    lc_number = models.CharField(max_length=30, blank=True, default="")
    lc_date = models.DateField()
    com_inv_no = models.CharField(max_length=30, blank=True, default="")
    value = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    doc_rec_date = models.DateField(null=True, blank=True)
    doc_sub_date = models.DateField(null=True, blank=True)
    accept_date = models.DateField(null=True, blank=True)
    maturity_date = models.DateField(null=True, blank=True)
    overdue_int = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    advising_bank_code = models.CharField(max_length=6, blank=True, default="")
    exec_code = models.CharField(max_length=6, blank=True, default="")
    bank_ref = models.CharField(max_length=30, blank=True, default="")
    curren = models.CharField(max_length=15, blank=True, default="")
    paym_rec_date = models.DateField(null=True, blank=True)
    appl_bank_code = models.CharField(max_length=6, blank=True, default="")
    usage_rate_i = models.CharField(max_length=6, blank=True, default="")
    payment = models.CharField(max_length=1, blank=True, default="")
    payment_date = models.DateField(null=True, blank=True)
    pre_md_od = models.IntegerField(null=True, blank=True)
    sight = models.IntegerField(null=True, blank=True)
    prc_ref_no = models.CharField(max_length=10, blank=True, default="")
    prc_sub_date = models.DateField(null=True, blank=True)
    discrepen = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        db_table = "monthly_statement"
        verbose_name = "Monthly Statement"


class BankForcastMst(models.Model):
    ORACLE_TABLE = "BANK_FORCAST_MST"
    tran_date = models.DateField(null=True, blank=True)
    month = models.CharField(max_length=30, blank=True, default="")
    year = models.CharField(max_length=10, blank=True, default="")
    bank_code = models.CharField(max_length=6, blank=True, default="")
    target_amnt = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        db_table = "bank_forcast_mst"
        verbose_name = "Bank Forcast Mst"


# ============================================================================
# PRODUCTION
# ============================================================================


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


# ============================================================================
# LOGISTICS
# ============================================================================


class ChallanMst(models.Model):
    ORACLE_TABLE = "CHALLAN_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    challan_no = models.CharField(max_length=30, blank=True, default="")
    do_no = models.CharField(max_length=30, blank=True, default="")
    ref_no_lc_no = models.CharField(max_length=50, blank=True, default="")
    remarks = models.CharField(max_length=100, blank=True, default="")
    ch_date = models.DateField(null=True, blank=True)
    company_name = models.CharField(max_length=100, blank=True, default="")
    count_type = models.CharField(max_length=50, blank=True, default="")
    vahicle_name = models.CharField(max_length=100, blank=True, default="")
    unit = models.CharField(max_length=10, blank=True, default="")
    lc_type = models.CharField(max_length=30, blank=True, default="")
    del_location = models.CharField(max_length=200, blank=True, default="")
    rep_status = models.CharField(max_length=30, blank=True, default="")

    class Meta:
        db_table = "challan_mst"
        verbose_name = "Challan Mst"

    def __str__(self):
        return str(self.tran_mst_id)


class ChallanDtl(models.Model):
    ORACLE_TABLE = "CHALLAN_DTL"
    challan = models.ForeignKey("ChallanMst", to_field="tran_mst_id", db_column="tran_mst_mst_id", on_delete=models.CASCADE)
    yarn_count = models.ForeignKey("YarnCount", to_field="count_code", db_column="count_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    unit = models.CharField(max_length=30, blank=True, default="")
    qnty = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    lbs_kg = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)
    lot_no = models.CharField(max_length=20, blank=True, default="")
    rat_per_kg = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)

    class Meta:
        db_table = "challan_dtl"
        verbose_name = "Challan Dtl"


class TripMst(models.Model):
    ORACLE_TABLE = "TRIP_MST"
    tran_mst_id = models.BigIntegerField(unique=True)
    tran_date = models.DateField(null=True, blank=True)
    emp_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        db_table = "trip_mst"
        verbose_name = "Trip Mst"

    def __str__(self):
        return str(self.tran_mst_id)


class TripDtl(models.Model):
    ORACLE_TABLE = "TRIP_DTL"
    trip = models.ForeignKey("TripMst", to_field="tran_mst_id", db_column="tran_mst_mst_id", on_delete=models.CASCADE)
    buyer_name_bk = models.CharField(max_length=200, blank=True, default="")
    buyer_bank_doc = models.CharField(max_length=200, blank=True, default="")
    purpuse = models.CharField(max_length=200, blank=True, default="")
    result = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        db_table = "trip_dtl"
        verbose_name = "Trip Dtl"


class VahicleMst(models.Model):
    ORACLE_TABLE = "VAHICLE_MST"
    tran_mst_id = models.BigIntegerField(null=True, blank=True)
    tran_date = models.DateField(null=True, blank=True)
    vahicl_no = models.CharField(max_length=40, blank=True, default="")

    class Meta:
        db_table = "vahicle_mst"
        verbose_name = "Vahicle Mst"


class VahicleDtl(models.Model):
    ORACLE_TABLE = "VAHICLE_DTL"
    # Relation in data (not enforced in Oracle): TRAN_MST_ID -> VAHICLE_MST.TRAN_MST_ID
    tran_mst_id = models.BigIntegerField(null=True, blank=True)
    lc_no = models.CharField(max_length=30, blank=True, default="")
    buyer_code = models.CharField(max_length=10, blank=True, default="")
    buyer_addr = models.CharField(max_length=200, blank=True, default="")
    del_time = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "vahicle_dtl"
        verbose_name = "Vahicle Dtl"


# =============================================================================
# NEW TABLES (not in Oracle)
# =============================================================================


class DoNumberSetting(models.Model):
    """Parameter for generating D.O numbers, per COMPANY and D.O TYPE, e.g. MCTM + Credit -> ADV-000001.
    A row with an empty company is the default for every company that has no row of its own.
    Edit in /admin/ -> D.O number settings. Next number = MAX(last_number, highest existing number) + 1."""
    DO_TYPES = [("Credit", "Credit"), ("Local", "Cash (Local)"), ("Export", "Export")]   # = DO_MASTER.TYPE
    company_name = models.CharField("Company", max_length=30, blank=True, default="",
                                    help_text="COMPANY_INFO short name (comp_sort). Leave empty = default for all companies.")
    do_type = models.CharField("D.O type", max_length=6, choices=DO_TYPES)
    prefix = models.CharField(max_length=20, help_text="Text before the number, including the dash, e.g. ADV- or MCTM/ADV-")
    digits = models.PositiveSmallIntegerField(default=6, help_text="Number of digits, zero-padded, e.g. 6 -> 000001")
    last_number = models.PositiveIntegerField(default=0, help_text="Last number used. Set it to continue an old series "
                                                                   "(e.g. 1250 -> next D.O is ...001251).")
    updated_on = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "do_number_setting"
        verbose_name = "D.O number setting"
        constraints = [models.UniqueConstraint(fields=["company_name", "do_type"], name="uniq_do_number_setting")]
        ordering = ["company_name", "do_type"]

    def __str__(self):
        return f"{self.company_name or 'All companies'} / {self.do_type}: {self.prefix}{'0' * (self.digits - 1)}1"


class DoAdjust(models.Model):
    """ADJUST block of adj_do_entry.fmx: advance deliveries adjusted against an Export D.O.
    The Oracle table ADJUST was not in the SMS schema export; columns follow the form's items, so
    import_oracle copies it if the table exists. DO_CODE is new (links the row to its D.O)."""
    ORACLE_TABLE = "ADJUST"
    delivery_order = models.ForeignKey("DoMaster", to_field="do_code", db_column="do_code", on_delete=models.CASCADE,
                                       null=True, blank=True, related_name="adjustments")
    do_num = models.CharField("D.O number", max_length=50, blank=True, default="")
    do_no = models.CharField("Advance D.O no", max_length=30, blank=True, default="")
    conut_code = models.CharField("Count code", max_length=6, blank=True, default="")
    count_name = models.CharField(max_length=100, blank=True, default="")
    qnty = models.DecimalField(max_digits=14, decimal_places=2, null=True, blank=True)
    rate = models.DecimalField(max_digits=12, decimal_places=4, null=True, blank=True)
    amonut = models.DecimalField("Amount", max_digits=18, decimal_places=2, null=True, blank=True)

    class Meta:
        db_table = "adjust"
        verbose_name = "D.O adjustment"


class AlterDoCont(models.Model):
    """ALTER_DO_CONT ('Alternative Count' block of the D.O entry forms): other counts allowed on a D.O,
    with their unit price. Not in the DDL export; import_oracle copies it if the Oracle table exists."""
    ORACLE_TABLE = "ALTER_DO_CONT"
    delivery_order = models.ForeignKey("DoMaster", to_field="do_code", db_column="do_code", on_delete=models.CASCADE,
                                       related_name="alternative_counts")
    yarn_count = models.ForeignKey("YarnCount", to_field="count_code", db_column="count_code", on_delete=models.PROTECT,
                                   null=True, blank=True, related_name="+")
    unit_price = models.DecimalField(max_digits=12, decimal_places=4, null=True, blank=True)

    class Meta:
        db_table = "alter_do_cont"
        verbose_name = "D.O alternative count"

