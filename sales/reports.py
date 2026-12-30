"""
Oracle Reports -> web reports.

sales/report_defs.json describes every report of the Oracle menu (sms_menu2.mmb > Reports): its report file(s),
the user parameters (from the parameter form / :binds) and its queries. Every query is a PostgreSQL function
rpt.<report>_q<n>(p_<param> ...) installed from core/sql/report_functions.sql (python manage.py install_report_sql).

A report page shows the parameter form; "Show" runs the functions and displays the data, "Print" opens the
same data in a print layout and "Excel" downloads it as CSV.
"""
import datetime as dt
import json
import re
from decimal import Decimal, InvalidOperation
from functools import lru_cache
from pathlib import Path

from django.db import connection

DEFS_FILE = Path(__file__).resolve().parent / "report_defs.json"
FACTORY_DEFS_FILE = Path(__file__).resolve().parents[1] / "factory" / "report_defs.json"
PROCUREMENT_DEFS_FILE = Path(__file__).resolve().parents[1] / "procurement" / "report_defs.json"
HRM_DEFS_FILE = Path(__file__).resolve().parents[1] / "hrm" / "report_defs.json"
MAX_MASTER_ROWS_WITH_DETAIL = 400        # detail queries run once per master row
MAX_ROWS = 20000


@lru_cache(maxsize=1)
def all_reports():
    defs = json.loads(DEFS_FILE.read_text(encoding="utf-8"))
    for extra in (FACTORY_DEFS_FILE, PROCUREMENT_DEFS_FILE, HRM_DEFS_FILE):
        if extra.exists():
            defs += json.loads(extra.read_text(encoding="utf-8"))
    return {d["key"]: d for d in defs}


def get(key):
    return all_reports().get(key)


# ------------------------------------------------------------------ labels / formatting

LABELS = {
    "no_of_kg": "Qty (Kg)", "rate_per_kg": "Rate/Kg", "c_rate_per_kg": "Rate/Kg", "unit_price": "Unit Price",
    "curren": "Currency", "currenc": "Currency", "del_date": "Delivery Date", "challan_no": "Challan No",
    "lot_no": "Lot No", "do_no": "D.O No", "do_number": "D.O No", "do_date": "D.O Date", "count_code": "Count Code",
    "count_name": "Count", "buyer_code": "Buyer Code", "buyer_name": "Buyer", "lc_number": "L/C No",
    "lc_date": "L/C Date", "lc_value": "L/C Value", "pi_number": "PI No", "pi_no": "PI No", "pi_date": "PI Date",
    "company_name": "Company", "com_name": "Company", "adv_adjust": "Adv. Adjust", "adjust_date": "Adjust Date",
    "rep_status": "Rep. Status", "bank_code": "Bank Code", "bank_name": "Bank", "emp_code": "Employee Code",
    "emp_name": "Employee", "empname": "Marketing Person", "cnt_gp_code": "Group Code", "amount": "Amount",
    "amt": "Amount", "total": "Total", "invoice_no": "Invoice No", "invoice_date": "Invoice Date",
    "com_inv": "Com. Invoice", "doc_date": "Doc Date", "maturity_date": "Maturity", "p_reliz_date": "Realised Date",
    "p_reliz_amnt": "Realised Amount", "bank_ref": "Bill ID", "sl_no": "SL", "unit": "Unit", "status": "Status",
    "remarks": "Remarks", "qnty": "Qty", "value": "Value", "bags": "Bags", "bag": "Bags", "lbs": "Lbs",
}
SUM_HINT = re.compile(r"(^recv$|^issue$|^return$|kg|qty|qnty|quantity|amount|amnt|amt|value|val$|total|bal|adjust|lbs|bag|delvrd|delivrd|"
                      r"sum|outst|pi_qnty|lc_qnty|skfl|deposit|charge|char_|sales|due)", re.I)
NO_SUM = re.compile(r"(rate|price|^sl|_sl$|_no$|^no$|barcode|card|code|year|yer|month|mon$|day|duration|sate|percent|pct|serial|^id$|_id$|"
                    r"conv_rate|con_rate|variance|days)", re.I)


def label(col):
    if col in LABELS:
        return LABELS[col]
    return col.replace("_", " ").strip().title()


def summable(col, typ):
    return typ == "numeric" and bool(SUM_HINT.search(col)) and not NO_SUM.search(col)


_TIME_COL = re.compile(r"time", re.I)
_PLAIN_NO = re.compile(r"(code|^sl|_sl$|year|yer|serial|_id$|^id$|_no$|^no$|barcode|card)", re.I)
_RATE = re.compile(r"(rate|price)", re.I)


