from django.contrib.auth.decorators import login_required
from django.shortcuts import render


@login_required
def coming_soon(request):
    """Menu items whose Oracle form/report is not migrated yet."""
    return render(request, "coming_soon.html", {"title": request.GET.get("t", "Coming soon"),
                                                "oracle": request.GET.get("f", "")})


@login_required
def master_data(request):
    """Every master table of every module on one page, numbered: group first, then its items."""
    from sales import screens as S

    from .menu import MASTER_DATA_SECTIONS, _resolve

    q = (request.GET.get("q") or "").strip().lower()
    sections = []
    for title, icon, items in MASTER_DATA_SECTIONS:
        rows = []
        for label, target, oracle in items:
            if q and q not in label.lower() and q not in title.lower():
                continue
            from core.rights import allowed, key_for_target
            if not allowed(request.user, key_for_target(target), "view"):     # Roles & Rights
                continue
            url, soon = _resolve(target, label, oracle)
            count = None
            key = target.partition("|")[2] if target and target.startswith("url:sales:") else ""
            screen = S.REGISTRY.get(key) if key else None
            if screen is not None:
                try:
                    count = screen.model.objects.filter(**(screen.base_filter or {})).count()
                except Exception:           # table not migrated yet: show the link without a count
                    count = None
            rows.append({"label": label, "url": url, "soon": soon, "oracle": oracle, "count": count,
                         "grid": bool(screen and screen.mode == "grid")})
        if rows:
            sections.append({"title": title, "icon": icon, "rows": rows})
    return render(request, "master_data.html", {"sections": sections, "q": request.GET.get("q", "")})
