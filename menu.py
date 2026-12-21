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
    ("Company", "url:sales:screen_list|company", "company_info.fmx"),
    ("Employee", "url:sales:screen_grid|employee", "EMPLOYEE_INFO.fmx"),
    ("Buyer", "url:sales:screen_list|buyer", "byer_inf.fmx"),
    ("Default Buyer (Nego Bank)", "url:sales:screen_grid|default_buyer", "Defult_Buyer_entry.fmx"),
    ("Buyer Group", "url:sales:screen_grid|buyer_group", "group_name.fmx"),
    ("Bank", "url:sales:screen_list|bank", "BANK_INFO.fmx"),
    ("Bank Type", "url:sales:screen_grid|bank_type", "BANK_INFO.fmx"),
    ("Count Group", "url:sales:screen_grid|count_group", "count_group.fmx"),
    ("Count", "url:sales:screen_list|count", "COUNT_INFO.fmx"),
    ("Terms & Condition", "url:sales:screen_grid|terms", "condition.fmx"),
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

def _report_key(path):
    import re
    return re.sub(r"[^a-z0-9]+", "_", path.lower()).strip("_")[:60]


def _link_reports(items, path=""):
    """Reports items -> the web report page (sales/report_defs.json has one entry per item, key = menu path)."""
    out = []
    for it in items:
        label, target = it[0], it[1]
        rest = list(it[2:])
        full = f"{path} > {label}" if path else label
        if isinstance(target, list):
            out.append((label, _link_reports(target, full), *rest))
        elif target is None:
            out.append((label, f"url:sales:report|{_report_key(full)}", *rest))
        else:
            out.append(it)
    return out


REPORTS = _link_reports(REPORTS)