def fmt(v, typ=None, col=""):
    if v is None or v == "":
        return ""
    if isinstance(v, dt.datetime):
        if _TIME_COL.search(col):                         # IN_TIME / OUT_TIME: the clock time
            return v.strftime("%H:%M")
        return v.strftime("%d-%m-%Y %H:%M") if (v.hour, v.minute) != (0, 0) else v.strftime("%d-%m-%Y")
    if isinstance(v, dt.date):
        return v.strftime("%d-%m-%Y")
    if isinstance(v, (Decimal, float, int)) and not isinstance(v, bool):
        d = Decimal(str(v))
        if _PLAIN_NO.search(col) and d == d.to_integral_value():
            return str(int(d))
        places = 4 if _RATE.search(col) else 2
        q = d.quantize(Decimal(1) / (Decimal(10) ** places))
        return f"{q:,.{places}f}"
    return str(v)


# ------------------------------------------------------------------ lookups for code columns (Oracle CF_ formulas)

def _lookup(sql):
    with connection.cursor() as cur:
        cur.execute(sql)
        return {str(k).strip(): v for k, v in cur.fetchall() if k is not None}


LOOKUPS = {
    "buyer_code": ("buyer_name", "Buyer", "SELECT buyer_code, buyer_name FROM buyer"),
    "count_code": ("count_name", "Count", "SELECT count_code, count_name FROM count"),
    "bank_code": ("bank_name", "Bank", "SELECT bank_code, bank_name FROM bank"),
    "emp_code": ("emp_name", "Employee", "SELECT emp_code, emp_name FROM employee"),
    "cnt_gp_code": ("group_name", "Count Group", "SELECT cnt_gp_code::text, name FROM count_group"),
}


def decorate(columns, rows):
    """Show names instead of codes (what the Oracle CF_ formulas did): a code column whose name is already in
    the query is hidden; otherwise the code column is replaced by the name (the code stays if no name is found)."""
    names = [c.lower() for c, _ in columns]
    plan = []                                    # (index, action) action: "drop" | "name"
    for i, (c, t) in enumerate(columns):
        base = c.lower()
        if base in LOOKUPS:
            plan.append((i, "drop" if LOOKUPS[base][0] in names else "name"))
    if not plan:
        return columns, rows
    action = dict(plan)
    maps = {columns[i][0].lower(): _lookup(LOOKUPS[columns[i][0].lower()][2]) for i, a in plan if a == "name"}
    new_cols = []
    for i, (c, t) in enumerate(columns):
        a = action.get(i)
        if a == "drop":
            continue
        new_cols.append((LOOKUPS[c.lower()][0], "text") if a == "name" else (c, t))
    new_rows = []
    for r in rows:
        out = []
        for i, v in enumerate(r):
            a = action.get(i)
            if a == "drop":
                continue
            if a == "name":
                key = str(int(v)) if isinstance(v, Decimal) and v == v.to_integral_value() else str(v or "").strip()
                v = maps[columns[i][0].lower()].get(key) or key
            out.append(v)
        new_rows.append(out)
    return new_cols, new_rows


def shown_column(col):
    """Column name as shown on the page (buyer_code -> buyer_name)."""
    c = col.lower()
    return LOOKUPS[c][0] if c in LOOKUPS else col


# ------------------------------------------------------------------ parameters

def default_value(p):
    today = dt.date.today()
    if p.get("default") == "dd":                 # HRM reports: day / month / year of today
        return f"{today.day:02d}"
    if p.get("default") == "mm":
        return f"{today.month:02d}"
    if p.get("default") == "yyyy":
        return str(today.year)
    if p.get("default"):                         # a fixed default (e.g. "01" for the first day)
        return p["default"]
    if p["type"] == "date":
        return today.replace(day=1) if p["label"] == "From date" else today
    if re.fullmatch(r"(?i)yer|year|p_?year", p["name"]):
        return str(today.year)
    return ""


def clean_params(variant, data):
    """Request values -> {param: python value}; empty optional values become NULL (Oracle NVL(:p,'%') = all)."""
    out, errors = {}, []
    for p in variant["params"]:
        raw = (data.get(p["name"]) or "").strip()
        if raw == "":
            out[p["name"]] = None
            continue
        if p["type"] == "date":
            try:
                out[p["name"]] = dt.date.fromisoformat(raw)
            except ValueError:
                errors.append(f"{p['label']}: enter a date")
        elif p["type"] == "numeric":
            try:
                out[p["name"]] = Decimal(raw)
            except InvalidOperation:
                errors.append(f"{p['label']}: enter a number")
        else:
            out[p["name"]] = raw
    return out, errors


