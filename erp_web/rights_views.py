"""Administration > Users > Roles & Rights: roles (auth groups), their users, and a tick grid of the menu:
View / Add / Edit / Delete per menu item (core/rights.py)."""
from django.contrib import messages
from django.contrib.auth import get_user_model
from django.contrib.auth.decorators import login_required
from django.contrib.auth.models import Group
from django.db import transaction
from django.db.models import Count
from django.shortcuts import get_object_or_404, redirect, render

from core import rights as R
from core.models import RoleRight

from .menu import ADMINISTRATION, MENU

User = get_user_model()


def _guard(request):
    """superusers always; with checking on, the 'Roles & Rights' right (middleware); off: auth permission"""
    u = request.user
    return u.is_superuser or R.checking(u) or u.has_perm("auth.change_group")


def matrix():
    """[(module, icon, [row])] row = {path, key, cols}: every menu item that has a right key"""
    out = []

    def walk(items, path, rows, seen):
        for label, target, _oracle in items:
            if isinstance(target, list):
                walk(target, path + [label], rows, seen)
                continue
            key = R.key_for_target(target)
            if not key or key in seen:
                continue
            seen.add(key)
            rows.append({"path": " › ".join(path), "label": label, "key": key, "cols": R.columns(key)})

    for label, icon, items in list(MENU) + list(ADMINISTRATION):
        rows = []
        walk(items, [], rows, set())
        if rows:
            out.append({"module": label, "icon": icon, "rows": rows, "id": f"m{len(out) + 1}"})
    return out


@login_required
def rights_roles(request):
    if not _guard(request):
        messages.error(request, "You have no right to change roles.")
        return redirect("dashboard")
    if request.method == "POST":
        do = request.POST.get("do")
        if do == "switch" and request.user.is_superuser:
            on = request.POST.get("on") == "Y"
            R.set_on(on)
            messages.success(request, "Rights checking is ON: users see and do only what their roles allow."
                             if on else "Rights checking is OFF: every user can open everything.")
        elif do == "new":
            name = request.POST.get("name", "").strip()[:150]
            src = request.POST.get("copy")
            if not name:
                messages.error(request, "Give the role a name.")
            elif Group.objects.filter(name__iexact=name).exists():
                messages.error(request, "A role with this name exists already.")
            else:
                with transaction.atomic():
                    g = Group.objects.create(name=name)
                    if src:
                        for r in RoleRight.objects.filter(group_id=src):
                            RoleRight.objects.create(group=g, key=r.key, can_view=r.can_view, can_add=r.can_add,
                                                     can_edit=r.can_edit, can_delete=r.can_delete)
                messages.success(request, f"Role {name} made. Tick its rights now.")
                return redirect("rights_role", pk=g.pk)
        elif do == "delete":
            g = get_object_or_404(Group, pk=request.POST.get("id"))
            n = g.user_set.count()
            g.delete()
            messages.success(request, f"Role {g.name} deleted ({n} user(s) lost it).")
        return redirect("rights_roles")
    roles = Group.objects.annotate(users=Count("user", distinct=True), items=Count("rights", distinct=True)).order_by("name")
    return render(request, "rights/roles.html", {"roles": roles, "on": R.is_on()})


@login_required
def rights_role(request, pk):
    if not _guard(request):
        messages.error(request, "You have no right to change roles.")
        return redirect("dashboard")
    g = get_object_or_404(Group, pk=pk)
    mods = matrix()
    if request.method == "POST":
        name = request.POST.get("name", "").strip()[:150]
        if name and name != g.name and not Group.objects.filter(name__iexact=name).exclude(pk=g.pk).exists():
            g.name = name
            g.save(update_fields=["name"])
        keys = {r["key"]: r["cols"] for m in mods for r in m["rows"]}
        with transaction.atomic():
            have = {r.key: r for r in RoleRight.objects.filter(group=g)}
            for key, cols in keys.items():
                flags = {a: (a in cols and request.POST.get(f"{a}|{key}") == "1") for a in R.ACTIONS}
                if any(flags[a] for a in ("add", "edit", "delete")):
                    flags["view"] = True                 # changing includes seeing
                row = have.get(key)
                if not any(flags.values()):
                    if row:
                        row.delete()
                    continue
                vals = {f"can_{a}": v for a, v in flags.items()}
                if row:
                    if any(getattr(row, k) != v for k, v in vals.items()):
                        for k, v in vals.items():
                            setattr(row, k, v)
                        row.save()
                else:
                    RoleRight.objects.create(group=g, key=key, **vals)
            members = set(map(int, request.POST.getlist("users")))
            g.user_set.set(User.objects.filter(pk__in=members))
        messages.success(request, f"Role {g.name} saved.")
        tab = request.POST.get("tab", "")
        from django.urls import reverse
        return redirect(reverse("rights_role", args=[g.pk]) + (f"#{tab}" if tab.isalnum() else ""))
    have = {r.key: r for r in RoleRight.objects.filter(group=g)}
    for m in mods:
        for r in m["rows"]:
            rr = have.get(r["key"])
            r["on"] = {a: bool(rr and getattr(rr, f"can_{a}")) for a in R.ACTIONS}
        m["count"] = sum(1 for r in m["rows"] if any(r["on"].values()))
    from hrm import empid as EID
    from hrm.models import HrmEmployee, HrmUserEmployee
    links = dict(HrmUserEmployee.objects.values_list("user_id", "emp_id"))
    emps = {e.emp_id: e for e in HrmEmployee.objects.filter(emp_id__in=set(links.values()))}
    users = [{"u": u, "emp": EID.label(emps.get(links.get(u.pk))) if links.get(u.pk) else "", "on": g.user_set.filter(pk=u.pk).exists()}
             for u in User.objects.filter(is_active=True).order_by("username")]
    return render(request, "rights/role.html", {"g": g, "mods": mods, "users": users, "actions": R.ACTIONS,
                                                "on": R.is_on()})
