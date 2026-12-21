"""
Master data entry screens (Oracle menu > Master Data), described for the screen engine (sales/screens.py).

Oracle logic ported:
  PRE-INSERT  code := NVL(MAX(TO_NUMBER(code)),0)+1   (BUYER, BANK, COUNT, EMPLOYEE, COUNT_GROUP, GROUP_INFO)
  POST-CHANGE group / bank type / count group names shown from their code (lists show "name (code)")
  Delete      refused when the record is used elsewhere (PI, L/C, D.O ... keep their codes)
"""
from core import models as M

from .screens import Child, Screen, next_code, next_number, register

MD = "Master Data"


def _bank_name(code):
    return M.Bank.objects.filter(bank_code=code).values_list("bank_name", flat=True).first() or ""


def _group_name(code):
    return M.GroupInfo.objects.filter(gp_code=code).values_list("gp_name", flat=True).first() or "" if code else ""


def _count_group(code):
    return M.CountGroup.objects.filter(cnt_gp_code=code).values_list("name", flat=True).first() or "" if code else ""

# ---------------------------------------------------------------- Company (company_info.fmx)
register(Screen(
    key="company", title="Company Information", oracle="company_info.fmx", model=M.CompanyInfo,
    fields=["com_name", "comp_sort", "com_id", "address", "phone", "fax", "email", "fac_addr", "fac_phone", "fac_email"],
    labels={"com_name": "Company Name", "comp_sort": "Short Name", "com_id": "Company ID", "address": "Head Office Address",
            "phone": "Phone", "fax": "Fax", "email": "E-mail", "fac_addr": "Factory Address", "fac_phone": "Factory Phone",
            "fac_email": "Factory E-mail"},
    required=["com_name", "comp_sort"],
    icon="fas fa-building", group=MD, heading=lambda o: o.com_name or o.comp_sort,
    layout=[
        {"title": "Identity", "icon": "fas fa-id-badge", "help": "short name = company code on PI, L/C, D.O",
         "fields": [("com_name", 8), ("comp_sort", 4), ("com_id", 4)]},
        {"title": "Head Office", "icon": "fas fa-city",
         "fields": [("address", 12), ("phone", 4), ("fax", 4), ("email", 4)]},
        {"title": "Factory", "icon": "fas fa-industry",
         "fields": [("fac_addr", 12), ("fac_phone", 6), ("fac_email", 6)]},
    ],
    summary=lambda o: [("Short name", o.comp_sort), ("Phone", o.phone), ("E-mail", o.email),
                       ("PIs", M.PiMaster.objects.filter(company_name=o.comp_sort).count())],
    list_columns=[("Short Name", "comp_sort"), ("Company Name", "com_name"), ("Phone", "phone"), ("E-mail", "email")],
    search=["com_name__icontains", "comp_sort__icontains"], order=["comp_sort"],
    note="Short name is the company code used on PI, L/C, D.O and in D.O number settings",
))

# ---------------------------------------------------------------- Employee (EMPLOYEE_INFO.fmx)
register(Screen(
    key="employee", title="Employee Information", oracle="EMPLOYEE_INFO.fmx", model=M.Employee, mode="grid",
    fields=["emp_name"], labels={"emp_name": "Employee Name"}, required=["emp_name"],
    numbers={"emp_code": lambda o: next_code(M.Employee, "emp_code")},
    grid_readonly=[("Code", lambda o: o.emp_code)], grid_extra=5,
    grid_filters=[("q", "Name", ["emp_name__icontains", "emp_code"], "search")],
    order=["emp_name"], note="the code is given on save", icon="fas fa-users", group=MD,
))

