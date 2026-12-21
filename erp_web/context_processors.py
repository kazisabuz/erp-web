from django.conf import settings


def app_context(request):
    """Values every template can use: titles, company name and the logged-in user's name/role."""
    user = getattr(request, "user", None)
    full_name, role = "", ""
    if user and user.is_authenticated:
        full_name = user.get_full_name() or user.username
        group = user.groups.first()
        role = group.name if group else ("Administrator" if user.is_superuser else "User")
    from .menu import admin_menu_tree, menu_tree
    signed_in = bool(user and user.is_authenticated)
    return {
        "erp_menu": menu_tree() if signed_in else [],
        "erp_admin_menu": admin_menu_tree() if signed_in else [],
        "application_title": settings.APPLICATION_TITLE,
        "application_short_title": settings.APPLICATION_SHORT_TITLE,
        "company_name": settings.COMPANY_NAME,
        "user_full_name": full_name,
        "user_role": role,
    }
