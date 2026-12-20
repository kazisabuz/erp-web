"""
Side menu = the Oracle Forms menu sms_menu2.mmb (Input Screen / Master Data / Reports).

Each item:  (label, target, oracle_name)
  target = "url:<url name>"  -> a screen already built in Django (args after a '|', e.g. "url:sales:do_new|credit")
           "/admin/..."      -> a plain link (master data lists)
           None              -> not migrated yet: opens the "coming soon" page, which names the Oracle form/report
Items with a list of children are sub-menus.
To move an item to a new screen later, just change its target here.
"""

INPUT_SCREEN = [
    ("PI Entry Screen", "url:sales:pi_new", "PI_ENTRY.fmx"),
    ("PI List", "url:sales:pi_list", ""),
    ("PI Audit Screen", "url:sales:screen_grid|pi_audit", "PI_AUDIT.fmx"),
    ("PI Status Screen", "url:sales:screen_grid|pi_status", "pi_status.fmx"),
    ("L/C Entry Screen", "url:sales:lc_new", "LC_ENTRY.fmx"),
    ("L/C List", "url:sales:lc_list", ""),
    ("L/c Audit Screen", "url:sales:screen_grid|lc_audit", "LC_AUDIT.fmx"),
    ("D/O Entry in Credit", "url:sales:do_new|credit", "CREDIT_DO_ENTRY.fmx"),
    ("Credit D/O List", "url:sales:do_list|credit", ""),
    ("D/O Entry in Cash", "url:sales:do_new|cash", "do_entry_CASH.fmx"),
    ("Cash D/O List", "url:sales:do_list|cash", ""),
    ("D/O Entry in export", "url:sales:do_new|export", "do_entry.fmx"),
    ("Export D/O List", "url:sales:do_list|export", ""),
    ("Adjustment D/O entry", "url:sales:do_list|adjust", "adj_do_entry.fmx"),
    ("Challan Entry", "url:sales:screen_new|challan", "hq_challan_entry.fmx"),
    ("Challan List", "url:sales:screen_list|challan", ""),
    ("Challan With Invoice Number", "url:sales:screen_grid|challan_bill", "CHALLAN_BILL.fmx"),
    ("Bill Entry Screen", "url:sales:screen_new|bill", "bill_enrty.fmx"),
    ("Bill List", "url:sales:screen_list|bill", ""),
    ("Bill of Exchange", "url:sales:screen_new|exchange", "exchange.fmx"),
    ("Bill of Exchange List", "url:sales:screen_list|exchange", ""),
    ("Production Planning", [
        ("Pre M/C Booking", "url:sales:screen_list|mcbk", "MC_BK_UP_UP.fmx"),
        ("Revised Pre M/C Booking", "url:sales:screen_list|rmcbk", "MCN_BK_REVS.fmx"),
        ("SKFL Pre M/C Booking", "url:sales:screen_list|skfl", "SKFL_MCN_BK.fmx"),
        ("Revised SKFL Pre M/C Booking", "url:sales:screen_list|rskfl", "skfl_mcn_bk_revs.fmx"),
        ("Production Per Day", "url:sales:screen_list|prod_day", "production_per_day.fmx"),
    ], ""),
    ("Buyer Documents Submission", "url:sales:screen_list|buyer_docs", "PEND_DOCS_ENTRY.fmx"),
    ("Bank Documents Submission", "url:sales:screen_list|bank_docs", "M_DOCS_ENTRY.fmx"),
    ("Realised Entry Form", "url:sales:screen_list|realised", "Relice_ENTRY.fmx"),
]

MASTER_DATA = [
    ("Company List", "/admin/core/companyinfo/", "company_info.fmx"),
    ("Employee List", "/admin/core/employee/", "EMPLOYEE_INFO.fmx"),
    ("Buyer List", "/admin/core/buyer/", "byer_inf.fmx"),
    ("Default Buyer List", "/admin/core/buyer/", "Defult_Buyer_entry.fmx"),
    ("Buyer Group", "/admin/core/groupinfo/", "group_name.fmx"),
    ("Bank List", "/admin/core/bank/", "BANK_INFO.fmx"),
    ("Count Group List", "/admin/core/countgroup/", "count_group.fmx"),
    ("Count List", "/admin/core/yarncount/", "COUNT_INFO.fmx"),
    ("Terms & Condition", "/admin/core/condinfo/", "condition.fmx"),
    ("D.O Number Settings", "/admin/core/donumbersetting/", ""),
]

