# Marketing ERP – Django + PostgreSQL

Migration of the Oracle Forms 6i "Marketing" system (Oracle schema `SMS`) to a web app.

```
erp_web/
├── core/                       all data models (80 tables) + Oracle import + ported PL/SQL
│   ├── models.py               all 80 tables, in sections:
│   │     MASTERS (14) · SALES PI/LC/DO (15) · EXPORT DOCS (9)
│   │     PRODUCTION (36) · LOGISTICS (6)
│   ├── queries.py              Oracle functions + views rewritten in Python
│   ├── admin.py                list/search/edit screen for every table in /admin/
│   └── management/commands/import_oracle.py   copies all Oracle data into PostgreSQL
├── sales/                      PI Entry screen (PI_ENTRY.fmb)
└── docs/form_inventory.csv     all 172 forms, grouped by module
```

## 1. Install PostgreSQL (Windows)
1. Installer: https://www.postgresql.org/download/windows/ (16 or 17). Keep port 5432.
2. In **SQL Shell (psql)** or pgAdmin:
   ```sql
   CREATE USER erp WITH PASSWORD 'choose-a-password';
   CREATE DATABASE erp OWNER erp ENCODING 'UTF8';
   ```

## 2. Set up
```cmd
cd D:\Marketing\erp_web
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env            (then edit .env)
python manage.py makemigrations core
python manage.py migrate
python manage.py createsuperuser
```

## 3. Copy the data from Oracle (19c - no Instant Client needed)
`.env`: `ORACLE_DSN=<server-ip>:1521/<service_name>` (service name from `lsnrctl status`).
```cmd
python manage.py import_oracle --dry-run      (test - nothing saved, full report)
python manage.py import_oracle                (copy everything)
python manage.py import_oracle --replace      (empty and reload everything)
python manage.py import_oracle --replace --tables PI_MASTER PI_DETAILS   (reload some tables)
```
The report lists: rows per table, orphan detail rows skipped, duplicate keys skipped,
placeholder masters created ("UNKNOWN <code>") and text that was too long. **Send me the dry-run report.**

## 4. Run
```cmd
python manage.py runserver 0.0.0.0:8000
```
* http://localhost:8000 → PI screen
* http://localhost:8000/admin/ → every table (master data can be maintained here right away)

## 5. How the Oracle tables were converted
* **Same table and column names** (lower case) → reports and SQL are easy to port.
* Every table gets an `id` primary key (most Oracle tables had none).
* Oracle natural keys stay and are **unique**: BANK_CODE, BUYER_CODE, COUNT_CODE, EMP_CODE, PI_NUMBER,
  LC_NUMBER, DO_CODE, INV_CODE, INV_NO, TRAN_MST_ID (challan, trip, stock, SKFL …).
* **Foreign keys** are now enforced (were missing in Oracle):
  * header → detail: PI_MASTER→PI_DETAILS, LC_MASTER→LC_DETAIL/LC_AMNT_DTL, DO_MASTER→DO_DETAIL/DO_COUNT_CH_DT,
    BILL_MASTER→BILL_DET/BILL_DETAIL, BILL_EXCHANGE→BILL_EXCHANGE_DET, CHALLAN_MST→CHALLAN_DTL, TRIP_MST→TRIP_DTL,
    plus the 6 FKs Oracle already had (COUNT_STOCK, PI_PROD, SKFL chain, MCN_PROD→UNIT_PROD)
  * codes → masters on the main tables (buyer, bank, count, employee)
* Relations that exist only "by convention" (machine-booking chains, LC_DEL→LC_MASTER, DOC_PI …) are kept as
  plain columns with a comment in the model; they become FKs when that module's screens are built and the data is clean.
* Table `COUNT` → model `YarnCount` (table name stays `count`).
* New column `buyer.default_nego_bank` replaces the hard-coded buyer list in PI_ENTRY (filled by the import).
* **Not migrated:** `LOGIN`, `USER_LOG`, `USER_MST` – they store passwords in plain text (max 8 chars).
  Users are recreated in Django (`/admin/` → Users) with hashed passwords and per-screen permissions.

