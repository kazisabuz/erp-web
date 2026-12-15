"""Generated from the Oracle SMS schema - module: export_docs.

Field names = Oracle column names (lower case) so the data copy maps 1:1.
Every table gets an `id` primary key; Oracle natural keys are kept as unique columns."""
from django.db import models


class BillMaster(models.Model):
    ORACLE_TABLE = "BILL_MASTER"
    inv_code = models.DecimalField(max_digits=10, decimal_places=4, unique=True)
    invoice_no = models.DecimalField(max_digits=10, decimal_places=4, null=True, blank=True)
    invoice_date = models.DateField()
    buyer = models.ForeignKey("Buyer", to_field="buyer_code", db_column="buyer_code", on_delete=models.PROTECT, null=True, blank=True, related_name="+")
    lc_number = models.CharField(max_length=30, blank=True, default="")
    lc_date = models.DateField(null=True, blank=True)
    company_name = models.CharField(max_length=4, blank=True, default="")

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
    company_name = models.CharField(max_length=4, blank=True, default="")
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
