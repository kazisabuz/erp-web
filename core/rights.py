"""User rights: Role (auth group) x menu item x View / Add / Edit / Delete.

Every menu item has a right KEY:
    screen:<screen key>   the entry / setup screens (sales/screens.py), all their URLs (list, new, edit, grid, delete)
    report:<report key>   a report (View only)
    page:<name>           the hand-made pages: page:pi, page:lc, page:do (+ their print / lookup URLs),
                          page:salary_process ... (View = open, Edit = run), page:users ...
A user's rights = the union of the rights of their roles. Superusers may do everything.

Checking is OFF until Administration > Users > Roles & Rights > "Rights checking: ON" (AppSetting RIGHTS_ON = Y),
so installing this changes nothing. With it on:
  - the menu shows only items the user may View;
  - RightsMiddleware refuses a page without View, a POST without Add (new) / Edit (change, run) / Delete;
  - the grid screens check each row: new rows need Add, changed rows Edit, ticked rows Delete.
URLs that belong to no menu item (dashboard, login, leave pages, lookups of no screen) are open to every user.
"""
from django.core.exceptions import PermissionDenied
from django.urls import Resolver404, resolve

ACTIONS = ("view", "add", "edit", "delete")

# hand-made pages: URL name -> right key
PAGE_FAMILY = {
    "pi_list": "pi", "pi_new": "pi", "pi_edit": "pi", "pi_revise": "pi", "pi_delete": "pi", "pi_print": "pi",
    "api_pi_info": "pi",
    "lc_list": "lc", "lc_new": "lc", "lc_edit": "lc", "lc_delete": "lc", "api_lc_buyer": "lc",
    "api_bank_branch": "lc", "api_next_sl_no": "lc",
    "do_list": "do", "do_new": "do", "do_edit": "do", "do_delete": "do", "do_print": "do", "api_do_buyer": "do",
    "api_do_pi_lines": "do", "api_next_do_number": "do", "api_do_lc": "do", "api_do_advance": "do",
    "salary_process": "salary_process", "bonus_process": "bonus_process", "shift_transfer": "shift_transfer",
    "data_download": "data_download", "employee_id_setting": "employee_id_setting",
    "users": "users", "user_new": "users", "user_edit": "users",
    "rights_roles": "rights", "rights_role": "rights",
    "login_setting": "login_setting", "login_preview": "login_setting",
}
# which columns a key offers (others are shown greyed)
PROCESS_PAGES = {"salary_process", "bonus_process", "shift_transfer", "data_download", "employee_id_setting", "rights",
                 "login_setting"}
SCREEN_URLS = {"screen_list", "screen_new", "screen_grid", "screen_edit", "screen_delete", "screen_action", "screen_fill"}


def key_for(url_name, args=(), kwargs=None):
    """right key of a URL (name without namespace), None = open to everyone"""
    kwargs = kwargs or {}
    if url_name in SCREEN_URLS:
        k = kwargs.get("key") or (args[0] if args else None)
        if not k:
            return None
        try:                     # a drill-down screen (lines of a record) has the right of its top screen
            from sales import screens as S
            s, seen = S.get(k), set()
            while s is not None and s.parent and s.key not in seen:
                seen.add(s.key)
                k = s.parent[0]
                s = S.get(k)
        except Exception:
            pass
        return f"screen:{k}"
    if url_name == "report":
        k = kwargs.get("key") or kwargs.get("name") or (args[0] if args else None)
        return f"report:{k}" if k else None
    fam = PAGE_FAMILY.get(url_name)
    return f"page:{fam}" if fam else None


def key_for_target(target):
    """right key of a menu target 'url:sales:screen_grid|hrm_dept'"""
    if not target or not target.startswith("url:"):
        return None
    name, _, arg = target[4:].partition("|")
    return key_for(name.split(":")[-1], [arg] if arg else [])


def columns(key):
    """the actions a key offers"""
    if not key:
        return ()
    if key.startswith("report:"):
        return ("view",)
    if key.startswith("page:") and key[5:] in PROCESS_PAGES:
        return ("view", "edit")
    return ACTIONS


# ------------------------------------------------------------------ settings / lookups

def is_on():
    from .models import AppSetting
    try:
        return AppSetting.objects.filter(key="RIGHTS_ON", value="Y").exists()
    except Exception:            # table not made yet (before migrate)
        return False


def set_on(on):
    from .models import AppSetting
    AppSetting.objects.update_or_create(key="RIGHTS_ON", defaults={"value": "Y" if on else "N"})


