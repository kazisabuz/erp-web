"""
Side menu: Commercial (sms_menu2.mmb Input Screen + Reports), Factory Module, Procurement;
Master Data of all modules is under the Administration header (ADMINISTRATION, with Users & Access).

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

# One place for every master table of every module, numbered in the order they are set up:
# group first, then the items of the group. Master forms are ONLY here (not in the module menus);
# count, supplier, bank, buyer, party and cotton group are one list each (masterdata/models.py).
MASTER_DATA_SECTIONS = [
    # company, employee, department, section, designation, unit: one list each, kept in HRM
    ("1. Company & Employee (HRM)", "fas fa-building", [
        ("1.1 Company", "url:sales:screen_grid|hrm_company", "COMPANY.fmx"),
        ("1.2 Employee Information", "url:sales:screen_list|hrm_employee", "EMPLOYEE.fmx"),
        ("1.3 Employee ID Setting", "url:hrm:employee_id_setting", ""),
        ("1.4 Department", "url:sales:screen_grid|hrm_dept", "DEPT.fmx"),
        ("1.5 Section", "url:sales:screen_grid|hrm_section", "SECTION.fmx"),
        ("1.6 Designation", "url:sales:screen_grid|hrm_desig", "DESIG.fmx"),
        ("1.7 Unit", "url:sales:screen_grid|hrm_unit", "UNIT.fmx"),
    ]),
    ("2. Bank Information", "fas fa-university", [
        ("2.1 Bank Type", "url:sales:screen_grid|bank_type", "BANK_INFO.fmx"),
        ("2.2 Bank", "url:sales:screen_list|bank", "BANK_INFO.fmx / Bank_info.fmx"),
        ("2.3 Default Buyer (Nego Bank)", "url:sales:screen_grid|default_buyer", "Defult_Buyer_entry.fmx"),
    ]),
    ("3. Buyer Information", "fas fa-user-tie", [
        ("3.1 Buyer Group", "url:sales:screen_grid|buyer_group", "group_name.fmx"),
        ("3.2 Buyer", "url:sales:screen_list|buyer", "byer_inf.fmx / buyer_INFO.fmx"),
    ]),
    ("4. Supplier Information", "fas fa-truck", [
        ("4.1 Supplier Category", "url:sales:screen_grid|pr_supp_cat", "SUPPLIER_CATA.fmx"),
        ("4.2 Supplier", "url:sales:screen_list|pr_supplier", "Buyer_info.fmx / supplier_info.fmx / supplier.fmx"),
    ]),
    ("5. Party Information", "fas fa-handshake", [
        ("5.1 Party", "url:sales:screen_grid|party", "PARTY_INFO.fmx / party_info.fmx / Party_Entry.fmx"),
    ]),
    ("6. Count Information", "fas fa-stream", [
        ("6.1 Count Group", "url:sales:screen_grid|count_group", "count_group.fmx"),
        ("6.2 Count", "url:sales:screen_list|count", "COUNT_INFO.fmx / Prod_Count_Entry.fmx"),
    ]),
    ("7. Raw Cotton", "fas fa-cloud", [
        ("7.1 Cotton Group", "url:sales:screen_grid|rc_cotton_gp", "ROW_COTTON_GROUP"),
        ("7.2 Cotton Name", "url:sales:screen_grid|rc_item", "ITEM_INFO.fmx / COTTON_INFO.fmx"),
        ("7.3 Godown", "url:sales:screen_grid|rc_godown", ""),
    ]),
    ("8. Waste Cotton", "fas fa-recycle", [
        ("8.1 Waste Cotton Group", "url:sales:screen_grid|wc_group", ""),
        ("8.2 Waste Cotton Name", "url:sales:screen_grid|wc_item", "ITEM_INFO.fmx"),
    ]),
    ("9. Spare Parts", "fas fa-cogs", [
        ("9.1 Spare Parts Group", "url:sales:screen_grid|sp_group", "sp_group_item.fmx"),
        ("9.2 Spare Parts Item", "url:sales:screen_grid|sp_item", "sp_group_item.fmx / sp_item.fmx"),
        ("9.3 Item Part No", "url:sales:screen_grid|sp_part_no", "sp_part_no.fmx"),
        ("9.4 Store Location", "url:sales:screen_grid|sp_location", "sp_location_name.fmx"),
        ("9.5 Item Location", "url:sales:screen_grid|sp_location_item", "location_setup.fmx"),
    ]),
    ("10. Production", "fas fa-industry", [
        ("10.1 Shift", "url:sales:screen_grid|prod_shift", ""),
        ("10.2 Shift Names (Reports)", "url:sales:screen_grid|prod_pay_shift", ""),
        ("10.3 Shift Incharge", "url:sales:screen_grid|prod_shift_incharge", "prod_shift_incharge.fmx"),
        ("10.4 Interruption Purpose", "url:sales:screen_grid|prod_br", "Prod_intarup_Entry.fmx"),
    ]),
    ("11. Terms & Settings", "fas fa-file-contract", [
        ("11.1 Terms & Condition (PI)", "url:sales:screen_grid|terms", "condition.fmx"),
        ("11.2 Condition (Work Order)", "url:sales:screen_grid|pr_condition", "CONDITION.fmx"),
        ("11.3 D.O Number Settings", "/admin/core/donumbersetting/", ""),
    ]),
    ("12. Unit Entry", "fas fa-ruler-combined", [
        ("12.1 Unit Entry (KG, LBS, PCS ...)", "url:sales:screen_grid|sp_unit", "sp_convert_unit.fmx"),
    ]),
]

MASTER_DATA = [("All Master Data (one page)", "url:master_data", "")] + [
    (title, items, "") for title, _icon, items in MASTER_DATA_SECTIONS]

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
# Oracle menu checked for user rights), each split into Entry Forms / Reports (master forms are in Master Data).
# None = not converted yet (opens "coming soon" with the Oracle form name).
FACTORY = [
    ('Raw Cotton Store', [
        ('Entry Forms', [
            ('Actual Landed Weight Entry', 'url:sales:screen_list|rc_landed', 'landed_info.fmx'),
            ('Raw Cotton Purchase/Opening', 'url:sales:screen_list|rc_receive', 'rcv_info.fmx'),
            ('Rest of Raw Cotton Purchase', 'url:sales:screen_list|rc_rest_purchase', 'REST_RAW_COTTON_PURCHASE.fmx'),
            ('Raw Cotton Sales', 'url:sales:screen_list|rc_sales_store', 'sales_info_store.fmx'),
            ('Raw Cotton Issue', 'url:sales:screen_list|rc_issue', 'issu.fmx'),
            ('Invisible Loss Entry', 'url:sales:screen_list|rc_loss', 'invisable_loss.fmx'),
            ('Weight Gain', 'url:sales:screen_list|rc_weight_gain', 'weight_gain.fmx'),
            ('Raw Cotton DO', 'url:sales:screen_list|rc_do', 'raw_cotton_do.fmx'),
            ('Raw Cotton Sale D.O.', 'url:sales:screen_list|rc_sale_do', 'sales_info.fmx'),
        ], ""),
        ('Reports', [
            ('Raw Cotton Purchase Register', 'url:sales:report|f_rc_raw_cotton_purchase_register', 'RCV_REG_FORM.fmx'),
            ('Raw Cotton Consumption Register', 'url:sales:report|f_rc_raw_cotton_consumption_register', 'ISSUE_REG_FORM.fmx'),
            ('Raw Cotton Sales Register', 'url:sales:report|f_rc_raw_cotton_sales_register', 'sales_REG_FORM.fmx'),
            ('Raw Cotton Stock Register', 'url:sales:report|f_rc_raw_cotton_stock_register', 'storage_from.fmx'),
            ('Raw Cotton Stock Register (unit wise)', 'url:sales:report|f_rc_raw_cotton_stock_register_unit_wise', 'storage_from_unit.fmx'),
            ('Blow Room Mixing Monthly', 'url:sales:report|f_rc_blow_room_mixing_monthly', 'MONTHLY_BLRM_MIX.fmx'),
            ('Raw Cotton Short Stock Register', 'url:sales:report|f_rc_raw_cotton_short_stock_register', 'storage_from_updt.fmx'),
            ('Raw Cotton Stock Summarise', 'url:sales:report|f_rc_raw_cotton_stock_summarise', 'RAW_STORAGE_FROM_SUM.fmx'),
            ('Blow Room Mixing Date Between', 'url:sales:report|f_rc_blow_room_mixing_date_between', 'DATEWS_BLRM_MIXING_FRM.fmx'),
            ('Date Wise D.O.', 'url:sales:report|f_rc_date_wise_d_o', 'date_wise_do.fmx'),
        ], ""),
    ], ""),
    ('Waste Cotton', [
        ('Entry Forms', [
            ('Drop / Dust Daily', 'url:sales:screen_grid|wc_drop_dust', 'wast_drop_dust.fmx'),
            ('Waste Cotton Receive From Mill', 'url:sales:screen_list|wc_receive', 'rcv.fmx'),
            ('Waste Cotton Purchase', 'url:sales:screen_list|wc_purchase', 'purches.fmx'),
            ('Waste Cotton D.O.', 'url:sales:screen_list|wc_do', 'wast_do.fmx'),
            ('Waste Cotton Sales', 'url:sales:screen_list|wc_sales_store', 'wast_sales_store.fmx'),
            ('Waste Cotton Weight Gain', 'url:sales:screen_list|wc_weight_gain', 'wt_gain.fmx'),
            ('Waste Cotton Issue', 'url:sales:screen_list|wc_issue', 'issue_unit_wise.fmx'),
            ('Waste Cotton Sales D.O.', 'url:sales:screen_list|wc_sale_do', 'sales.fmx'),
        ], ""),
        ('Reports', [
            ('Waste Cotton Receive Register (matrix)', 'url:sales:report|f_wc_waste_cotton_receive_register_matrix', 'WAST_COTTON_RECEIVE1.fmx'),
            ('Waste Cotton Receive Report', 'url:sales:report|f_wc_waste_cotton_receive_report', 'WAST_COTTON_RCV_FORM.fmx'),
            ('Waste Cotton Purchase Report', 'url:sales:report|f_wc_waste_cotton_purchase_report', 'WAST_COTTON_purchase_NORMAL_FORM.fmx'),
            ('Waste Cotton Issue Report', 'url:sales:report|f_wc_waste_cotton_issue_report', 'WAST_COTTON_ISSUE_NORMAL_FORM.fmx'),
            ('Waste Cotton Sales', 'url:sales:report|f_wc_waste_cotton_sales', 'WAST_COTTON_SALES_NORMAL_FORM.fmx'),
            ('Rotor Mixing', 'url:sales:report|f_wc_rotor_mixing', 'ROTTOR_MIXING_RP_FORM.fmx'),
            ('Waste Cotton Receive From Mill (Normal)', 'url:sales:report|f_wc_waste_cotton_receive_from_mill_normal', 'WAST_COTTON_RCV_NORMAL_FORM.fmx'),
            ('Daily Waste Cotton Stock Report', 'url:sales:report|f_wc_daily_waste_cotton_stock_report', 'storage_from.fmx'),
            ('Monthly Waste Cotton Report', 'url:sales:report|f_wc_monthly_waste_cotton_report', 'monthly_wast_cotton_rp.fmx'),
            ('Waste Cotton Damage Stock Report', 'url:sales:report|f_wc_waste_cotton_damage_stock_report', 'damage_from.fmx'),
            ('Date Wise D.O. Display', 'url:sales:report|f_wc_date_wise_d_o_display', 'date_wise_do.fmx'),
        ], ""),
    ], ""),
    ('Yarn Store', [
        ('Entry Forms', [
            ('Receive Entry', 'url:sales:screen_list|ys_receive', 'Receive_Entry.fmx'),
            ('Sales Entry', 'url:sales:screen_list|ys_sales_store', 'Sales_Entry_store.fmx'),
            ('Return Entry', 'url:sales:screen_list|ys_return', 'Return_Entry.fmx'),
            ('Replacement', 'url:sales:screen_list|ys_replace', 'YARN_REPLACE.fmx'),
            ('Compensation', 'url:sales:screen_list|ys_compensation', 'COMPANSATION.fmx'),
            ('Recon/Damage', 'url:sales:screen_list|ys_recone', 'RECONE.fmx'),
            ('Sample Entry', 'url:sales:screen_list|ys_sample', 'SAMPLE_ENTRY.fmx'),
            ('Replacement (Without Sales)', 'url:sales:screen_list|ys_replace_nosale', 'NO_SALES_YARN_REPLACE.fmx'),
            ('Add Entry', 'url:sales:screen_list|ys_add', 'Add_Entry.fmx'),
            ('Deduct Entry', 'url:sales:screen_list|ys_deduct', 'deduct_entry.fmx'),
            ('Yarn Sales D.O.', 'url:sales:screen_list|ys_sale_do', 'Sales_Entry.fmx'),
        ], ""),
        ('Reports', [
            ('Register Report', 'url:sales:report|f_ys_register_report', 'Register_Report.fmx'),
            ('Yarn Stock', 'url:sales:report|f_ys_yarn_stock', 'YS_STOCK_PRM.fmx'),
            ('Yarn Details Stock Without Lot', 'url:sales:report|f_ys_yarn_details_stock_without_lot', 'YS_STOCK_PRM_NO_LOT.fmx'),
            ('Yarn All Delivery Date Between', 'url:sales:report|f_ys_yarn_all_delivery_date_between', 'YS_DEL_MATRIX_PRM.fmx'),
            ('Monthly Yarn Delivery (Party & Count)', 'url:sales:report|f_ys_monthly_yarn_delivery_party_count', 'para_monthly_yarn_del.fmx'),
            ('Monthly All Countwise Delivery', 'url:sales:report|f_ys_monthly_all_countwise_delivery', 'para_monthly_yarn_del_all.fmx'),
            ('Without Lot Wise Stock', 'url:sales:report|f_ys_without_lot_wise_stock', 'YS_STOCK_PRM_ALL.fmx'),
            ('Lot Wise Stock', 'url:sales:report|f_ys_lot_wise_stock', 'LOT_wis_YS_STOCK_PRM_ALL.fmx'),
            ('Count History', 'url:sales:report|f_ys_count_history', 'LOT_wis_YS_STOCK_PRM_item_wise.fmx'),
            ('Date Wise D. O. Report', 'url:sales:report|f_ys_date_wise_d_o_report', 'date_wise_do.fmx'),
            ('Group Item Information', 'url:sales:report|f_ys_group_item_information', 'Party_List_report.rep'),
            ('Count', 'url:sales:report|f_ys_count', 'prd_count.rep'),
            ('Party Status', 'url:sales:report|f_ys_party_status', 'YS_PARTY_STAT.fmx'),
            ('Rest of D.O.', 'url:sales:report|f_ys_rest_of_d_o', 'rest_of_do.fmx'),
        ], ""),
    ], ""),
    ('Production', [
        ('Entry Forms', [
            ('Production', 'url:sales:screen_list|prod_production', 'prod_production.fmx'),
            ('Daily Production', None, 'bdr_production.fmx'),
        ], ""),
        ('Reports', [
            ('Daily Production Report', 'url:sales:report|f_pr_daily_production_report', 'para_daily_production.fmx'),
            ('Monthly Production Report', 'url:sales:report|f_pr_monthly_production_report', 'para_monthly_production.fmx'),
            ('Yearly Production Report', 'url:sales:report|f_pr_yearly_production_report', 'para_yearly_production.fmx'),
            ('Date Wise Production (Type)', 'url:sales:report|f_pr_date_wise_production_type', 'type_para_daily_production.fmx'),
            ('Monthly Production (Type)', 'url:sales:report|f_pr_monthly_production_type', 'para_type_monthly_production.fmx'),
            ('Yearly Production (Type)', 'url:sales:report|f_pr_yearly_production_type', 'para_type_yearly_production.fmx'),
            ('Daily Ring / Rotor Production', 'url:sales:report|f_pr_daily_ring_rotor_production', 'para_ring_production.fmx'),
            ('Daily Finishing Production', 'url:sales:report|f_pr_daily_finishing_production', 'para_finishing_production.fmx'),
            ('Daily Production (All)', 'url:sales:report|f_pr_daily_production_all', 'para_rng_fns_rt_production.fmx'),
        ], ""),
    ], ""),
    ('Spare Parts', [
        ('Entry Forms', [
            ('Opening Balance / Search', 'url:sales:screen_list|sp_opbal', 'sp_opbal.fmx'),
            ('Requisition Entry', 'url:sales:screen_list|sp_req', 'sp_req.fmx'),
            ('Purchase Entry', 'url:sales:screen_list|sp_purchase', 'sp_purchase.fmx'),
            ('Issue Entry', 'url:sales:screen_list|sp_issue', 'sp_issue2.fmx'),
            ('Return Entry', 'url:sales:screen_list|sp_return', 'sp_return.fmx'),
            ('General Gate Pass', 'url:sales:screen_list|sp_gate_pass', 'SP_GATE_PASS.fmx'),
        ], ""),
        ('Reports', [
            ('Requisition Register (Date Wise)', 'url:sales:report|f_sp_requisition_register_date_wise', 'para_sp_req_date.fmx'),
            ('Requisition Register (Group Wise)', 'url:sales:report|f_sp_requisition_register_group_wise', 'para_sp_req_group.fmx'),
            ('Purchase Report (Memo No. Wise)', 'url:sales:report|f_sp_purchase_report_memo_no_wise', 'para_sp_purchase_mrr.fmx'),
            ('Purchase Register (Date Wise)', 'url:sales:report|f_sp_purchase_register_date_wise', 'para_sp_purchase_date.fmx'),
            ('Purchase Register (Group Wise)', 'url:sales:report|f_sp_purchase_register_group_wise', 'para_sp_purchase_group.fmx'),
            ('Issue Register (Date Wise)', 'url:sales:report|f_sp_issue_register_date_wise', 'para_sp_issue_date_wise.fmx'),
            ('Issue Register (Group Wise)', 'url:sales:report|f_sp_issue_register_group_wise', 'para_sp_issue_date_group.fmx'),
            ('Return Register (Date Wise)', 'url:sales:report|f_sp_return_register_date_wise', 'para_sp_return_date.fmx'),
            ('Stock Report (Item Wise)', 'url:sales:report|f_sp_stock_report_item_wise', 'para_sp_item_stock.fmx'),
            ('Stock Report Item Wise All', 'url:sales:report|f_sp_stock_report_item_wise_all', 'para_sp_item_stock_all.fmx'),
            ('Stock Report Group Wise', 'url:sales:report|f_sp_stock_report_group_wise', 'para_sp_group_stock.fmx'),
            ('Group Item Information Report', 'url:sales:report|f_sp_group_item_information_report', 'st_group_item_info.rep'),
        ], ""),
    ], ""),
]

# Procurement (sms_menu.mmb > Procurement; forms in procurement/screen_defs.py)
PROCUREMENT = [
    ('Entry Forms', [
        ('Normal Purchase', 'url:sales:screen_list|pr_normal_purchase', 'nor_sp_item.fmx'),
        ('PI (Requisition)', 'url:sales:screen_list|pr_requisition', 'Req_sp_item.fmx'),
        ('Approval Manager (Store)', 'url:sales:screen_list|pr_appr_store', 'Req_mg_fr.fmx'),
        ('Approval Executive Director', 'url:sales:screen_list|pr_appr_ed', 'Re_ed_fr.fmx'),
        ('Approval Managing Director', 'url:sales:screen_list|pr_appr_md', 'Re_md_fr.fmx'),
        ('All Approval', 'url:sales:screen_list|pr_appr_final', 'Req_final.fmx'),
        ('Work Order Entry', 'url:sales:screen_list|pr_work_order', 'pur_sp_item.fmx'),
        ('Return/Replace', None, 'Ret_sp_item.fmx'),
        ('Export Purchase', 'url:sales:screen_list|pr_export_purchase', 'ex_pur_sp_item.fmx'),
        ('Booking Info', 'url:sales:screen_list|pr_booking', 'BOOKIN_SP_ITEM.fmx'),
        ('L/C Info', 'url:sales:screen_list|pr_lc_info', 'LC_SP_ITEM.fmx'),
        ('Procurement Planning', 'url:sales:screen_list|pr_planning', 'RCP_PLANING.fmx'),
        ('Vehicle Scheduler', None, 'Vehicale Scheduler'),
        ('Bill Entry', 'url:sales:screen_grid|pr_bill', 'bill_info.fmx'),
        ('Bank Forecasting Entry', None, 'Bank Forcasting'),
    ], ""),
    ('Reports', [
        ('L/C Statement', 'url:sales:report|f_pc_l_c_statement', 'LC_STATE_PR.fmx'),
        ('Supplier List', 'url:sales:report|f_pc_supplier_list', 'supplier_info_pr.fmx'),
        ('Supplier Evaluation', 'url:sales:report|f_pc_supplier_evaluation', 'supplier_eva.fmx'),
        ('Bank List', 'url:sales:report|f_pc_bank_list', 'BANK_INFO_PR.fmx'),
        ('Local Purchase Report', 'url:sales:report|f_pc_local_purchase_report', 'work_order_pr.fmx'),
        ('Local Purchase Report (Without Order)', 'url:sales:report|f_pc_local_purchase_report_without_order', 'work_order_pr_up.fmx'),
        ('Rest Of Purchase', 'url:sales:report|f_pc_rest_of_purchase', 'rest_purchase.fmx'),
        ('Booking Statement', 'url:sales:report|f_pc_booking_statement', 'booking_state_pr.fmx'),
        ('Work Order Print', 'url:sales:report|f_pc_work_order_print', 'WORK_ORDER.rep'),
        ('Requisition Print', 'url:sales:report|f_pc_requisition_print', 'req_print.rep'),
    ], ""),
]

# Commercial = the head office (export) work of sms_menu2.mmb: Input Screen + Reports
COMMERCIAL = [
    ("Input Screen", INPUT_SCREEN, ""),
    ("Reports", REPORTS, ""),
]

# HRM reports (HR_Management_System reports .rdf, as PostgreSQL functions; definitions in hrm/report_defs.json)
HRM_REPORTS = [
    ('Attendance', [
        ('Daily Attendance Status', 'url:sales:report|f_hr_attendance_daily_attendance_status', 'DAILY_STATUS.rdf'),
        ('Daily Present', 'url:sales:report|f_hr_attendance_daily_present', 'PRESENT.RDF'),
        ('Daily Absent', 'url:sales:report|f_hr_attendance_daily_absent', 'ABSENT.RDF'),
        ('Late In', 'url:sales:report|f_hr_attendance_late_in', 'LATE_in.RDF'),
        ('Early In', 'url:sales:report|f_hr_attendance_early_in', 'Early_In.rdf'),
        ('Early Out', 'url:sales:report|f_hr_attendance_early_out', 'EARLY_OUT.RDF'),
        ('In Time Missing', 'url:sales:report|f_hr_attendance_in_time_missing', 'IN_TIME_MISS.RDF'),
        ('Out Time Missing', 'url:sales:report|f_hr_attendance_out_time_missing', 'OUT_TIME_MISS.RDF'),
        ('Present After OT Time', 'url:sales:report|f_hr_attendance_present_after_ot_time', 'AFTER_OT_TIME.RDF'),
        ('Attendance Details', 'url:sales:report|f_hr_attendance_attendance_details', 'ATTENDANCE_DETAILS.rdf'),
        ('Monthly Attendance Sheet', 'url:sales:report|f_hr_attendance_monthly_attendance_sheet', 'DAILY_ATTENDANCE.RDF'),
        ('Monthly Attendance', 'url:sales:report|f_hr_attendance_monthly_attendance', 'MONTHLY_ATTENDANCE.RDF'),
        ('Job Card', 'url:sales:report|f_hr_attendance_job_card', 'JOB_CARD.RDF'),
        ('Absent List', 'url:sales:report|f_hr_attendance_absent_list', 'emp_ABSENT.RDF'),
        ('Continuous Absent List', 'url:sales:report|f_hr_attendance_continuous_absent_list', 'CONTINUE_ABSENT.rdf'),
        ('Daily Attendance (Section / Line / Designation)', 'url:sales:report|f_hr_attendance_daily_attendance_section_line_designation', 'SECTION_LINE_DESIG.RDF'),
        ('Line / Designation Attendance', 'url:sales:report|f_hr_attendance_line_designation_attendance', 'LINE_DESIG.RDF'),
        ('Line Wise Attendance', 'url:sales:report|f_hr_attendance_line_wise_attendance', 'LINE_WISE_ATTENDANCE.RDF'),
        ('Attendance Analysis (All Units)', 'url:sales:report|f_hr_attendance_attendance_analysis_all_units', 'COMBINED_REP_ALL_UNIT.RDF'),
        ('Monthly Attendance Analysis', 'url:sales:report|f_hr_attendance_monthly_attendance_analysis', 'MO_AH.RDF'),
        ('Unit Day Analysis', 'url:sales:report|f_hr_attendance_unit_day_analysis', 'UNIT_DAY.RDF'),
        ('Designation Wise Present', 'url:sales:report|f_hr_attendance_designation_wise_present', 'Desig_Wise_pre.rdf'),
        ('Yearly Present / Holiday / Leave', 'url:sales:report|f_hr_attendance_yearly_present_holiday_leave', 'Yearly_Pre_Hol.rdf'),
    ], ""),
    ('Overtime', [
        ('Daily Overtime', 'url:sales:report|f_hr_overtime_daily_overtime', 'OT.RDF'),
        ('Daily Overtime Status', 'url:sales:report|f_hr_overtime_daily_overtime_status', 'OT_INDIV.RDF'),
        ('Daily Extra Overtime', 'url:sales:report|f_hr_overtime_daily_extra_overtime', 'extra_ot.RDF'),
        ('Daily Total Overtime', 'url:sales:report|f_hr_overtime_daily_total_overtime', 'EXTRA_OT_INDIV.RDF'),
        ('Daily Overtime (All)', 'url:sales:report|f_hr_overtime_daily_overtime_all', 'DAILY_OVERTIME.RDF'),
        ('Daily Overtime with Extra OT', 'url:sales:report|f_hr_overtime_daily_overtime_with_extra_ot', 'DAILY_OT_WITH_EXTRA_OT.RDF'),
        ('Overtime and Extra Overtime', 'url:sales:report|f_hr_overtime_overtime_and_extra_overtime', 'OT_AND_EXTRA_OT.RDF'),
        ('Overtime with Extra OT', 'url:sales:report|f_hr_overtime_overtime_with_extra_ot', 'OT_WITH_EXTRA_OT.RDF'),
        ('Monthly Overtime', 'url:sales:report|f_hr_overtime_monthly_overtime', 'MONTHLY_OVERTIME.RDF'),
        ('Monthly Extra Overtime', 'url:sales:report|f_hr_overtime_monthly_extra_overtime', 'MONTHLY_EXTRA_OVERTIME.RDF'),
        ('Monthly Overtime with Extra OT', 'url:sales:report|f_hr_overtime_monthly_overtime_with_extra_ot', 'MONTHLY_OT_WITH_EXTRA_OT.RDF'),
        ('Total Overtime Report', 'url:sales:report|f_hr_overtime_total_overtime_report', 'TOTAL_OVERTIME_REPORT.RDF'),
        ('Overtime Detail', 'url:sales:report|f_hr_overtime_overtime_detail', 'OT_SUMMERY.RDF'),
        ('Overtime Summary', 'url:sales:report|f_hr_overtime_overtime_summary', 'OT_DETAIL_SUMMERY.RDF'),
        ('Overtime Summary Denomination', 'url:sales:report|f_hr_overtime_overtime_summary_denomination', 'OT_DETAIL_SUMMERY_DENOMINATION.RDF'),
        ('Additional Overtime Detail', 'url:sales:report|f_hr_overtime_additional_overtime_detail', 'EX_OT_SUMMERY.RDF'),
        ('Additional Overtime Summary - Dept', 'url:sales:report|f_hr_overtime_additional_overtime_summary_dept', 'EX_OT_SUMMERY_dept.RDF'),
        ('Additional Overtime Summary - Section', 'url:sales:report|f_hr_overtime_additional_overtime_summary_section', 'EX_OT_SUMMERY_section.RDF'),
        ('Additional Overtime Summary - Line', 'url:sales:report|f_hr_overtime_additional_overtime_summary_line', 'EX_OT_SUMMERY_line.RDF'),
        ('Additional Overtime Detail Summary', 'url:sales:report|f_hr_overtime_additional_overtime_detail_summary', 'EX_OT_DETAIL_SUMMERY.RDF'),
        ('Additional Overtime Summary Denomination', 'url:sales:report|f_hr_overtime_additional_overtime_summary_denomination', 'EX_OT_DETAIL_SUMMERY_DENOMINATION.RDF'),
        ('Additional Overtime Denomination', 'url:sales:report|f_hr_overtime_additional_overtime_denomination', 'EX_OT_DENOMINATION.RDF'),
    ], ""),
    ('Salary', [
        ('Salary Sheet', 'url:sales:report|f_hr_salary_salary_sheet', 'SALARY_SHEET.RDF'),
        ('Salary Sheet with Total OT', 'url:sales:report|f_hr_salary_salary_sheet_with_total_ot', 'SALARY_SHEET_WITH_TOT_OT.RDF'),
        ('Pay Slip', 'url:sales:report|f_hr_salary_pay_slip', 'PAY_SLIP.RDF'),
        ('Pay Slip (Short)', 'url:sales:report|f_hr_salary_pay_slip_short', 'PAY_SLIP1.RDF'),
        ('Salary Sheet Summary', 'url:sales:report|f_hr_salary_salary_sheet_summary', 'SALARY_SHEET_SUMMERY.RDF'),
        ('Salary Sheet Summary - Section', 'url:sales:report|f_hr_salary_salary_sheet_summary_section', 'SALARY_SHEET_SUMMERY_SECTION.RDF'),
        ('Salary Denomination', 'url:sales:report|f_hr_salary_salary_denomination', 'PAYROLL_DENOMINATION.RDF'),
        ('Held / Deleted Salary Sheet', 'url:sales:report|f_hr_salary_held_deleted_salary_sheet', 'delete_SHEET.RDF'),
        ('Salary Comparison', 'url:sales:report|f_hr_salary_salary_comparison', 'SAL_COMPARE.rdf'),
        ('Salary Comparison - All', 'url:sales:report|f_hr_salary_salary_comparison_all', 'SALARY_COMPARE.rdf'),
        ('Salary Comparison - Dept', 'url:sales:report|f_hr_salary_salary_comparison_dept', 'SALARY_COMPARE_dept.rdf'),
        ('Salary Comparison - Section', 'url:sales:report|f_hr_salary_salary_comparison_section', 'SALARY_COMPARE_SECTION.rdf'),
        ('Salary Comparison - Line', 'url:sales:report|f_hr_salary_salary_comparison_line', 'SALARY_COMPARE_LINE.rdf'),
        ('Other Allowance', 'url:sales:report|f_hr_salary_other_allowance', 'OTHER_ALLOWANCE.RDF'),
        ('Other Deduction', 'url:sales:report|f_hr_salary_other_deduction', 'OTHER_deduction.RDF'),
        ('Production Bonus', 'url:sales:report|f_hr_salary_production_bonus', 'PROD_BONUS.RDF'),
        ('Production Bonus Detail', 'url:sales:report|f_hr_salary_production_bonus_detail', 'PRODUCTION_BONUS.RDF'),
        ('Skill Allowance', 'url:sales:report|f_hr_salary_skill_allowance', 'SKILL_ALLOWANCE.RDF'),
        ('Skill Allowance Summary', 'url:sales:report|f_hr_salary_skill_allowance_summary', 'SKILL_ALLOWANCE_SUMMERY.RDF'),
        ('Conveyance Bill', 'url:sales:report|f_hr_salary_conveyance_bill', 'CONVEYANCE.RDF'),
    ], ""),
    ('Bonus', [
        ('Bonus Sheet', 'url:sales:report|f_hr_bonus_bonus_sheet', 'bonus.RDF'),
        ('Bonus Pay Slip', 'url:sales:report|f_hr_bonus_bonus_pay_slip', 'bonus_PAY_SLIP.RDF'),
        ('Bonus Pay Slip (Short)', 'url:sales:report|f_hr_bonus_bonus_pay_slip_short', 'BONUS_PAYSLIP.RDF'),
        ('Bonus Denomination', 'url:sales:report|f_hr_bonus_bonus_denomination', 'BONUS_DENOMINATION.RDF'),
        ('Bonus Summary', 'url:sales:report|f_hr_bonus_bonus_summary', 'BONUS_SUMMERY.RDF'),
        ('Bonus Summary - Dept', 'url:sales:report|f_hr_bonus_bonus_summary_dept', 'BONUS_SUMMERY_DEPT.RDF'),
        ('Bonus Summary - Section', 'url:sales:report|f_hr_bonus_bonus_summary_section', 'BONUS_SUMMERY_SECTION.RDF'),
        ('Bonus Summary - Line', 'url:sales:report|f_hr_bonus_bonus_summary_line', 'BONUS_SUMMERY_LINE.RDF'),
    ], ""),
    ('Leave & EL', [
        ('Leave Register', 'url:sales:report|f_hr_leave_el_leave_register', 'LEAVE_REGISTER.RDF'),
        ('Leave Status', 'url:sales:report|f_hr_leave_el_leave_status', 'LEAVE_STATUS.rdf'),
        ('Earned Leave Detail', 'url:sales:report|f_hr_leave_el_earned_leave_detail', 'EL_DETAIL.rdf'),
        ('Earned Leave Payment', 'url:sales:report|f_hr_leave_el_earned_leave_payment', 'EL_Payment.rdf'),
    ], ""),
    ('Provident Fund', [
        ('Provident Fund', 'url:sales:report|f_hr_provident_fund_provident_fund', 'PF.RDF'),
        ('Provident Fund Summary', 'url:sales:report|f_hr_provident_fund_provident_fund_summary', 'PF_SUMMERY.RDF'),
        ('Provident Fund Information', 'url:sales:report|f_hr_provident_fund_provident_fund_information', 'PF_EMPLOYEE.RDF'),
        ('PF Contribution', 'url:sales:report|f_hr_provident_fund_pf_contribution', 'PF_CONTRIBUTION.RDF'),
        ('PF Contribution by Month', 'url:sales:report|f_hr_provident_fund_pf_contribution_by_month', 'PF_PAY.RDF'),
    ], ""),
    ('Increment', [
        ('Annual Increment', 'url:sales:report|f_hr_increment_annual_increment', 'INCREMENT.RDF'),
        ('Annual Increment Summary', 'url:sales:report|f_hr_increment_annual_increment_summary', 'INCREMENT_SUMMERY.RDF'),
        ('Increment Summary - Dept', 'url:sales:report|f_hr_increment_increment_summary_dept', 'INCREAMENT_SUMMERY(DEPT).rdf'),
        ('Increment Summary - Line', 'url:sales:report|f_hr_increment_increment_summary_line', 'INCREAMENT_SUMMERY(LINE).rdf'),
    ], ""),
    ('Employee', [
        ('Employee Details', 'url:sales:report|f_hr_employee_employee_details', 'EMPLOYEE.RDF'),
        ('Employee List', 'url:sales:report|f_hr_employee_employee_list', 'Emp_info.rdf'),
        ('Employee Designation List', 'url:sales:report|f_hr_employee_employee_designation_list', 'EMP_DESIG_DETAILS.rdf'),
        ('Designation Wise Employees', 'url:sales:report|f_hr_employee_designation_wise_employees', 'Desig_Wise_emp.rdf'),
        ('Job Confirmation', 'url:sales:report|f_hr_employee_job_confirmation', 'CONFIRMATION.rdf'),
        ('Job Confirmation by Year', 'url:sales:report|f_hr_employee_job_confirmation_by_year', 'CONFIRMATION_YEAR.RDF'),
        ('Inactive Employees', 'url:sales:report|f_hr_employee_inactive_employees', 'inactive_list.rdf'),
        ('Transfer List', 'url:sales:report|f_hr_employee_transfer_list', 'TRANSFER.RDF'),
        ('Proximity Card List', 'url:sales:report|f_hr_employee_proximity_card_list', 'FIND_PROXIMITY.rdf'),
        ('ID Card', 'url:sales:report|f_hr_employee_id_card', 'card_generate.rdf'),
        ('Employee Evaluation', 'url:sales:report|f_hr_employee_employee_evaluation', 'Employee_Evaluation.RDF'),
    ], ""),
    ('HR', [
        ('Designation Wise Job Responsibilities', 'url:sales:report|f_hr_designation_wise_job_responsibilities', 'desig_wise_jdesc_jrespons.fmx'),
    ], ""),
]

# HRM (old HRM system, menu_HRM.mmb; forms in hrm/screen_defs.py; setup forms in Master Data 13)
HRM = [
    ('My Dashboard', 'url:hrm:my_dashboard', ''),
    ('Setup', [
        ("Company", "url:sales:screen_grid|hrm_company", "COMPANY.fmx"),
        ("Bonus Type", "url:sales:screen_grid|hrm_bonus_type", "BONUS_TYPE.fmx"),
        ("Department", "url:sales:screen_grid|hrm_dept", "DEPT.fmx"),
        ("Designation", "url:sales:screen_grid|hrm_desig", "DESIG.fmx"),
        ("Designation Group", "url:sales:screen_grid|hrm_desig_master", "MASTER.fmx"),
        ("District", "url:sales:screen_grid|hrm_district", "DISTRICT.fmx"),
        ("Employee Type", "url:sales:screen_grid|hrm_emp_type", "EMP_TYPE.fmx"),
        ("Fiscal Year", "url:sales:screen_grid|hrm_fiscal_year", "FISCAL_YEAR.fmx"),
        ("Holiday Type", "url:sales:screen_grid|hrm_holiday_type", "HOLIDAY_TYPE.fmx"),
        ("Holiday Setup", "url:sales:screen_grid|hrm_holiday", "HOLIDAY.fmx"),
        ("Increment Type", "url:sales:screen_grid|hrm_incr_type", "INCREMENT_TYPE.fmx"),
        ("Leave Type", "url:sales:screen_grid|hrm_leave_type", "LEAVE_TYPE.fmx"),
        ("User - Employee", "url:sales:screen_grid|hrm_user_employee", ""),
        ("Religion", "url:sales:screen_grid|hrm_religion", "RELIGION.fmx"),
        ("Section", "url:sales:screen_grid|hrm_section", "SECTION.fmx"),
        ("Line", "url:sales:screen_grid|hrm_line", "LINE.fmx"),
        ("Unit", "url:sales:screen_grid|hrm_unit", "MASTER.fmx"),
        ("Unit - Department", "url:sales:screen_grid|hrm_unit_dept", "MASTER.fmx"),
        ("Unit - Department - Section", "url:sales:screen_grid|hrm_unit_dept_sec", "MASTER.fmx"),
        ("Unit - Department - Section - Line", "url:sales:screen_grid|hrm_unit_dept_sec_line", "MASTER.fmx"),
        ("Shift", "url:sales:screen_grid|hrm_shift", "SHIFT.fmx"),
        ("Qualification Type", "url:sales:screen_grid|hrm_qual_type", "MASTER.fmx"),
        ("Qualification", "url:sales:screen_grid|hrm_qualification", "MASTER.fmx"),
        ("Destination (Conveyance)", "url:sales:screen_grid|hrm_destination", "MASTER.fmx"),
        ("Employee Level", "url:sales:screen_grid|hrm_level", "MASTER.fmx"),
        ("Job Responsibility", "url:sales:screen_grid|hrm_job_response", "MASTER.fmx"),
        ("Item", "url:sales:screen_grid|hrm_item", "MASTER.fmx"),
        ("Allowance Setup", "url:sales:screen_grid|hrm_allow_setup", "MASTER.fmx"),
        ("Deduction Setup", "url:sales:screen_grid|hrm_ded_setup", "MASTER.fmx"),
        ("Attendance Bonus Category", "url:sales:screen_grid|hrm_bonus_cat", "MASTER.fmx"),
        ("Separation (Delete) Type", "url:sales:screen_grid|hrm_delete_type", "MASTER.fmx"),
        ("Service Benefit", "url:sales:screen_grid|hrm_service_benefit", "MASTER.fmx"),
        ("Welfare Benefit", "url:sales:screen_grid|hrm_walfare_benefit", "MASTER.fmx"),
        ("Rule Type", "url:sales:screen_grid|hrm_rule_type", "LEAVE_RULE.fmx"),
        ("Department (HR)", "url:sales:screen_grid|hrm_dept_info", "company_organogram.fmx"),
        ("Section (HR)", "url:sales:screen_grid|hrm_sec_info", "company_organogram.fmx"),
        ("Unit (HR)", "url:sales:screen_grid|hrm_unit_info", "company_organogram.fmx"),
        ("Designation (HR)", "url:sales:screen_grid|hrm_desig_info", "company_organogram.fmx"),
        ("Training Type", "url:sales:screen_grid|hrm_train_type", "training_type_information.fmx"),
        ("Medical Parameter", "url:sales:screen_grid|hrm_med_para", "Medical_para_info.fmx"),
        ("Bonus Type (HR)", "url:sales:screen_grid|hrm_bonus_info", "bonus_type_information.fmx"),
        ("Allowance Information", "url:sales:screen_grid|hrm_allowance", "allownce_information.fmx"),
        ("Leave Type (HR)", "url:sales:screen_grid|hrm_leave_info", "leave_type_information.fmx"),
        ("Equipment Group", "url:sales:screen_grid|hrm_eq_group", "equipment_group_info.fmx"),
        ("Office Equipment", "url:sales:screen_grid|hrm_equipment", "equipment_group_info.fmx"),
        ("Evaluation Criteria", "url:sales:screen_grid|hrm_eval_crt", "Evaluation_criteria.fmx"),
        ("Office Holiday Type", "url:sales:screen_grid|hrm_office_holiday", "HolyDay.fmx"),
        ("Card Information", "url:sales:screen_grid|hrm_card", "Card_Info.fmx"),
        ("Examination Names", "url:sales:screen_grid|hrm_exam", "employee_info.fmx"),
        ("Board / University", "url:sales:screen_grid|hrm_board", "employee_info.fmx"),
    ], ""),
    ('Employee', [
        ('Employee Information', 'url:sales:screen_list|hrm_employee', 'EMPLOYEE.fmx'),
        ('Employee ID Setting', 'url:hrm:employee_id_setting', ''),
        ('Responsibility', 'url:sales:screen_grid|hrm_responsibility', 'EMP_RESPONSE.fmx'),
        ('Transfer', 'url:sales:screen_grid|hrm_transfer', 'TRANSFER.fmx'),
        ('Shift Transfer', 'url:hrm:shift_transfer', 'SHIFT_TRANSFER.fmx'),
        ('Employee Current Shift', 'url:sales:screen_grid|hrm_shift_transfer', 'SHIFT_TRANSFER.fmx'),
        ('Info To HR before ML', 'url:sales:screen_grid|hrm_ml_info', 'ML_INFO.fmx'),
        ('Item Given to Employee', 'url:sales:screen_grid|hrm_item_detail', 'ITEM_DETAIL.fmx'),
        ('Separation (Delete Sheet)', 'url:sales:screen_grid|hrm_delete_sheet', 'DELETE_SHEET.fmx'),
    ], ""),
    ('Leave', [
        ('Leave Application', 'url:hrm:leave_apply', ''),
        ('Leave History and Cancellation', 'url:hrm:leave_my', ''),
        ('Leave Approval', 'url:hrm:leave_approvals', ''),
        ('Leave Register (HR)', 'url:sales:screen_grid|hrm_leave_register', 'LEAVE_REGISTER.fmx'),
        ('Leave Entry (old HR)', 'url:sales:screen_grid|hrm_leave', 'leave_entry_information.fmx'),
    ], ""),
    # everything about attendance: daily / monthly attendance, punches, cards, OT, absents, calendars
    ('Attendance', [
        ('Daily Attendance', 'url:sales:screen_grid|hrm_daily_attendance', 'DAILY_ATTENDANCE.fmx'),
        ('Monthly Attendance', 'url:sales:screen_grid|hrm_monthly_attendance', 'MONTHLY_ATTENDANCE.fmx'),
        ('Card Punch (HR)', 'url:sales:screen_grid|hrm_attendance', 'daily_attendence.fmx'),
        ('Employee Card Assign', 'url:sales:screen_grid|hrm_card_assign', 'Emp_Card_Assigned.fmx'),
        ('OT Assign (Extra OT)', 'url:sales:screen_grid|hrm_ex_ot', 'EXTRA_OT.fmx'),
        ('Absent Adjustment', 'url:sales:screen_grid|hrm_absent_adjust', 'LV_ADJUST.fmx'),
        ('Attendance Balance', 'url:sales:screen_grid|hrm_attendance_balance', 'ATTENDANCE_BALANCE.fmx'),
        ('Weekly Holiday (Day Off)', 'url:sales:screen_grid|hrm_weekday', ''),
        ('Monthly Calendar', 'url:sales:screen_list|hrm_month_calendar', 'Month_Calander.fmx'),
        ('Yearly Holiday', 'url:sales:screen_list|hrm_yearly_holiday', 'Yearly_holyday.fmx'),
    ], ""),
    # every page about money paid to or taken from employees
    ('Payroll', [
        ('Salary Process', 'url:hrm:salary_process', 'SALARY_PROCESS.fmx'),
        ('Salary Sheet Update', 'url:sales:screen_list|hrm_salary_sheet', 'SAL_SHEET.fmx'),
        ('Balance Salary Sheet', 'url:sales:screen_list|hrm_balance_salary_sheet', 'SALARY_PROCESS.fmx'),
        ('Paid Salary', 'url:sales:screen_grid|hrm_paid_salary', 'UPDATE_SALARY.fmx'),
        ('Update Gross / Employee with Gross', 'url:sales:screen_grid|hrm_update_gross', 'EMPLOYEE_GROSS.fmx'),
        ('Increment', 'url:sales:screen_grid|hrm_increment', 'INCREAMENT.fmx'),
        ('Other Allowance', 'url:sales:screen_grid|hrm_other_allowance', 'OTHER_ALLOWANCE.fmx'),
        ('Job Allowance', 'url:sales:screen_grid|hrm_job_allowance', 'JOB_ALLOW.fmx'),
        ('Conveyance', 'url:sales:screen_grid|hrm_conveyance', 'CONVEYANCE.fmx'),
        ('Production Bonus', 'url:sales:screen_grid|hrm_prod_bonus', 'PROD_BONUS.fmx'),
        ('Bonus Process', 'url:hrm:bonus_process', 'BONUS.fmx'),
        ('Bonus', 'url:sales:screen_grid|hrm_bonus_sheet', 'BONUS.fmx'),
        ('Other Deduction', 'url:sales:screen_grid|hrm_other_deduction', 'OTHER_DEDUCTION.fmx'),
        ('Tax Deduction', 'url:sales:screen_grid|hrm_tax_ded', 'TAX_DED.fmx'),
        ('EL Opening Balance', 'url:sales:screen_grid|hrm_el_balance', 'EL_BALANCE.fmx'),
        ('EL Payment', 'url:sales:screen_grid|hrm_el_payment', ''),
        ('Advance', 'url:sales:screen_grid|hrm_advance', 'ADVANCE_INFORMATION.fmx'),
        ('Loan Information', 'url:sales:screen_grid|hrm_loan', 'LOAN_INFORMATION_FORM.fmx'),
        ('Loan Payment', 'url:sales:screen_grid|hrm_loan_pay', 'Loan_Payment_Information.fmx'),
        ('Allowance Payment', 'url:sales:screen_list|hrm_allowance_pay', 'allownce_payment.fmx'),
        ('Benefit Information', 'url:sales:screen_grid|hrm_benefit', 'benifit_information.fmx'),
    ], ""),
    ('Report Groups', [
        ('Report Group - Department', 'url:sales:screen_grid|hrm_rep_dept', 'REP_GROUP_ATTND.fmx'),
        ('Report Group - Section', 'url:sales:screen_grid|hrm_rep_section', 'REP_GROUP_ATTND.fmx'),
        ('Report Group - Line', 'url:sales:screen_grid|hrm_rep_line', 'REP_GROUP_ATTND.fmx'),
        ('Report Group - Payroll', 'url:sales:screen_grid|hrm_rep_group_payroll', 'REP_GROUP_ATTND.fmx'),
    ], ""),
    ('Download', [
        ('Data Download', 'url:hrm:data_download', 'DOWNLOAD.fmx'),
    ], ""),
    ('Rule Setup', [
        ('Salary Rule', 'url:sales:screen_list|hrm_salary_rule', 'SALARY_RULE.fmx'),
        ('Bonus Rule', 'url:sales:screen_grid|hrm_bonus_rule', 'BONUS_RULE.fmx'),
        ('Leave Rule', 'url:sales:screen_grid|hrm_leave_rule', 'LEAVE_RULE.fmx'),
    ], ""),
    ('HR - Recruitment', [
        ('Employee Requisition', 'url:sales:screen_list|hrm_requisition', 'Requisition_information.fmx'),
        ('Advertisement', 'url:sales:screen_list|hrm_advertisement', 'advertisement.fmx'),
        ('Sorting List', 'url:sales:screen_list|hrm_short_list', 'short_info.fmx'),
        ('Selected Applicant List', 'url:sales:screen_list|hrm_selected', 'select_application_list.fmx'),
        ('Job Description & Responsibilities', 'url:sales:screen_list|hrm_job_resp', 'JOB_RESPONSIBILITIES_FORM.fmx'),
    ], ""),
    ('HR - Employee Activities', [
        ('Employee Training', 'url:sales:screen_list|hrm_training', 'EMPLY_TRANING_FORM.fmx'),
        ('Equipment Issue and Return', 'url:sales:screen_list|hrm_equipment_tran', 'equipment_issue_return.fmx'),
        ('Promotion', 'url:sales:screen_grid|hrm_promotion', 'promossion_form.fmx'),
        ('Official Notice', 'url:sales:screen_grid|hrm_notice', 'OFFICE_NOTICE_ENTRY.fmx'),
        ('Termination', 'url:sales:screen_grid|hrm_termination', 'TERMINATION_INFO.fmx'),
        ('Illness', 'url:sales:screen_grid|hrm_illness', 'ILLNESS_FORM.fmx'),
        ('Incident', 'url:sales:screen_grid|hrm_incident', 'INCIDENT_FORM.fmx'),
        ('Evaluation Information', 'url:sales:screen_list|hrm_evaluation', 'Evaluation_information.fmx'),
        ('Skillness Information', 'url:sales:screen_grid|hrm_skill', 'Skillness_info.fmx'),
        ('Daily Job Performance', 'url:sales:screen_grid|hrm_performance', 'DAILY_JOB_PERFORMANCE_ENTRY.fmx'),
        ('Warning', 'url:sales:screen_grid|hrm_warning', 'Warning_form.fmx'),
        ('Medical Information', 'url:sales:screen_grid|hrm_medical', 'Medical_information.fmx'),
    ], ""),
    ('Reports', HRM_REPORTS, ""),
]

MENU = [
    ("Commercial", "fas fa-briefcase", COMMERCIAL),
    ("Factory Module", "fas fa-industry", FACTORY),
    ("Procurement", "fas fa-shopping-cart", PROCUREMENT),
    ("HRM", "fas fa-users", HRM),
]

# shown under the existing "Administration" header of the side menu (templates/base.html), above Users & Access
ADMINISTRATION = [
    ("Master Data", "fas fa-database", MASTER_DATA),
    ("Users", "fas fa-user-shield", [
        ("Users (by Employee)", "url:hrm:users", ""),
        ("New User from Employee", "url:hrm:user_new", ""),
        ("Roles & Rights", "url:rights_roles", ""),
    ]),
    ("Settings", "fas fa-cog", [
        ("Login Page", "url:login_setting", ""),
    ]),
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
            from core.rights import key_for_target
            out.append({"label": label, "url": url, "soon": soon, "oracle": oracle, "key": key_for_target(target)})
    return out


_CACHE = {}


def _cached(name, sections):
    """the menu is the same for every page: built once (URLs, right keys), a fresh copy per request
    (the copy gets the 'you are here' marks)"""
    import copy
    if name not in _CACHE:
        _CACHE[name] = [{"label": label, "icon": icon, "children": build(items)} for label, icon, items in sections]
    return copy.deepcopy(_CACHE[name])


def menu_tree():
    return _cached("menu", MENU)


def admin_menu_tree():
    return _cached("admin", ADMINISTRATION)
