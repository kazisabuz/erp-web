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
- **Procurement** - app `procurement` (see below).
- **HRM** - app `hrm` (see below).

## Procurement module (sms_menu.mmb > Procurement, Oracle schema AMAN_FAC)
- No DDL backup: the tables were rebuilt from the forms (`procurement/models.py`, see `procurement/TABLES.md`).
- Setup: supplier category, supplier list (ST_SUPPLIER), bank list (PR_BANK), conditions, raw cotton group.
- Flow: Requisition (PR_REP_MST tran_type RG) -> approval Store Manager -> ED -> MD -> All Approval
  (status, qty, price per line) -> Normal Purchase / Work Order / Export Purchase (tran_type PUR, lines copied
  from the approved requisition) ; Booking (BOK) -> L/C Info ; Procurement Planning ; Bill Entry.
- Work order no: ASML/SPR-<req no 5 digits>/<yy>/WO-<n>.
- 10 reports (`procurement/report_defs.json`, `core/sql/procurement_report_functions.sql`).
- Not converted: Return/Replace (Ret_sp_item.fmb not received), Vehicle Scheduler, Bank Forecasting.

## HRM module (app `hrm`, Oracle schema HRM: HR_Management_System payroll + older HRM)
- Tables: `hrm/models.py`, 151 tables `hrm_<oracle name>` from HRM_TABLE.sql (TOAD export of schema HRM,
  structure only; tools/gen_hrm2_models.py). Not copied: login / password / rights tables (USER_MST, USER_PW,
  PASS, GRANT_MODULE, MODULE_*), accounts (AC_*, TRAN_MST), AUDIT_TRAIL, TEST, PHARMACY_INFO.
  Migration 0003 adds the payroll tables and re-creates EMPLOYEE, SHIFT, TRANSFER, BONUS, COMPANY_INFO (changed).
- Forms (hrm/screen_defs.py) follow MENU.mmb of HR_Management_System: Employee, Payroll, Payroll Utilities,
  Rule Setup; setup lists in HRM > Setup. The .fmb files in the FORM folder are older
  than the schema, so every form is built on the current table. Then the older HRM forms (recruitment, training,
  evaluation, equipment, loans ...) in the HR - ... groups. EMP_CODE_CODE of the older tables = EMPLOYEE.EMP_ID.
- Menu items with no table in the HRM schema (not built): Bank, City, Floor, Nationality, Dollar Rate,
  Advance Salary, Advance Salary Rule, OT Deduction, Ex OT Deduction, Copy File. Allowance / Deduction
  Adjustment = Other Allowance / Other Deduction.