# ---------------------------------------------------------------- Buyer (byer_inf.fmx)
register(Screen(
    key="buyer", title="Buyer Information", oracle="byer_inf.fmx", model=M.Buyer,
    fields=["buyer_name", "gp_code", "buyer_address", "buyer_address1", "buyer_address2", "buyer_tel", "buyer_tel1",
            "fax_no", "buyer_email", "buyer_email1", "cont_preson", "cont_person1", "empname", "com_person",
            "trader_person", "default_nego_bank", "buyer_remark"],
    labels={"buyer_name": "Buyer Name", "gp_code": "Buyer Group", "buyer_address": "Address", "buyer_address1": "Address 2",
            "buyer_address2": "Address 3", "buyer_tel": "Phone", "buyer_tel1": "Phone 2", "fax_no": "Fax",
            "buyer_email": "E-mail", "buyer_email1": "E-mail 2", "cont_preson": "Contact Person",
            "cont_person1": "Contact Person 2", "empname": "Marketing Person", "com_person": "Commercial Person",
            "trader_person": "Trader Person", "default_nego_bank": "Default Nego Bank", "buyer_remark": "Remarks"},
    lov={"gp_code": "group", "empname": "employee_name", "com_person": "employee_name"},
    required=["buyer_name"],
    icon="fas fa-user-tie", group=MD, heading=lambda o: o.buyer_name,
    layout=[
        {"title": "Buyer", "icon": "fas fa-id-badge", "fields": [("buyer_name", 8), ("gp_code", 4)]},
        {"title": "Address", "icon": "fas fa-map-marked-alt",
         "fields": [("buyer_address", 12), ("buyer_address1", 6), ("buyer_address2", 6)]},
        {"title": "Contact", "icon": "fas fa-address-book",
         "fields": [("cont_preson", 6), ("cont_person1", 6), ("buyer_tel", 4), ("buyer_tel1", 4), ("fax_no", 4),
                    ("buyer_email", 6), ("buyer_email1", 6)]},
        {"title": "Sales & Banking", "icon": "fas fa-handshake", "help": "nego bank is filled on new PIs",
         "fields": [("empname", 4), ("com_person", 4), ("trader_person", 4), ("default_nego_bank", 8)]},
        {"title": "Remarks", "icon": "fas fa-sticky-note", "help": "shown on PI entry for this buyer",
         "fields": [("buyer_remark", 12)]},
    ],
    summary=lambda o: [("Group", _group_name(o.gp_code)), ("Marketing", o.empname),
                       ("Default nego bank", _bank_name(o.default_nego_bank_id)),
                       ("PIs", M.PiMaster.objects.filter(buyer_id=o.buyer_code).count()),
                       ("L/Cs", M.LcMaster.objects.filter(buyer_id=o.buyer_code).count())],
    key_field="buyer_code", key_label="Buyer Code", new_key=lambda o: next_code(M.Buyer, "buyer_code"),
    list_columns=[("Code", "buyer_code"), ("Buyer Name", "buyer_name"), ("Phone", "buyer_tel"),
                  ("Marketing Person", "empname"), ("Default Nego Bank", lambda o: o.default_nego_bank.bank_name
                                                    if o.default_nego_bank else "")],
    search=["buyer_name__icontains", "buyer_code", "empname__icontains", "com_person__icontains"],
    order=["buyer_name"],
))

# ---------------------------------------------------------------- Default Buyer (Defult_Buyer_entry.fmx)
register(Screen(
    key="default_buyer", title="Default Buyer (Nego Bank)", oracle="Defult_Buyer_entry.fmx", model=M.Buyer, mode="grid",
    fields=["default_nego_bank"], labels={"default_nego_bank": "Default Nego Bank"},
    grid_readonly=[("Code", lambda o: o.buyer_code), ("Buyer Name", lambda o: o.buyer_name)],
    grid_filters=[("q", "Buyer", ["buyer_name__icontains", "buyer_code"], "search"),
                  ("bank", "Bank code", "default_nego_bank__bank_code", "text")],
    order=["buyer_name"],
    note="new PIs take the nego bank from here", icon="fas fa-handshake", group=MD,
))

# ---------------------------------------------------------------- Buyer Group (group_name.fmx)
register(Screen(
    key="buyer_group", title="Buyer Group", oracle="group_name.fmx", model=M.GroupInfo, mode="grid",
    fields=["gp_name"], labels={"gp_name": "Group Name"}, required=["gp_name"],
    # SELECT NVL(MAX(GROUP_INFO.GP_CODE),1) + 1 FROM GROUP_INFO
    numbers={"gp_code": lambda o: max(1, (M.GroupInfo.objects.exclude(gp_code=None)
                                          .order_by("-gp_code").values_list("gp_code", flat=True).first() or 1)) + 1},
    grid_readonly=[("Code", lambda o: o.gp_code)], grid_extra=5,
    grid_filters=[("q", "Name", ["gp_name__icontains"], "search")], order=["gp_name"],
    icon="fas fa-object-group", group=MD, note="the code is given on save",
))

