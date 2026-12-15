"""Generated from the Oracle SMS schema - module: masters.

Field names = Oracle column names (lower case) so the data copy maps 1:1.
Every table gets an `id` primary key; Oracle natural keys are kept as unique columns."""
from django.db import models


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
