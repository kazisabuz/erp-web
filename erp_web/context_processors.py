from django.conf import settings


def app_context(request):
    """Values every template can use: titles, company name and the logged-in user's name/role."""
    user = getattr(request, "user", None)
    full_name, role = "", ""
    if user and user.is_authenticated:
        full_name = user.get_full_name() or user.username
        group = user.groups.first()
        role = group.name if group else ("Administrator" if user.is_superuser else "User")
    from core.rights import filter_menu

    from .menu import admin_menu_tree, menu_tree
    signed_in = bool(user and user.is_authenticated)
    menu = filter_menu(menu_tree(), user) if signed_in else []
    admin_menu = filter_menu(admin_menu_tree(), user) if signed_in else []
    trail = []
    if signed_in:
        trail = _mark_active(menu, request)
        if not trail:
            trail = _mark_active(admin_menu, request)
            if trail:
                trail = ["Administration"] + trail
    from core import site_settings as SS
    footer = SS.get_many(SS.APP_FIELDS)         # kept in core_app_setting (Settings > Login Page)
    return {
        "erp_trail": trail,             # "You are here": the menu path of this page (base.html)
        # only the items the user may open (Administration > Users > Roles & Rights)
        "erp_menu": menu,
        "erp_admin_menu": admin_menu,
        "application_title": footer.get("LOGIN_APP_TITLE") or settings.APPLICATION_TITLE,
        "application_short_title": settings.APPLICATION_SHORT_TITLE,
        "company_name": footer.get("LOGIN_APP_COMPANY") or settings.COMPANY_NAME,
        "user_full_name": full_name,
        "user_role": role,
    }


def _mark_active(tree, request):
    """mark ONE menu path as the page you are on: the item with the same URL, else the first item with the same
    screen / page family (a record opened from a list, the role page under Roles & Rights ...).
    Only that item is highlighted and only its parents are opened. Returns the labels of the path."""
    from core.rights import key_for
    match = getattr(request, "resolver_match", None)
    if match is None:
        try:
            from django.urls import resolve
            match = resolve(request.path_info)
        except Exception:
            match = None
    key = key_for(match.url_name or "", match.args, match.kwargs) if match else None
    path = request.path

    def find(items, test, trail):
        for it in items:
            if it.get("children") is not None:
                got = find(it["children"], test, trail + [it])
                if got:
                    return got
            elif test(it):
                return trail + [it]
        return None

    hit = find(tree, lambda it: it.get("url") == path, [])
    if hit is None and key:
        hit = find(tree, lambda it: it.get("key") == key, [])
    if not hit:
        return []
    for it in hit[:-1]:
        it["open"] = True
    hit[-1]["active"] = True
    return [it["label"] for it in hit]