def user_rights(user):
    """{key: {actions}} of the user's roles (cached on the user object for the request)"""
    if hasattr(user, "_rights_cache"):
        return user._rights_cache
    from .models import RoleRight
    out = {}
    rows = RoleRight.objects.filter(group__user=user).values_list("key", "can_view", "can_add", "can_edit", "can_delete")
    for key, v, a, e, d in rows:
        s = out.setdefault(key, set())
        for flag, act in ((v, "view"), (a, "add"), (e, "edit"), (d, "delete")):
            if flag:
                s.add(act)
    user._rights_cache = out
    return out


def allowed(user, key, action="view"):
    """may this user do <action> on <key>? (always True while checking is off, and for superusers)"""
    if key is None or not getattr(user, "is_authenticated", False):
        return key is None
    if user.is_superuser or not checking(user):
        return True
    acts = user_rights(user).get(key, set())
    if action == "view":
        return bool(acts)       # any right on the item includes seeing it
    return action in acts


def checking(user=None):
    """does this user go by his roles? (cached on the user for the request)
    Superusers: never (all access). Staff (admin access): when the "Rights checking" switch is on.
    Every other user (an employee's own login): always - he sees only what his roles give him, and the
    pages open to everyone (My Dashboard, leave application, password)."""
    if user is not None:
        if not hasattr(user, "_rights_on"):
            if getattr(user, "is_superuser", False):
                user._rights_on = False
            elif getattr(user, "is_staff", False):
                user._rights_on = is_on()
            else:
                user._rights_on = bool(getattr(user, "is_authenticated", False))
        return user._rights_on
    return is_on()


def need(user, key, action):
    if not allowed(user, key, action):
        raise PermissionDenied(f"No {action} right for this screen.")


def perm_or_right(perm):
    """decorator for views that used permission_required: with rights checking on the middleware has
    checked the right already, with it off the old Django permission is needed"""
    from functools import wraps

    def deco(fn):
        @wraps(fn)
        def inner(request, *a, **kw):
            if not request.user.is_superuser and not checking(request.user) and not request.user.has_perm(perm):
                raise PermissionDenied
            return fn(request, *a, **kw)
        return inner
    return deco


def staff_or_right(user, perm, key, action="edit"):
    """for the HRM process pages: right when checking is on, else the old permission test"""
    if user.is_superuser:
        return True
    if checking(user):
        return allowed(user, key, action)
    return user.has_perm(perm) or user.is_staff


# ------------------------------------------------------------------ the request check

def action_for(request, url_name):
    if request.method in ("GET", "HEAD", "OPTIONS"):
        return "view"
    if url_name.endswith("_delete") or url_name == "screen_delete":
        return "delete"
    if url_name in ("screen_new",) or url_name.endswith("_new"):
        return "add"
    if url_name == "screen_grid":
        return None              # mixed: the grid view checks each row
    if url_name == "screen_edit":
        # screen_new and screen_edit share a view; a POST without pk is a new record
        return "add" if not (request.resolver_match and request.resolver_match.kwargs.get("pk")) else "edit"
    return "edit"


class RightsMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        return self.get_response(request)

    def process_view(self, request, view_func, args, kwargs):
        user = getattr(request, "user", None)
        if not user or not user.is_authenticated or user.is_superuser or not checking(user):
            return None
        try:
            match = request.resolver_match or resolve(request.path_info)
        except Resolver404:
            return None
        name = match.url_name or ""
        key = key_for(name, match.args, match.kwargs)
        if key is None:
            return None
        act = action_for(request, name)
        if act is None:            # grid POST: at least one change right; rows are checked in the view
            if not any(allowed(user, key, a) for a in ("add", "edit", "delete")):
                raise PermissionDenied
            return None
        if not allowed(user, key, act):
            raise PermissionDenied
        return None


def filter_menu(tree, user):
    """drop menu items the user may not View (and empty sub-menus)"""
    if user.is_superuser or not checking(user):
        return tree
    out = []
    for it in tree:
        if it.get("children") is not None:
            kids = filter_menu(it["children"], user)
            if kids:
                out.append({**it, "children": kids})
        elif it.get("key") is not None:
            if allowed(user, it["key"], "view"):
                out.append(it)
        elif it.get("soon"):
            if user.is_staff:                 # forms not built yet: admins only
                out.append(it)
        elif user.is_staff or _personal(it.get("url") or ""):
            out.append(it)                    # open pages: an employee gets only his own ones
    return out


# pages every user may open (his own data); other open pages are for admin (staff) users
PERSONAL_URLS = ("my_dashboard", "my_payslip", "leave_apply", "leave_my", "leave_approvals", "password_change")


def _personal(url):
    try:
        name = resolve(url.split("?")[0]).url_name or ""
    except Exception:
        return False
    return name in PERSONAL_URLS