## 6. Things found in your schema (please check)
1. **`CF_ST` function is broken in Oracle**: it only returns a value in the ELSE branch, so `CF_ST('VA')`
   and `CF_ST('IN')` raise ORA-06503. The Python version returns Valid / Expired / Lc.
2. **`PI_NUM` returns characters 11–28** of the PI list – looks like a workaround; confirm what reports expect.
3. **`BILL_EXCHANGE.INV_NO` is not unique in Oracle** but detail rows join on it. Duplicates will show in the report.
4. **Count codes have mixed types**: `COUNT.COUNT_CODE` is text, but `DO_COUNT_CH_DT.CH_COUNT_CODE`,
   `AD_PI_DETAILS.AD_COUNT_CODE`, `ORDER_COLLEC_DTL.COUNT_CODE` are numbers – kept as plain columns for now.
5. **`PI_MASTER` has no `COMENT` or `LC_NO` columns** – those were display-only items in the form
   (LC number comes from `LC_DETAIL`). `MC_STAT` (validity days) is text in Oracle.
6. Possible work/temp tables – may not need a screen: `TEMP_DO`, `REP_COUNT`, `APPROV_STATUS`, `ORD_COLL_STAT`, `VAL_PI`, `DO_EXTRA`.
7. Your export had **functions and views only** – no sequences, triggers, procedures or packages. If they exist,
   they're in another schema or weren't exported; please check `SELECT object_type, COUNT(*) FROM user_objects GROUP BY object_type;`.
8. All tables are in the `SYSTEM` tablespace on Oracle (not relevant after migration, but risky while Oracle stays in use).

## 7. Next
LC_ENTRY → do_entry → BILL_ENTRY → doc/realisation → challan → machine booking, using the PI screen as the pattern.

## Generic screens (sales/screens.py + sales/screen_defs.py)

Challan, Bill, Bill of Exchange, the three document screens, PI/L/C audit, PI status and the
production-planning screens are not hand-written views. Each is one `Screen(...)` in
`sales/screen_defs.py`, served at `/s/<key>/` by `sales/screen_views.py`:

* `mode="master"` – one record + detail blocks (`Child`). Details are linked by value
  (`parent_key` on the master, `link` on the detail), so Oracle tables without foreign keys work too.
  `drill="<screen key>"` puts an **Open** button on each saved detail line (next level).
* `mode="grid"` – an editable list with filters (PI Audit, L/C Audit, PI Status).
* `mode="group"` – rows that share header values (Challan Entry: LC_DEL rows of one challan).

Hooks: `fill` (a field's value fills other fields and empty detail lines, like KEY-NEXT-ITEM),
`clean` (validations), `store` / `numbers` / `key_field` (values computed on save), `after_save`.
To change a screen, edit its definition; the templates are shared (`screen_*.html`).

## Reports (Oracle Reports -> PostgreSQL functions + web pages)

Every item of the Oracle menu's *Reports* has a page at `/report/<key>/`:
parameter form (from the Oracle parameter form / report parameters) -> **Show** (on screen, with totals and an
optional *Group by*), **Print** (print layout, A4 portrait/landscape) and **Excel (CSV)**.

* `core/sql/report_functions.sql` - one PostgreSQL function per Oracle report query: `rpt.<report>_q<n>(p_<param> ...)`.
  Translated from the SQL inside the `.rep`/`.rdf` files (NVL/DECODE/(+) joins/SYSDATE/... converted; Oracle's
  `'' = NULL` handled). Detail queries that used `:COLUMN` of a master query run once per master row.
* `core/sql/oracle_functions.sql` - the SMS Oracle functions (PI_ARR, LC_COUNT_QTY, DEL_COMP, COUNT_CONVRT ...).
* `core/sql/report_views.sql` - Oracle views LC_DELIVERY_VIEW, CHALLAN_WISE_BILL, INCOM_DEL_VIEW.
* `sales/report_defs.json` - which functions/parameters each menu report uses (labels, lists, optional = "all").

Installed by migration `0009_report_sql`; after editing a `.sql` file run `python manage.py install_report_sql`.