# ------------------------------------------------------------------ running

def call(func, params, types, values, links=None):
    args, vals = [], []
    for name in params:
        args.append(f"p_{name} => %s::{types.get(name, 'text')}")
        vals.append(values.get(name))
    for name, v in (links or {}).items():
        args.append(f"p_{name} => %s::{types.get(name, 'text')}")
        vals.append(v)
    with connection.cursor() as cur:
        cur.execute(f"SELECT * FROM rpt.{func}({', '.join(args)}) LIMIT {MAX_ROWS + 1}", vals)
        return cur.fetchall()


def run(variant, values):
    """-> list of sections: {title, columns:[(name,type,label,sum)], rows, totals, children(optional)}"""
    ptypes = {p["name"]: p["type"] for p in variant["params"]}
    data_secs = [s for s in variant["sections"] if s.get("ok") and not s.get("header")]
    results, by_func = [], {}
    for s in data_secs:
        if s.get("links"):
            continue
        rows = call(s["func"], s["params"], ptypes, values)
        res = _section(s, rows)
        results.append(res)
        by_func[s["func"]] = (s, res)
    # detail (linked) queries: run for each row of the query that has the linked columns
    for s in data_secs:
        if not s.get("links"):
            continue
        link_cols = list(s["links"].keys())
        master = None
        for f, (ms, mres) in by_func.items():
            if all(c in [c2 for c2, _ in ms["columns"]] for c in link_cols):
                master = (ms, mres)
                break
        if not master:
            rows = call(s["func"], s["params"], ptypes, values, {c: None for c in link_cols})
            results.append(_section(s, rows))
            continue
        ms, mres = master
        cols = [c for c, _ in ms["columns"]]
        ltypes = {**ptypes, **{c: t for c, t in ms["columns"]}}
        groups, seen = [], set()
        for r in mres["raw"][:MAX_MASTER_ROWS_WITH_DETAIL]:
            key = tuple(r[cols.index(c)] for c in link_cols)
            if key in seen:
                continue
            seen.add(key)
            rows = call(s["func"], s["params"], ltypes, values, dict(zip(link_cols, key)))
            if rows:
                head = ", ".join(f"{label(c)}: {fmt(v, None, c)}" for c, v in zip(link_cols, key))
                groups.append((head, rows))
        sec = _section(s, [r for _, g in groups for r in g])
        sec["groups"] = [(h, _section(s, g)) for h, g in groups]
        sec["truncated_groups"] = len(mres["raw"]) > MAX_MASTER_ROWS_WITH_DETAIL
        results.append(sec)
    return results


# values that belong to a parent record and repeat on every line of it (one line per PI / count / challan):
# counted once per parent in totals, like Oracle Reports summed them in the parent group.
# column -> key column sets to try (the first set whose columns are all in the report is used)
ONCE_PER = {
    "lc_value": [("lc_number",), ("lc_no",)],
    "lc_amount": [("lc_number",), ("lc_no",)],
    "lc_qty": [("lc_number", "count_code"), ("lc_number",)],
    "lc_qnty": [("lc_number", "count_code"), ("lc_number",)],
    "pi_value": [("lc_number", "pi_number"), ("pi_number",), ("pi_no",)],
    "pi_qty": [("pi_number", "count_code"), ("pi_number",)],
    "pi_kg": [("pi_number", "count_code"), ("pi_number",)],
    "pi_amt": [("pi_number", "count_code"), ("pi_number",)],
    "do_kg": [("do_number", "count_code"), ("do_no", "count_code"), ("do_number",), ("do_no",)],
    "do_amt": [("do_number", "count_code"), ("do_no", "count_code"), ("do_number",), ("do_no",)],
}


def column_total(cols, rows, i):
    name = cols[i]["name"].lower()
    names = [c["name"].lower() for c in cols]
    def have(c):                                 # key column, or its name column when the code is hidden
        return c if c in names else (LOOKUPS[c][0] if c in LOOKUPS and LOOKUPS[c][0] in names else None)
    keys = next(([have(c) for c in k] for k in ONCE_PER.get(name, []) if all(have(c) for c in k)), None)
    if keys:
        idx = [names.index(k) for k in keys]
        seen, total = set(), Decimal(0)
        for r in rows:
            k = tuple(r[j] for j in idx)
            if k in seen or r[i] is None:
                continue
            seen.add(k)
            total += Decimal(str(r[i]))
        return total
    return sum((Decimal(str(r[i])) for r in rows if r[i] is not None), Decimal(0))


