"""
Master Data: ONE place for every master table of every module (bank, buyer, supplier, party, count, cotton,
waste cotton, spare parts groups/items, units, locations, shifts, company, employees, conditions).

Single lists (the duplicates of the old Oracle schemas were merged by masterdata/migrations/0001):
    Count     = COUNT          (+ factory PROD_COUNT        -> prod_count_id, prod_type, opening balances)
    Supplier  = ST_SUPPLIER    (+ RC_SUPPLIER, WC_SUPP_INFO)
    Bank      = BANK           (+ procurement bank list     -> account / contact columns)
    Buyer     = BUYER          (+ RC_BUYER_INFO             -> buyer_id)
    Party     = PARTY          (+ RC_PARTY_INFO, WC_PARTY, YS_PARTY)
    CottonGroup = RC_COTTON_GP (+ ROW_COTTON_GROUP)
The old table names still exist as read-only views (for the report SQL); the old tables are kept as
MD_OLD_<name> (backup).

The classes keep app_label core / factory / procurement, so the database tables and their migration history
do not move; core.models, factory.models and procurement.models import them from here.
"""
from django.db import models


# ============================================================== Head office masters (Oracle SMS)

class Bank(models.Model):
    ORACLE_TABLE = "BANK"
    bank_code = models.CharField(max_length=6, unique=True)
    bank_name = models.CharField(max_length=200, blank=True, default="")
    bank_address = models.CharField(max_length=200, blank=True, default="")
    bank_short_name = models.CharField(max_length=20, blank=True, default="")
    swift_cd = models.CharField(max_length=50, blank=True, default="")
    branch_name = models.CharField(max_length=100, blank=True, default="")
    bank_type_code = models.BigIntegerField(null=True, blank=True)
    bank_address1 = models.CharField(max_length=200, blank=True, default="")
    # merged from the procurement bank list (Bank_info.fmb)
    contruct_no = models.CharField(max_length=50, blank=True, default="")
    email = models.CharField(max_length=200, blank=True, default="")
    fax = models.CharField(max_length=200, blank=True, default="")
    web_site = models.CharField(max_length=200, blank=True, default="")
    account_name = models.CharField(max_length=100, blank=True, default="")
    acc_no = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        app_label = "core"
        db_table = "bank"
        verbose_name = "Bank"

    def __str__(self):
        return f"{self.bank_code} - {self.bank_name}"


class BankTypeInfo(models.Model):
    ORACLE_TABLE = "BANK_TYPE_INFO"
    bank_type_name = models.CharField(max_length=30, blank=True, default="")
    bank_type_code = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        app_label = "core"
        db_table = "bank_type_info"
        verbose_name = "Bank Type Info"


class Buyer(models.Model):
    ORACLE_TABLE = "BUYER"
    # Relation in data (not enforced in Oracle): GP_CODE -> GROUP_INFO.GP_CODE
    buyer_code = models.CharField(max_length=6, unique=True)
    buyer_name = models.CharField(max_length=150, blank=True, default="")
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
    # merged from the raw cotton buyer list RC_BUYER_INFO (raw cotton entries use BUYER_ID)
    buyer_id = models.BigIntegerField(unique=True, null=True, blank=True)

    class Meta:
        app_label = "core"
        db_table = "buyer"
        verbose_name = "Buyer"

    def __str__(self):
        return f"{self.buyer_code} - {self.buyer_name}"


class YarnCount(models.Model):
    ORACLE_TABLE = "COUNT"
    # Relation in data (not enforced in Oracle): CNT_GP_CODE -> COUNT_GROUP.CNT_GP_CODE
    count_code = models.CharField(max_length=6, unique=True)
    count_name = models.CharField(max_length=100, blank=True, default="")
    count_details = models.CharField(max_length=100, blank=True, default="")
    cnt_gp_code = models.BigIntegerField(null=True, blank=True)
    hs_code = models.CharField(max_length=15, blank=True, default="")
    # merged from the factory count list PROD_COUNT (yarn store / production use PROD_COUNT_ID)
    prod_count_id = models.BigIntegerField(unique=True, null=True, blank=True)
    prod_type = models.CharField(max_length=50, blank=True, default="")
    prod_sub_type = models.CharField(max_length=50, blank=True, default="")
    lbs_op_bal = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)
    pkt_op_bal = models.BigIntegerField(null=True, blank=True)
    kg_op_bal = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)

    class Meta:
        app_label = "core"
        db_table = "count"
        verbose_name = "Count"

    def __str__(self):
        return f"{self.count_code} - {self.count_name}"


