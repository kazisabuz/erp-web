"""write <app>/migrations/00xx_audit_fields.py: AddField created_on / created_by / ip_address for every model"""
import ast, sys, os
root = sys.argv[1]
VIEW = {"Employee", "EmpInfo", "CompanyInfo", "Dept", "Section", "Designation"}
AUDIT = ("created_on", "created_by", "ip_address")
FIELD = {"created_on": "models.DateTimeField(blank=True, editable=False, null=True)",
         "created_by": "models.CharField(blank=True, editable=False, max_length=50, null=True)",
         "ip_address": "models.GenericIPAddressField(blank=True, editable=False, null=True)"}
per_app = {}
for app in ("core", "factory", "procurement", "masterdata", "hrm"):
    tree = ast.parse(open(f"{root}/{app}/models.py").read())
    for c in tree.body:
        if not isinstance(c, ast.ClassDef):
            continue
        if not any(ast.unparse(b) in ("models.Model",) for b in c.bases):
            print("skip (base)", app, c.name, [ast.unparse(b) for b in c.bases]); continue
        label, abstract, managed = app, False, True
        have = set()
        for st in c.body:
            if isinstance(st, ast.ClassDef) and st.name == "Meta":
                for m in st.body:
                    if isinstance(m, ast.Assign):
                        k = m.targets[0].id
                        if k == "app_label": label = m.value.value
                        if k == "abstract": abstract = m.value.value
                        if k == "managed": managed = m.value.value
            if isinstance(st, ast.Assign) and isinstance(st.targets[0], ast.Name) and isinstance(st.value, ast.Call):
                fn = getattr(st.value.func, "attr", "")
                if fn.endswith("Field") or fn in ("ForeignKey", "OneToOneField"):
                    have.add(st.targets[0].id)
                    for kw in st.value.keywords:
                        if kw.arg == "db_column": have.add(kw.value.value)
        if abstract or not managed or c.name in VIEW:
            print("skip", app, c.name); continue
        add = [a for a in AUDIT if a not in have]
        if add:
            per_app.setdefault(label, []).append((c.name.lower(), add))
LAST = {"core": "0010_master_lists", "factory": "0006_remove_merged_lists", "procurement": "0003_remove_merged_lists",
        "hrm": "0007_emp_display_id"}
NUM = {"core": "0011", "factory": "0007", "procurement": "0004", "hrm": "0008"}
for app, rows in per_app.items():
    ops = "\n".join(f'        migrations.AddField("{m}", "{f}", {FIELD[f]}),' for m, fs in rows for f in fs)
    deps = [f'("{app}", "{LAST[app]}")']
    if app != "hrm":
        deps.append('("hrm", "0006_project_masters")')   # the lists that became views are done first
    path = f"{root}/{app}/migrations/{NUM[app]}_audit_fields.py"
    open(path, "w").write(f'''from django.db import migrations, models


class Migration(migrations.Migration):
    """audit columns created_on / created_by / ip_address on every table (core/audit.py fills them);
    nullable, so adding them is quick on big tables"""

    dependencies = [{", ".join(deps)}]

    operations = [
{ops}
    ]
''')
    print(app, len(rows), "models,", sum(len(f) for _, f in rows), "fields ->", path)
