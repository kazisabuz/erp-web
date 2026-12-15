"""Generated from the Oracle SMS schema - module: logistics.

Field names = Oracle column names (lower case) so the data copy maps 1:1.
Every table gets an `id` primary key; Oracle natural keys are kept as unique columns."""
from django.db import models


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