class CountGroup(models.Model):
    ORACLE_TABLE = "COUNT_GROUP"
    cnt_gp_code = models.BigIntegerField(null=True, blank=True)
    name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        app_label = "core"
        db_table = "count_group"
        verbose_name = "Count Group"


class GroupInfo(models.Model):
    ORACLE_TABLE = "GROUP_INFO"
    gp_code = models.BigIntegerField(null=True, blank=True)
    gp_name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        app_label = "core"
        db_table = "group_info"
        verbose_name = "Group Info"


class Employee(models.Model):
    ORACLE_TABLE = "EMPLOYEE"
    emp_code = models.CharField(max_length=6, unique=True)
    emp_name = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        app_label = "core"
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
        app_label = "core"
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
        app_label = "core"
        db_table = "company_info"
        verbose_name = "Company Info"


class CompLogo(models.Model):
    ORACLE_TABLE = "COMP_LOGO"
    com_id = models.CharField(max_length=20, blank=True, default="")
    cm_pic = models.BinaryField(null=True, blank=True)

    class Meta:
        app_label = "core"
        db_table = "comp_logo"
        verbose_name = "Comp Logo"


class CondInfo(models.Model):
    ORACLE_TABLE = "COND_INFO"
    con_discr = models.CharField(max_length=500, blank=True, default="")
    stat = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        app_label = "core"
        db_table = "cond_info"
        verbose_name = "Cond Info"



# ============================================================== Factory masters (Oracle S_ERP)

class RcItemInfo(models.Model):
    ORACLE_TABLE = "RC_ITEM_INFO"
    item_id = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=100, blank=True, default="")
    unit = models.CharField(max_length=10, blank=True, default="")
    cotton_gp = models.DecimalField(max_digits=24, decimal_places=6, null=True, blank=True)

    class Meta:
        app_label = "factory"
        db_table = "rc_item_info"
        verbose_name = "Rc Item Info"


class RcCottonGp(models.Model):
    ORACLE_TABLE = "RC_COTTON_GP"
    cotton_mst_id = models.BigIntegerField(unique=True)
    cotton_group = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "rc_cotton_gp"
        verbose_name = "Rc Cotton Gp"


class RcGodownInfo(models.Model):
    ORACLE_TABLE = "RC_GODOWN_INFO"
    godown_id = models.BigIntegerField(unique=True)
    godown_name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "rc_godown_info"
        verbose_name = "Rc Godown Info"


class WcGroup(models.Model):
    ORACLE_TABLE = "WC_GROUP"
    wc_group_id = models.BigIntegerField(unique=True)
    wc_group_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "wc_group"
        verbose_name = "Wc Group"


class WcItem(models.Model):
    ORACLE_TABLE = "WC_ITEM"
    wc_item_id = models.BigIntegerField(unique=True)
    wc_item_name = models.CharField(max_length=200, blank=True, default="")
    unit = models.CharField(max_length=20, blank=True, default="")
    wc_group_group_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        app_label = "factory"
        db_table = "wc_item"
        verbose_name = "Wc Item"


class ProdBr(models.Model):
    ORACLE_TABLE = "PROD_BR"
    pur_code = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "prod_br"
        verbose_name = "Prod Br"


class FacShift(models.Model):
    ORACLE_TABLE = "SHIFT"
    shift_id = models.BigIntegerField(unique=True)
    shift_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "shift"
        verbose_name = "Shift"


class PayShift(models.Model):
    """PAY_SHIFT: the shift names the production reports print (A / B / C)."""
    ORACLE_TABLE = "PAY_SHIFT"
    shift_id = models.BigIntegerField(null=True, blank=True)
    shift_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "pay_shift"
        verbose_name = "Pay Shift"


class ShiftIncharge(models.Model):
    ORACLE_TABLE = "SHIFT_INCHARGE"
    name = models.CharField(max_length=120, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "shift_incharge"
        verbose_name = "Shift Incharge"


class StGroup(models.Model):
    ORACLE_TABLE = "ST_GROUP"
    st_group_id = models.BigIntegerField(unique=True)
    group_name = models.CharField(max_length=50, blank=True, default="")
    group_code = models.CharField(max_length=10, blank=True, default="")

    class Meta:
        app_label = "factory"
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
        app_label = "factory"
        db_table = "st_group_item"
        verbose_name = "St Group Item"


class StUnitConvert(models.Model):
    ORACLE_TABLE = "ST_UNIT_CONVERT"
    st_unit_convert_id = models.BigIntegerField(unique=True)
    unit_name = models.CharField(max_length=50, blank=True, default="")
    convert_unit = models.CharField(max_length=50, blank=True, default="")
    convert_qty = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)

    class Meta:
        app_label = "factory"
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
        app_label = "factory"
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
        app_label = "factory"
        db_table = "st_location_item"
        verbose_name = "St Location Item"