def _is_count(s, col):
    """EMP_NO that is a head count (COUNT(EMP_NO) EMP_NO) in the Oracle query"""
    return bool(re.search(r"count\s*\([^)]*\)\s*(as\s+)?" + col + r"\b", s.get("oracle") or "", re.I))


def hrm_display_ids(columns, rows, s):
    """HRM reports show the Employee ID (Employee ID Setting, e.g. IPDC-0012) wherever the Oracle report showed
    the employee no / card no: EMP_NO by EMP_ID of the row, else by the card no it holds; EMP_ID alone too."""
    names = [c for c, _ in columns]
    targets = [c for c in ("emp_no", "emp_id") if c in names and not _is_count(s, c)]
    if not rows or not targets or ("emp_id" in targets and "emp_no" in targets and False):
        return columns, rows
    try:
        with connection.cursor() as cur:
            cur.execute("SELECT emp_id, barcode_no, emp_display_id FROM hrm_employee "
                        "WHERE coalesce(trim(emp_display_id), '') <> ''")
            data = cur.fetchall()
    except Exception:
        return columns, rows
    if not data:
        return columns, rows
    by_id = {str(int(e)): d.strip() for e, _b, d in data if e is not None}
    by_card = {str(b).strip().lstrip("0") or "0": d.strip() for _e, b, d in data if b not in (None, "")}

    def card(v):
        txt = str(v).strip()
        head, sep, tail = txt.partition("/")          # EMP_NO||'/'||GENDER
        if isinstance(v, Decimal) and v == v.to_integral_value():
            head = str(int(v))
        d = by_card.get(head.lstrip("0") or "0")
        return (d + sep + tail) if d else v

    ie = names.index("emp_id") if "emp_id" in names else None
    rows = [list(r) for r in rows]
    for r in rows:
        if "emp_no" in targets:
            i = names.index("emp_no")
            d = by_id.get(str(int(r[ie]))) if ie is not None and isinstance(r[ie], (int, Decimal)) else None
            if d and isinstance(r[i], str) and "/" in r[i]:
                d += "/" + r[i].split("/", 1)[1]               # keep the '/M' (gender) of EMP_NO||'/'||GENDER
            r[i] = d if d else (card(r[i]) if r[i] not in (None, "") else r[i])
        elif "emp_id" in targets and ie is not None and isinstance(r[ie], (int, Decimal)):
            r[ie] = by_id.get(str(int(r[ie])), r[ie])
    columns = [(c, "text") if c in targets and not (c == "emp_id" and "emp_no" in targets) else (c, ty)
               for c, ty in columns]
    return columns, rows


def _section(s, rows):
    truncated = len(rows) > MAX_ROWS
    rows = rows[:MAX_ROWS]
    raw = rows
    if s["func"].startswith("f_hr_"):            # HRM: EMP_CODE etc. are HRM codes, not the head office lists
        columns = [tuple(c) for c in s["columns"]]
        columns, rows = hrm_display_ids(columns, rows, s)
    else:
        columns, rows = decorate([tuple(c) for c in s["columns"]], rows)
    labels = {}
    if s.get("show"):                            # the Oracle layout: these columns, in this order, with these headings
        names = [c for c, _ in columns]
        keep = [(names.index(c), lbl) for c, lbl in s["show"] if c in names]
        if keep:
            columns = [columns[i] for i, _ in keep]
            rows = [[r[i] for i, _ in keep] for r in rows]
            labels = {columns[j][0]: lbl for j, (_, lbl) in enumerate(keep) if lbl}
    if s["func"].startswith("f_hr_"):
        for c in ("emp_no", "emp_id"):
            if c in [x for x, _ in columns] and not _is_count(s, c):
                labels[c] = "Employee ID"
    cols = [{"name": c, "type": t, "label": labels.get(c) or label(c), "sum": summable(c, t), "num": t == "numeric"}
            for c, t in columns]
    totals = []
    for i, c in enumerate(cols):
        if c["sum"]:
            totals.append(column_total(cols, rows, i))
        else:
            totals.append(None)
    return {"func": s["func"], "columns": cols, "rows": rows, "raw": raw, "totals": totals,
            "has_totals": any(t is not None for t in totals), "truncated": truncated}


def group_rows(sec, col_index):
    """Rows grouped by one column, with sub totals (the 'Group by' choice on the page)."""
    groups, order = {}, []
    for r in sec["rows"]:
        k = r[col_index]
        if k not in groups:
            groups[k] = []
            order.append(k)
        groups[k].append(r)
    out = []
    for k in order:
        rows = groups[k]
        tot = [column_total(sec["columns"], rows, i) if c["sum"] else None
               for i, c in enumerate(sec["columns"])]
        out.append({"key": k, "rows": rows, "totals": tot})
    return out