REPORTS = [
    ("PI Statement", [
        ("Valid/Invalid PI Statement", None, "VALID_INVALID_PI_STAT_PR.fmx"),
        ("Valide/Invalide PI Statement (A Buyer)", None, "VALID_INVALID_BUYER_WS_PR.fmx"),
        ("Valide/Invalide PI Statement (A Count)", None, "VALID_INVALID_COUNT_WS_PR.fmx"),
        ("Bank Wise PI Statement", None, "BANK_WISE_PI.rep"),
        ("Bank Wise PI & Rcv.LC Statement", None, "total_bak_rep.rep"),
        ("Today PI (Without Revised)", None, "TO_DAY_PI.rep"),
        ("Count group Wise PI Summary", None, "count_group_fr"),
        ("Count group Wise PI Summary (without Rev.)", None, "count_group_up_fr"),
        ("Iss.PI & Rc. LC Status", None, "YEARLY_PI_STATUS_PR"),
        ("D.O. Status", None, "do_status_pr.fmx"),
        ("Trip Planner", None, "TRIP_PLANERS.fmx"),
        ("Payment Truker", None, "payment_truker_pr.fmx"),
    ], ""),
    ("Delivery Statement", [
        ("Yarn Delivery Statement", None, "Yarn_delivery_statement.rep"),
        ("Yarn Delivery Statement Upgrade", None, "lc_statment_lc_wise_pr.fmx"),
        ("Yarn Delivery Top Sheet", None, "Yarn_delivery_top_sheet.rep"),
        ("Yarn Delivery Top Sheet Upgrade", None, "lc_top_sheet_lc_wise_pr.fmx"),
        ("Delivery Statment Upgrade", None, "del_stat_pr_upgr.fmx"),
        ("Delivery Statement A Buyer", None, "del_state_pr"),
        ("Delivery Statement A Buyer with Invoice", None, "Buyer_wise_doc_rep_fr"),
        ("Delivery Statement Buyer Wise", None, "Del_statement_Buyer.rep"),
        ("Delivery Statement Count Wise", None, "Del_statement_Count.rep"),
        ("Delivery Summery Buyer Wise", None, "Del_buyer_by_count.rep"),
        ("Delivery Summery Buyer Wise Upgrade", None, "delivery_stat_buyr_wis_pr.fmx"),
        ("Buyer, Count & Company Wise Delivery Statement", None, "del_statment_pr.fmx"),
        ("Delivery Statement Yarn Group Wise", None, "DEL_STAT_CNT_GOUP_PR.fmx"),
        ("Delivery Summery by Challan", None, "CHALLAN_BY_DATE.rep"),
        ("Factory Dailly Challan", None, "DELIVERY_STATMENT_PR.fmx"),
        ("Employee wise Delivery", None, "emp_del_stat_PR.fmx"),
        ("Local Delivery Statement", None, "advance_del_local_pr"),
        ("Challan Cancle Statement", None, "challan_cancle_PR.fmx"),
        ("Challan Without Bill", None, "CHALLAN_WITHOUT_BILL.fmx"),
        ("Bill Statement", None, "Bill_statment_pr.fmx"),
        ("Monthly Sales Statement", None, "MONTHLY_SALES_STAT_PR.fmx"),
        ("Monthly Sales Statement Reconcilation", None, "monthly_stat_reconslation_pr.fmx"),
        ("Accounts Receivable", None, "ACCOUNT_RECEIVABLE.rdf"),
        ("Accounts Receivable Details", None, "accounts_receivable_details.fmx"),
        ("Pending Doc Statement", None, "DOC_DURATION.rep"),
        ("Booking Summery", None, "PROD_REPORT.rep"),
        ("Buyer Wise Booking", None, "buyer_wise_bk_summery.rep"),
    ], ""),
    ("L/C Statement", [
        ("L/c Statement", None, "LC_STATMENT_PR.fmx"),
        ("L/C Statement Upgrade", None, "LC_STATMENT_UP"),
        ("L/c Statement Count Wise", None, "lc_statment_count_wise_pr.fmx"),
        ("L/c Statement Details", None, "LC_STATMENT_DETAILS_PR.fmx"),
        ("L/c Statement Upgrade (Libor, Tenor)", None, "LC_STAT_LIBOR_TNR_PR.fmx"),
        ("LC Register Statement", None, "LC_register"),
        ("LC Statement Bank Wise", None, "LC_STAT_bank"),
    ], ""),
    ("Advance", [
        ("Advance Delivery Statement", None, "advance_del_statment_pr.fmx"),
        ("Advance Delivery Buyer Wise", None, "advance_del_statment_pr.fmx"),
        ("Advance Delivery (A Buyer)", None, "Adv_Del_Buyer_A.rep"),
        ("Advance Delivery (A Buyer by Count)", None, "Adv_Del_aBuyer_Count.rep"),
        ("Advance Adjustment Statement", None, "advance_ad_statment_pr"),
        ("Previous Advance Delivery Statement", None, "PREV_ADVANCE_DEL_STATMENT_PR.fmx"),
        ("Delivery Statement Replacement", None, "DelIvery_statement_rep.rep"),
        ("Employee Wise Advance", None, "advance_stat_PR.fmx"),
    ], ""),
    ("Bill", [
        ("Delivery Complete Without Bill", None, "DEL_COM_WITHOUT_BILL.rep"),
        ("Challan Without Bill", None, "CHALLAN_WITHOUT_BILL.rep"),
        ("L/c Without Bill", None, "LC_WITHOUT_BILL.rep"),
        ("L/c Without Bill Upgrade", None, "LC_WITHOUT_BILL_UP.rep"),
        ("Bill Statement", None, "BILL_statement_date.rep"),
        ("Delivery Schedule Statement", None, "delivery_schedule_NULL_buyer"),
        ("Delivery Schedule Statement Upgrade", None, "BUYER_WIS_LC_SHED_STAT"),
        ("L/c Statement With Count", None, "LC_STATEMENT_COUNT"),
        ("Challan Transfer", None, "Delivery_transfer_pr.fmx"),
    ], ""),
    ("Documents", [
        ("Delivery for Documents", None, "Awaiting_doc_receive.fmx"),
        ("Party Acceptance Report", None, "doc_receive_fr.fmx"),
        ("Payment Due Report", None, "awaiting_bank_doc_fr.fmx"),
        ("Document Submission Report (A Buyer)", None, "DOC_PEND_BUYR_PR.fmx"),
        ("Document Submission Report (A Employee)", None, "Doc_sub_statement_person.rep"),
        ("Documents Receive from Bank (date between)", None, "bank_mat_del_fr.fmx"),
        ("Buyer Wise Acceptance", None, "PAYMENT_del_fr.fmx"),
        ("Bank Wise Acceptance", None, "FINAL_PAYMENT_del_fr.fmx"),
        ("Monthly Document Receive Statement", None, "monthly_doc_receive.fmx"),
        ("Buyer Profile Report", None, "BUYR_profile_PR.fmx"),
        ("All Acceptance Delay Statement", None, "all_doc_fr.fmx"),
        ("Bank Wise Panding Documents Statement", None, "BANK_WISE_Pending_PR.fmx"),
        ("Pending Delivery Complete Date Entry", None, "pending_del_com_date.rep"),
        ("L/C Realised Statement Report", None, "LC_STATMENT_RELIACE.fmx"),
    ], ""),
    ("DO Report", [
        ("Credit DO Report", None, "Adv_do_FORM"),
        ("Cash DO Report", None, "cash_do_rep_fr"),
        ("Export DO Report", None, "do_report_FORM"),
    ], ""),
    ("Delivery Outstanding", [
        ("Delivery Outstanding Upgrade", None, "daily_del_statment_pr_up"),
    ], ""),
    ("SKFL", [
        ("Requisition Statement", None, "skfl_req_stat_count_wise_pr.fmx"),
        ("Count Wise Outstanding Balance", None, "SKFL_OUTSTANDING.rep"),
        ("Delivry Statement", None, "skfl_del_stat_pr.fmx"),
        ("ISO Doc Receive", None, "ISO_DOC_RCV.rep"),
        ("ISO Bank Accep", None, "ISO_DOC_ACCP.rep"),
        ("ISO Bank Payment", None, "ISO_PAY_RCV.rep"),
    ], ""),
    ("MIS Report", [
        ("Count Wise PI /Del/Stock", None, "Mis_rep_fr"),
    ], ""),
    ("Master Report", [
        ("Buyer Nature Report", None, "Buyer_Nature_FORM"),
        ("Buyer invite", None, "invite.rep"),
        ("Commercial Person", None, "Com_Mamun_rep.rep"),
    ], ""),
]

MENU = [
    ("Input Screen", "fas fa-keyboard", INPUT_SCREEN),
    ("Master Data", "fas fa-database", MASTER_DATA),
    ("Reports", "fas fa-chart-bar", REPORTS),
]


def _resolve(target, label, oracle):
    from urllib.parse import urlencode

    from django.urls import NoReverseMatch, reverse
    if target is None:
        return reverse("coming_soon") + "?" + urlencode({"t": label, "f": oracle}), True
    if target.startswith("url:"):
        name, _, arg = target[4:].partition("|")
        try:
            return reverse(name, args=[arg] if arg else None), False
        except NoReverseMatch:
            return reverse("coming_soon") + "?" + urlencode({"t": label, "f": oracle}), True
    return target, False


def build(items):
    out = []
    for label, target, oracle in items:
        if isinstance(target, list):
            out.append({"label": label, "children": build(target)})
        else:
            url, soon = _resolve(target, label, oracle)
            out.append({"label": label, "url": url, "soon": soon, "oracle": oracle})
    return out


def menu_tree():
    return [{"label": label, "icon": icon, "children": build(items)} for label, icon, items in MENU]