class StSupplier(models.Model):
    ORACLE_TABLE = "ST_SUPPLIER"
    st_supplier_id = models.BigIntegerField(unique=True)
    supp_name = models.CharField(max_length=150, blank=True, default="")
    supp_address = models.CharField(max_length=200, blank=True, default="")
    supp_phone = models.CharField(max_length=100, blank=True, default="")
    supp_email = models.CharField(max_length=100, blank=True, default="")
    supp_web = models.CharField(max_length=100, blank=True, default="")
    # procurement Supplier List (Buyer_info.fmb): category, contacts, evaluation
    catagory_code = models.BigIntegerField(null=True, blank=True)
    fax = models.CharField(max_length=100, blank=True, default="")
    com_md = models.CharField(max_length=100, blank=True, default="")
    md_desi = models.CharField(max_length=100, blank=True, default="")
    md_mob = models.CharField(max_length=100, blank=True, default="")
    key_person = models.CharField(max_length=100, blank=True, default="")
    key_desi = models.CharField(max_length=100, blank=True, default="")
    key_per_mob = models.CharField(max_length=100, blank=True, default="")
    country = models.CharField(max_length=100, blank=True, default="")
    scope = models.CharField(max_length=200, blank=True, default="")
    cat_price = models.CharField(max_length=20, blank=True, default="")
    cat_qual = models.CharField(max_length=40, blank=True, default="")
    cat_del = models.CharField(max_length=40, blank=True, default="")

    class Meta:
        app_label = "factory"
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
        app_label = "factory"
        db_table = "sp_part_no"
        verbose_name = "Sp Part No"


class Dept(models.Model):
    ORACLE_TABLE = "DEPT"
    dept_id = models.BigIntegerField(unique=True)
    dept_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "dept"
        verbose_name = "Dept"


class Section(models.Model):
    ORACLE_TABLE = "SECTION"
    sec_id = models.BigIntegerField(unique=True)
    sec_name = models.CharField(max_length=50, blank=True, default="")
    dept_id_id = models.BigIntegerField(null=True, blank=True)

    class Meta:
        app_label = "factory"
        db_table = "section"
        verbose_name = "Section"


class Designation(models.Model):
    ORACLE_TABLE = "DESIGNATION"
    desig_id = models.BigIntegerField(unique=True)
    desig_name = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "designation"
        verbose_name = "Designation"


class FacLocation(models.Model):
    ORACLE_TABLE = "LOCATION"
    loc_id = models.BigIntegerField(unique=True)
    loc_name = models.CharField(max_length=50, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "location"
        verbose_name = "Location"


class FacParty(models.Model):
    ORACLE_TABLE = "PARTY"
    party_id = models.BigIntegerField(unique=True)
    name = models.CharField(max_length=150, blank=True, default="")
    email = models.CharField(max_length=100, blank=True, default="")
    addr = models.CharField(max_length=200, blank=True, default="")
    # merged from RC_PARTY_INFO, WC_PARTY and YS_PARTY
    phone = models.CharField(max_length=100, blank=True, default="")
    fax = models.CharField(max_length=100, blank=True, default="")
    web = models.CharField(max_length=100, blank=True, default="")

    class Meta:
        app_label = "factory"
        db_table = "party"
        verbose_name = "Party"

    def __str__(self):
        return self.name



# ============================================================== Procurement masters

class SuppCatagory(models.Model):
    ORACLE_TABLE = "SUPP_CATAGORY"
    catagory_code = models.BigIntegerField(unique=True)
    catagory_name = models.CharField(max_length=20, blank=True, default="")

    class Meta:
        app_label = "procurement"
        db_table = "supp_catagory"
        verbose_name = "Supp Catagory"


class CondEntry(models.Model):
    ORACLE_TABLE = "COND_ENTRY"
    cond_code = models.BigIntegerField(unique=True)
    cond_name = models.CharField(max_length=500, blank=True, default="")

    class Meta:
        app_label = "procurement"
        db_table = "cond_entry"
        verbose_name = "Cond Entry"


# the single lists under their plain names
Count = YarnCount
Supplier = StSupplier
Party = FacParty
CottonGroup = RcCottonGp


# audit columns (created_on, created_by, ip_address) on every model above - see core/audit.py
from core.audit import add_audit_fields  # noqa: E402
add_audit_fields(__name__)