- Processes (hrm/payroll.py, pages in hrm/views.py): Salary Process = PROC_SALARY_PROCESS with PROC_FIND_STATUS,
  PROC_FIND_OT_AND_EARLY_OUT, PROC_FIND_WEEKDAY (day by day, same rounding as Oracle; a paid sheet is not
  changed); Bonus Process = PROC_BONUS; Shift Transfer = SHIFT_TRANSFER.fmb (attendance of a day -> new shift);
  Data Download = DOWNLOAD.fmb (machine file CODE#CARD#YYYY/MM/DD#HH:MI:SS -> ATTND_LOG -> ATTENDANCE).
- Form triggers carried over: attendance times typed HH:MI on the row date (sales.screens.TIME_ON), out >= in,
  one row per employee/day; increment amount from INCREAMENT_TYPE % (latest effective date), employee gross
  updated / restored on delete, only the last increment deletable; transfer updates / restores the employee;
  leave register VERIFY_LEAVE (present day, holiday, overlapping leave), max times, gap, service period,
  maternity leave only for women, balance (LEAVE_HALF_DAYS or present days / DIV_DAY + opening leave);
  card no unique for active employees; unique keys of ATTENDANCE_BALANCE, OPENING_LEAVE, BONUS_DETAIL ...
- Still to do: the 77 payroll reports (need the current HRM views V_SALARY, V_LEAVE, EMP_UNIT ...),
  PROC_BAL_SALARY_PROCESS / PROC_ADJ_SALARY_PROCESS (balance sheets), PROC_EARN_LEAVE.
  Old menu_HRM.mmb reports were written for the 2009 EMPLOYEE table: only Designation Wise Job
  Responsibilities still works.
- Data: `python manage.py import_oracle --app hrm` with HRM_ORACLE_USER / HRM_ORACLE_PASSWORD (/ HRM_ORACLE_DSN)
  in .env; `--skip DTYLOG_OLD ATTND BKTRN` leaves out raw punch logs.
### HRM layout (23-12-2026)
- All HRM screens use their own templates: hrm/templates/hrm/screen_form.html, screen_grid.html, screen_list.html,
  process.html and the style hrm/templates/hrm/_hrm_css.html (white header with Save/F10, cards, labels above inputs,
  detail blocks as tabs, side panel with summary). sales/screen_views.py picks them when the model is in the hrm app.
- Compact look (23-12-2026, after the user's "Personal Information" sample): grey-bar panels that fold,
  label on the left / input on the right, 28px fields, right column with a profile card (name, card no,
  designation, place, age, service length, profile completeness) and side panels.
- Screen.sections items: (title, [fields]) or {"title", "fields" | "tabs": [(title, [fields])], "cols": 1|2,
  "side": True}. Employee: General Data (tabs General Information / Contact), Current Assignments,
  Workstation Details, Payroll & Benefits, side panel Personal Details; detail blocks in "Other Details" tabs.
  Fields not named go to "Details". hrm/templates/hrm/_lr_field.html draws one label-left field.
- Screen.blank_open = True on every HRM entry screen (not HRM > Setup, not Salary/Bonus/Leave Rule):
  the menu opens an empty form / empty rows; saved records only by Find (master) or Show saved (grid).
  To show saved rows again on one screen: S.get("<key>").blank_open = False at the end of hrm/screen_defs.py.

### Leave Application / Approval (23-12-2026, web-only, not in the Oracle forms)
- Tables: hrm_leave_application (HrmLeaveApplication), hrm_user_employee (HrmUserEmployee); migration 0004.
- Pages (hrm/views.py, hrm/leave.py): HRM > Payroll > Leave Application (/hrm/leave/apply/),
  Leave History and Cancellation (/hrm/leave/my/), Leave Approval (/hrm/leave/approvals/).
- Who is the user: HRM > Setup > User - Employee, else user name = card no (BARCODE_NO).
  HR = superuser or permission hrm.change_hrmleaveregister: may apply for anyone and approve anything.
- Flow: with a reliever W -> reliever approves -> P; supervisor = EMPLOYEE.MGR (Reports To) approves -> A
  (a LEAVE_REGISTER row is made, lv_sl_no kept) or rejects -> J. The employee may cancel while W/P -> C.
- Checks = LEAVE_REGISTER.fmb checks (_leave_checks) + overlap with waiting applications + balance minus
  pending days; rechecked at final approval. Attachment kept in the table (max 5 MB).

### One list from HRM for the whole project (23-12-2026)
- Employee, department, section, designation, unit and company of Commercial / Factory / Procurement are the
  HRM lists (Employee Information, HRM > Setup). Migration hrm 0006 runs hrm/sql/hrm_masters.sql:
  EMPLOYEE + EMP_INFO -> HRM_EMPLOYEE (by name, never added), DEPT -> HRM_DEPT, SECTION -> HRM_SECTION,
  DESIGNATION -> HRM_DESIG, COMPANY_INFO -> HRM_COMPANY_INFO (no match -> added). Names compared without case,
  spaces and punctuation. Old ids re-pointed (md_id_map, lists hm_*), FKs to the old tables dropped, old tables
  kept as md_old_<name>, views with the old names/columns over the HRM tables (reports keep working).
  Buyer merchandiser / commercial person names rewritten to the HRM spelling.
- Unmatched old employees: table hm_unmatched; they stay visible in the views with their old number
  (unless that number is an HRM emp_id).
- HRM company has the print fields now (short name = the value saved in PI/LC/Challan, phones, email, factory
  address); COMP_LOGO is unchanged.
- Lists: "employee", "employee_name", "fac_emp" = active HRM employees; "fac_dept" = HRM department.
- Removed forms: Company (company), Employee (Head Office) (employee), Module Related Employee (sp_user);
  Master Data > 1 links to the HRM forms.

### Employee ID (23-12-2026)
- hrm_employee.emp_display_id (unique, web only) e.g. IPDC-0001; format in hrm_setting (EMP_ID_PREFIX,
  EMP_ID_DIGITS), page HRM > Setup > Employee ID Setting (also gives IDs to employees without one).
- New employee: empty ID -> next number of the prefix (hrm/empid.py next_id). Typed IDs allowed (unique).
- Every employee list (hrm_emp, employee, fac_emp, leave pages, grids) shows "Name (Employee ID)"; searches
  include the ID. Leave pages also accept the Employee ID as user name. Migration hrm 0007.

### Audit columns + users from employees (23-12-2026)
- Every table (all apps) has created_on, created_by, ip_address (core/audit.py: add_audit_fields at the end of
  each models.py; migrations core 0011, factory 0007, procurement 0004, hrm 0008 made by
  tools/gen_audit_migrations.py). A model that already had a field of that name keeps it (PI/L/C/D/O).
  Not on the view models (Employee, EmpInfo, CompanyInfo, Dept, Section, Designation).
- Filled for NEW rows saved during a request (pre_save + core.audit.AuditMiddleware, also added by
  CoreConfig.ready): created_by = the user's Employee ID (User - Employee link, else user name = Employee ID /
  card no, else the user name), ip_address = client IP. bulk_create: core.audit.stamp(obj) first.
- Administration > Users: Users (by Employee) /hrm/users/, New User from Employee (user name = Employee ID,
  password, roles, active / admin pages / superuser); saves the User - Employee link.

### User rights (23-12-2026) - core/rights.py
- Role = Django group. Rights per menu item: View / Add / Edit / Delete (core_role_right: group, key,
  can_view/add/edit/delete). Key: screen:<screen key> (drill-down screens use their top screen),
  report:<key> (View only), page:<pi|lc|do|salary_process|...|users|rights> (process pages: View + Edit = run).
- Administration > Users > Roles & Rights (/rights/): roles, copy a role, tick grid by module (search, column
  "all", row "all"), users of the role. Switch "Rights checking ON/OFF" (core_app_setting RIGHTS_ON) - superuser
  only; OFF = as before. Superusers always everything.
- ON: menu shows only View items (context processor filter_menu), RightsMiddleware (added by CoreConfig.ready)
  refuses GET without View, POST new without Add, change/run without Edit, delete without Delete; grids check
  each row. URLs of no menu item (dashboard, leave pages, lookups) stay open. 403.html explains.
- Old Django permission checks (PI/LC/DO delete, screens, HRM processes, HR of leave) are used only when
  checking is OFF. Leave HR = Edit right on Leave Register.

### Login page (23-12-2026)
- templates/registration/login.html (Option 1: white curve left, colour right). Every text, both colours and the
  logo width come from core_app_setting LOGIN_* (defaults in core/site_settings.py); the logo from
  core_app_image LOGIN_LOGO (/login-logo/, else the company logo of sales/printing.logo_bytes).
- Administration > Settings > Login Page (/settings/login/, right page:login_setting), Preview without signing out.
- erp_web/settings_views.LoginView serves /login/. Migration core 0013 (core_app_image).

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
