# Spinning Mills Management (ERP web)

Web version of the Oracle Forms 6i / Reports desktop ERP of the spinning mills
(Mosharaf Composite Textile Mills Ltd. and group companies; Oracle schema SMS).
Built with Django 5.2 + PostgreSQL. Repository: kazisabuz/erp-web (private).

## Modules
- **Head office (Marketing)** - app `sales`, models in `core`: PI, L/C, D.O. (credit / cash / export /
  adjustment), challan, bill, documents, audits, 91 head office reports, master forms.
- **Factory Module** - app `factory` (S_ERP forms):
  - Raw Cotton Store - purchase/opening, rest purchase, issue, sales, invisible loss, weight gain, D.O., landed weight
  - Waste Cotton - receive, purchase, D.O., sales, weight gain, issue
  - Yarn Store - count, party, receive, sales, return, replacement, compensation, recon, sample, add/deduct, sales D.O.
  - Production - production entry, counts, interruption purpose, shift incharge, shifts
  - Spare Parts - unit convert, locations, supplier, group entry, item entry, part no, opening, requisition,
    purchase, issue, return, gate pass
  - 56 factory reports

## Procurement module (sms_menu.mmb > Procurement, Oracle schema AMAN_FAC)
- No DDL backup: the tables were rebuilt from the forms (`procurement/models.py`, see `procurement/TABLES.md`).
- Setup: supplier category, supplier list (ST_SUPPLIER), bank list (PR_BANK), conditions, raw cotton group.
- Flow: Requisition (PR_REP_MST tran_type RG) -> approval Store Manager -> ED -> MD -> All Approval
  (status, qty, price per line) -> Normal Purchase / Work Order / Export Purchase (tran_type PUR, lines copied
  from the approved requisition) ; Booking (BOK) -> L/C Info ; Procurement Planning ; Bill Entry.
- Work order no: ASML/SPR-<req no 5 digits>/<yy>/WO-<n>.
- 10 reports (`procurement/report_defs.json`, `core/sql/procurement_report_functions.sql`).
- Not converted: Return/Replace (Ret_sp_item.fmb not received), Vehicle Scheduler, Bank Forecasting.

## Master Data (masterdata app) - one list per master
- All master models are in `masterdata/models.py` (they keep app_label core/factory/procurement, so the
  tables and migration history did not move). All master forms are only in the Master Data menu.
- Single lists (merged by `masterdata/migrations/0001_merge_lists.py`, SQL in `masterdata/sql/merge_masters.sql`):
  Count = COUNT (+PROD_COUNT), Supplier = ST_SUPPLIER (+RC_SUPPLIER, WC_SUPP_INFO), Bank = BANK (+procurement bank),
  Buyer = BUYER (+RC_BUYER_INFO), Party = PARTY (+RC_PARTY_INFO, WC_PARTY, YS_PARTY),
  Cotton group = RC_COTTON_GP (+ROW_COTTON_GROUP).
- Same name (case/spaces ignored) -> one record; entries that used an old id were re-pointed (MD_ID_MAP).
  Old tables kept as MD_OLD_<name>; views with the old names serve the report SQL.
- import_oracle loads the old Oracle lists into MD_OLD_* and runs md_merge_all() again.

## How it is put together
- Entry forms: generic screen engine `sales/screens.py` + `sales/screen_views.py`; factory screens in
  `factory/screen_defs.py` (Oracle trigger logic: numbering, required fields, stock checks, kg/lbs).
- Reports: each Oracle report query is a PostgreSQL function in schema `rpt`
  (`core/sql/report_functions.sql`, `core/sql/factory_report_functions.sql`), report pages from
  `sales/report_defs.json` and `factory/report_defs.json`.
- Menu: `erp_web/menu.py`.
- Master Data: every master table of all modules in one numbered menu (`MASTER_DATA_SECTIONS` in
  `erp_web/menu.py`) and one page at `/master/` (`erp_web/views.py`, `templates/master_data.html`),
  group before items. Each form is in ONE menu only: master forms only in Master Data (module Setup
  menus removed); L/C Audit, Challan, PI Status only in Input Screen.

## Install / update
    python manage.py migrate
    python manage.py import_oracle        (only when copying data from Oracle)
    python manage.py install_report_sql
    python manage.py runserver

## Open items
- Production report tables from the other Oracle schema (TRAN_MST_WIND, TRAN_MST_BACK, TRAN_MST_MAN,
  MIS_*, SIGNATURE ...) - run export_production_tables.sql and add them.
- Daily Production form (bdr_production.fmb) not received yet.
- Procurement Return/Replace form (Ret_sp_item.fmb) not received yet.
- Accounts voucher posting from the sales D.O. forms (Accounts module not in this project).