# ---------------------------------------------------------------------------
# Factory Module = the Oracle menu s_erp_menu.mmb (D:\s_erp). One sub-menu per module (the MODULE_NAME the
# Oracle menu checked for user rights), each split into Setup / Entry Forms / Reports.
# None = not converted yet (opens "coming soon" with the Oracle form name).
FACTORY = [
    ("Raw Cotton Store", [
        ("Setup", [
            ('Cotton Name Information', None, 'ITEM_INFO.fmx'),
            ('Supplier Information', None, 'supplier_info.fmx'),
            ('Party Information', None, 'PARTY_INFO.fmx'),
            ('Buyer Info', None, 'buyer_INFO.fmx'),
            ('Actual Landed Weight Entry', None, 'landed_info.fmx'),
        ], ""),
        ("Entry Forms", [
            ('Raw Cotton Purchase/Opening', None, 'rcv_info.fmx'),
            ('Rest of Raw Cotton Purchase', None, 'REST_RAW_COTTON_PURCHASE.fmx'),
            ('Raw Cotton Sales', None, 'sales_info_store.fmx'),
            ('Raw Cotton Issue', None, 'issu.fmx'),
            ('Invisible Loss Entry', None, 'invisable_loss.fmx'),
            ('Weight Gain', None, 'weight_gain.fmx'),
            ('Raw Cotton DO', None, 'raw_cotton_do.fmx'),
            ('Raw Cotton Sale D.O.', None, 'sales_info.fmx'),
        ], ""),
        ("Reports", [
            ('Raw Cotton Purchase Register', None, 'RCV_REG_FORM.fmx'),
            ('Raw Cotton Consumption Register', None, 'ISSUE_REG_FORM.fmx'),
            ('Raw Cotton Sales Register', None, 'sales_REG_FORM.fmx'),
            ('Raw Cotton Stock Register', None, 'storage_from.fmx'),
            ('Raw Cotton Stock Register (unit wise)', None, 'storage_from_unit.fmx'),
            ('Blow Room Mixing Monthly', None, 'MONTHLY_BLRM_MIX.fmx'),
            ('Raw Cotton Short Stock Register', None, 'storage_from_updt.fmx'),
            ('Raw Cotton Stock Summarise', None, 'RAW_STORAGE_FROM_SUM.fmx'),
            ('Blow Room Mixing Date Between', None, 'DATEWS_BLRM_MIXING_FRM.fmx'),
            ('Date Wise D.O.', None, 'date_wise_do.fmx'),
        ], ""),
    ], ""),
    ("Waste Cotton", [
        ("Setup", [
            ('Cotton Name Information', None, 'ITEM_INFO.fmx'),
            ('Supplier Information', None, 'supplier_info.fmx'),
            ('Party Information', None, 'party_info.fmx'),
        ], ""),
        ("Entry Forms", [
            ('Waste Cotton Receive From Mill', None, 'rcv.fmx'),
            ('Waste Cotton Purchase', None, 'purches.fmx'),
            ('Waste Cotton D.O.', None, 'wast_do.fmx'),
            ('Waste Cotton Sales', None, 'wast_sales_store.fmx'),
            ('Waste Cotton Weight Gain', None, 'wt_gain.fmx'),
            ('Waste Cotton Issue', None, 'issue_unit_wise.fmx'),
            ('Waste Cotton Sales D.O.', None, 'sales.fmx'),
        ], ""),
        ("Reports", [
            ('Waste Cotton Receive Register (matrix)', None, 'WAST_COTTON_RECEIVE1.fmx'),
            ('Waste Cotton Receive Report', None, 'WAST_COTTON_RCV_FORM.fmx'),
            ('Waste Cotton Purchase Report', None, 'WAST_COTTON_purchase_NORMAL_FORM.fmx'),
            ('Waste Cotton Issue Report', None, 'WAST_COTTON_ISSUE_NORMAL_FORM.fmx'),
            ('Waste Cotton Sales', None, 'WAST_COTTON_SALES_NORMAL_FORM.fmx'),
            ('Rotor Mixing', None, 'ROTTOR_MIXING_RP_FORM.fmx'),
            ('Waste Cotton Receive From Mill (Normal)', None, 'WAST_COTTON_RCV_NORMAL_FORM.fmx'),
            ('Daily Waste Cotton Stock Report', None, 'storage_from.fmx'),
            ('Monthly Waste Cotton Report', None, 'monthly_wast_cotton_rp.fmx'),
            ('Waste Cotton Damage Stock Report', None, 'damage_from.fmx'),
            ('Date Wise D.O. Display', None, 'date_wise_do.fmx'),
        ], ""),
    ], ""),
    ("Yarn Store", [
        ("Setup", [
            ('Count Information', None, 'Prod_Count_Entry.fmx'),
            ('Party Name', None, 'Party_Entry.fmx'),
        ], ""),
        ("Entry Forms", [
            ('Receive Entry', None, 'Receive_Entry.fmx'),
            ('Sales Entry', None, 'Sales_Entry_store.fmx'),
            ('Return Entry', None, 'Return_Entry.fmx'),
            ('Replacement', None, 'YARN_REPLACE.fmx'),
            ('Compensation', None, 'COMPANSATION.fmx'),
            ('Recon/Damage', None, 'RECONE.fmx'),
            ('Sample Entry', None, 'SAMPLE_ENTRY.fmx'),
            ('Replacement (Without Sales)', None, 'NO_SALES_YARN_REPLACE.fmx'),
            ('Add Deduct Entry', None, 'add_deduct.fmx'),
            ('Yarn Sales D.O.', None, 'Sales_Entry.fmx'),
        ], ""),
        ("Reports", [
            ('Register Report', None, 'Register_Report.fmx'),
            ('Yarn Stock', None, 'YS_STOCK_PRM.fmx'),
            ('Yarn Details Stock Without Lot', None, 'YS_STOCK_PRM_NO_LOT.fmx'),
            ('Yarn All Delivery Date Between', None, 'YS_DEL_MATRIX_PRM.fmx'),
            ('Monthly Yarn Delivery (Party & Count)', None, 'para_monthly_yarn_del.fmx'),
            ('Monthly All Countwise Delivery', None, 'para_monthly_yarn_del_all.fmx'),
            ('Without Lot Wise Stock', None, 'YS_STOCK_PRM_ALL.fmx'),
            ('Lot Wise Stock', None, 'LOT_wis_YS_STOCK_PRM_ALL.fmx'),
            ('Count History', None, 'LOT_wis_YS_STOCK_PRM_item_wise.fmx'),
            ('Date Wise D. O. Report', None, 'date_wise_do.fmx'),
            ('Group Item Information', None, 'Party_List_report.rep'),
            ('Count', None, 'prd_count.rep'),
            ('Party Status', None, 'YS_PARTY_STAT.fmx'),
            ('Rest of D.O.', None, 'rest_of_do.fmx'),
        ], ""),
    ], ""),
    ("Production", [
        ("Setup", [
            ('Count Information', None, 'prod_count.fmx'),
            ('Count Information (BDR)', None, 'BDR_PROD_COUNT_ENTRY.fmx'),
            ('Interruption Purpose', None, 'Prod_intarup_Entry.fmx'),
            ('Shift Incharge', None, 'prod_shift_incharge.fmx'),
        ], ""),
        ("Entry Forms", [
            ('Production', None, 'prod_production.fmx'),
            ('Daily Production', None, 'bdr_production.fmx'),
        ], ""),
        ("Reports", [
            ('Daily Production Report', None, 'para_daily_production.fmx'),
            ('Monthly Production Report', None, 'para_monthly_production.fmx'),
            ('Yearly Production Report', None, 'para_yearly_production.fmx'),
            ('Date Wise Production (Type)', None, 'type_para_daily_production.fmx'),
            ('Monthly Production (Type)', None, 'para_type_monthly_production.fmx'),
            ('Yearly Production (Type)', None, 'para_type_yearly_production.fmx'),
            ('Daily Ring / Rotor Production', None, 'para_ring_production.fmx'),
            ('Daily Finishing Production', None, 'para_finishing_production.fmx'),
            ('Daily Production (All)', None, 'para_rng_fns_rt_production.fmx'),
        ], ""),
    ], ""),
    ("Spare Parts", [
        ("Setup", [
            ('Unit Convert', None, 'sp_convert_unit.fmx'),
            ('Store Location', None, 'sp_location_name.fmx'),
            ('Items Locations', None, 'location_setup.fmx'),
            ('Supplier Name Entry', None, 'supplier.fmx'),
            ('Items Part No', None, 'sp_part_no.fmx'),
            ('Group Wise Item Entry', None, 'sp_group_item.fmx'),
            ('Opening Balance', None, 'sp_opbal.fmx'),
            ('Opening Search', None, 'OPENING_SEARCH.fmx'),
            ('Module Related Employee', None, 'sp_user_info.fmx'),
        ], ""),
        ("Entry Forms", [
            ('Spare Parts Stock', None, 'SPARE_STOCK.fmx'),
            ('Requisition Entry', None, 'sp_req.fmx'),
            ('Purchase Entry', None, 'sp_purchase.fmx'),
            ('Issue Entry', None, 'sp_issue2.fmx'),
            ('Return Entry', None, 'sp_return.fmx'),
            ('General Gate Pass', None, 'SP_GATE_PASS.fmx'),
        ], ""),
        ("Reports", [
            ('Requisition Register (Date Wise)', None, 'para_sp_req_date.fmx'),
            ('Requisition Register (Group Wise)', None, 'para_sp_req_group.fmx'),
            ('Purchase Report (Memo No. Wise)', None, 'para_sp_purchase_mrr.fmx'),
            ('Purchase Register (Date Wise)', None, 'para_sp_purchase_date.fmx'),
            ('Purchase Register (Group Wise)', None, 'para_sp_purchase_group.fmx'),
            ('Issue Register (Date Wise)', None, 'para_sp_issue_date_wise.fmx'),
            ('Issue Register (Group Wise)', None, 'para_sp_issue_date_group.fmx'),
            ('Return Register (Date Wise)', None, 'para_sp_return_date.fmx'),
            ('Stock Report (Item Wise)', None, 'para_sp_item_stock.fmx'),
            ('Stock Report Item Wise All', None, 'para_sp_item_stock_all.fmx'),
            ('Stock Report Group Wise', None, 'para_sp_group_stock.fmx'),
            ('Group Item Information Report', None, 'st_group_item_info.rep'),
        ], ""),
    ], ""),
]

MENU = [
    ("Input Screen", "fas fa-keyboard", INPUT_SCREEN),
    ("Master Data", "fas fa-database", MASTER_DATA),
    ("Reports", "fas fa-chart-bar", REPORTS),
    ("Factory Module", "fas fa-industry", FACTORY),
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