# ---------------------------------------------------------------- Bank (BANK_INFO.fmx) + bank types
register(Screen(
    key="bank", title="Bank Information", oracle="BANK_INFO.fmx", model=M.Bank,
    fields=["bank_name", "branch_name", "bank_short_name", "bank_type_code", "swift_cd", "bank_address", "bank_address1"],
    labels={"bank_name": "Bank Name", "branch_name": "Branch", "bank_short_name": "Short Name", "bank_type_code": "Bank Type",
            "swift_cd": "SWIFT Code", "bank_address": "Address", "bank_address1": "Address 2"},
    lov={"bank_type_code": "bank_type"}, required=["bank_name"],
    icon="fas fa-university", group=MD, heading=lambda o: f"{o.bank_name}{', ' + o.branch_name if o.branch_name else ''}",
    layout=[
        {"title": "Bank", "icon": "fas fa-university",
         "fields": [("bank_name", 8), ("bank_short_name", 4), ("branch_name", 6), ("bank_type_code", 6)]},
        {"title": "Address & SWIFT", "icon": "fas fa-map-marker-alt",
         "fields": [("bank_address", 12), ("bank_address1", 12), ("swift_cd", 6)]},
    ],
    summary=lambda o: [("Short name", o.bank_short_name), ("SWIFT", o.swift_cd),
                       ("Default bank of buyers", M.Buyer.objects.filter(default_nego_bank_id=o.bank_code).count()),
                       ("PIs (L/C bank)", M.PiMaster.objects.filter(bank_id=o.bank_code).count())],
    key_field="bank_code", key_label="Bank Code", new_key=lambda o: next_code(M.Bank, "bank_code"),
    list_columns=[("Code", "bank_code"), ("Bank Name", "bank_name"), ("Branch", "branch_name"),
                  ("Short Name", "bank_short_name"), ("SWIFT", "swift_cd")],
    search=["bank_name__icontains", "branch_name__icontains", "bank_short_name__icontains", "bank_code", "swift_cd__icontains"],
    order=["bank_name", "branch_name"],
))
register(Screen(
    key="bank_type", title="Bank Type", oracle="BANK_INFO.fmx (BANK_TYPE list)", model=M.BankTypeInfo, mode="grid",
    fields=["bank_type_code", "bank_type_name"], labels={"bank_type_code": "Code", "bank_type_name": "Bank Type"},
    required=["bank_type_code", "bank_type_name"], grid_extra=3, order=["bank_type_code"],
    icon="fas fa-tags", group=MD,
    grid_filters=[("q", "Name", ["bank_type_name__icontains"], "search")],
))

# ---------------------------------------------------------------- Count Group (count_group.fmx)
register(Screen(
    key="count_group", title="Count Group", oracle="count_group.fmx", model=M.CountGroup, mode="grid",
    fields=["name"], labels={"name": "Group Name"}, required=["name"],
    numbers={"cnt_gp_code": lambda o: next_number(M.CountGroup, "cnt_gp_code")},   # NVL(MAX(CNT_GP_CODE),0)+1
    grid_readonly=[("Code", lambda o: o.cnt_gp_code)], grid_extra=5,
    grid_filters=[("q", "Name", ["name__icontains"], "search")], order=["name"],
    icon="fas fa-th-large", group=MD, note="the code is given on save",
))

# ---------------------------------------------------------------- Count (count_info.fmx: COUNT + MCN_PROD)
register(Screen(
    key="count", title="Count Information", oracle="count_info.fmx", model=M.YarnCount,
    fields=["count_name", "count_details", "cnt_gp_code", "hs_code"],
    labels={"count_name": "Count Name", "count_details": "Count Details", "cnt_gp_code": "Count Group", "hs_code": "HS Code"},
    lov={"cnt_gp_code": "count_group"}, required=["count_name"],
    icon="fas fa-tag", group=MD, heading=lambda o: o.count_name,
    layout=[{"title": "Yarn Count", "icon": "fas fa-tag",
             "fields": [("count_name", 6), ("cnt_gp_code", 6), ("count_details", 12), ("hs_code", 6)]}],
    summary=lambda o: [("Group", _count_group(o.cnt_gp_code)), ("HS code", o.hs_code),
                       ("PI lines", M.PiDetail.objects.filter(yarn_count_id=o.count_code).count())],
    key_field="count_code", key_label="Count Code", new_key=lambda o: next_code(M.YarnCount, "count_code"),
    children=[Child(M.McnProd, "comps", "Composition (MCN_PROD)", parent_key="count_code", link="count_code",
                    fields=["comp_name"], labels={"comp_name": "Composition"}, auto_id="comp_id", extra=3)],
    list_columns=[("Code", "count_code"), ("Count Name", "count_name"), ("Details", "count_details"),
                  ("Group", lambda o: M.CountGroup.objects.filter(cnt_gp_code=o.cnt_gp_code)
                   .values_list("name", flat=True).first() or ""), ("HS Code", "hs_code")],
    search=["count_name__icontains", "count_details__icontains", "count_code", "hs_code__icontains"],
    order=["count_name"], delete_children=True,
))

# ---------------------------------------------------------------- Terms & Condition (condition.fmx)
register(Screen(
    key="terms", title="Terms & Condition", oracle="condition.fmx", model=M.CondInfo, mode="grid",
    fields=["con_discr", "stat"], labels={"con_discr": "Condition", "stat": "Show on PI"},
    choices={"stat": [("Y", "Y - print on PI"), ("N", "N")]}, required=["con_discr"], grid_extra=3,
    grid_filters=[("q", "Text", ["con_discr__icontains"], "search")], order=["pk"],
    note="conditions with Y are printed on the PI", icon="fas fa-file-contract", group=MD,
))
