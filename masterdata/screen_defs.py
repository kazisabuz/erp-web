"""
Master Data: the single entry form of every master list (all modules).

* Count, Supplier, Bank, Buyer, Party and Cotton Group are ONE list each (masterdata/models.py); the old
  per-module forms (factory count, raw cotton / waste cotton / spare parts supplier, procurement bank,
  raw cotton buyer, the three party forms, the planning cotton group) were removed.
* Every master form is put in the "Master Data" group here; the module menus no longer have Setup forms.
"""
# the forms this module changes must be registered first, whichever module is imported first
# (sales/report_views.py imports this before sales/screen_views.py has loaded the head office forms)
from factory.screen_defs import PROD_TYPES, _setup
from procurement import screen_defs as _procurement_screens  # noqa: F401
from sales import master_defs as _sales_masters  # noqa: F401
from sales import screen_defs as _sales_screens  # noqa: F401
from sales import screens as S
from sales.screens import next_number, register

from . import models as M

MD = "Administration · Master Data"


# ---------------------------------------------------------------- Count: export (COUNT) + yarn store / production
count = S.get("count")
count.title = "Count Information"
count.oracle = "count_info.fmx / Prod_Count_Entry.fmx"
count.fields = count.fields + ["prod_type", "prod_sub_type", "lbs_op_bal", "pkt_op_bal", "kg_op_bal"]
count.labels = {**count.labels, "prod_type": "Yarn Type", "prod_sub_type": "Sub Type", "lbs_op_bal": "Opening Lbs",
                "pkt_op_bal": "Opening Pkt", "kg_op_bal": "Opening Kg"}
count.choices = {**count.choices, "prod_type": PROD_TYPES, "prod_sub_type": ["EXPORT", "LOCAL"]}
count.layout = count.layout + [{
    "title": "Yarn Store / Production", "icon": "fas fa-warehouse",
    "help": "the same count is used in PI, yarn store and production",
    "fields": [("prod_type", 4), ("prod_sub_type", 4), ("lbs_op_bal", 4), ("pkt_op_bal", 4), ("kg_op_bal", 4)]}]
# the yarn store / production id of a new count (PROD_COUNT_ID := MAX+1)
count.numbers = {**count.numbers, "prod_count_id": lambda o: next_number(M.Count, "prod_count_id")}
count.list_columns = count.list_columns + [("Yarn Type", "prod_type")]

# yarn store / production pick the head office count: show the head office count code and name
# (the entries still store PROD_COUNT_ID, the count's factory id, as in Oracle)
S.LOVS["ys_count"] = lambda: [
    (str(c.prod_count_id), f"{c.count_code} - {c.count_name}{'  (' + c.prod_type + ')' if c.prod_type else ''}")
    for c in M.Count.objects.exclude(prod_count_id=None).order_by("count_name")]

# ---------------------------------------------------------------- Bank: export / L/C + procurement
bank = S.get("bank")
bank.oracle = "BANK_INFO.fmx / Bank_info.fmx"
bank.fields = bank.fields + ["contruct_no", "email", "fax", "web_site", "account_name", "acc_no"]
bank.labels = {**bank.labels, "contruct_no": "Contact No", "email": "E-mail", "fax": "Fax", "web_site": "Web Site",
               "account_name": "Account Name", "acc_no": "Account No"}
bank.layout = bank.layout + [{
    "title": "Contact & Account", "icon": "fas fa-address-card",
    "help": "account of the company in this bank (procurement L/C)",
    "fields": [("contruct_no", 4), ("email", 4), ("fax", 4), ("web_site", 6), ("account_name", 6), ("acc_no", 6)]}]

# ---------------------------------------------------------------- Buyer: export + raw cotton buyers
buyer = S.get("buyer")
buyer.oracle = "byer_inf.fmx / buyer_INFO.fmx"
# the raw cotton id of a new buyer (BUYER_ID := MAX+1), so every buyer can be picked in the raw cotton forms
buyer.numbers = {**buyer.numbers, "buyer_id": lambda o: next_number(M.Buyer, "buyer_id")}

# ---------------------------------------------------------------- Party: raw cotton + waste cotton + yarn
register(_setup("party", "Party Information", "PARTY_INFO.fmx / party_info.fmx / Party_Entry.fmx", M.Party,
                ["name", "addr", "phone", "fax", "email", "web"],
                {"name": "Party Name", "addr": "Address", "phone": "Phone", "fax": "Fax", "email": "E-mail",
                 "web": "Web Site"}, number="party_id", icon="fas fa-handshake", group=MD))

# ---------------------------------------------------------------- Cotton group: raw cotton + procurement planning
S.get("rc_cotton_gp").title = "Cotton Group"

# ---------------------------------------------------------------- all master forms in one group
MASTER_KEYS = [
    "company", "employee", "sp_user",
    "bank_type", "bank", "default_buyer",
    "buyer_group", "buyer",
    "pr_supp_cat", "pr_supplier",
    "party",
    "count_group", "count",
    "rc_cotton_gp", "rc_item", "rc_godown",
    "wc_group", "wc_item",
    "sp_group", "sp_item", "sp_part_no", "sp_unit", "sp_location", "sp_location_item",
    "prod_shift", "prod_pay_shift", "prod_shift_incharge", "prod_br",
    "terms", "pr_condition",
]
for _k in MASTER_KEYS:
    S.get(_k).group = MD
