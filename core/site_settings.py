"""Site settings kept in the database (core_app_setting), with defaults here.
The login page takes every text, both colours and its logo from them:
Administration > Settings > Login Page (erp_web/settings_views.py)."""
import datetime as dt

LOGIN_FIELDS = [
    # (key, label, default, kind)
    ("LOGIN_WELCOME", "Welcome title (right side)", "Welcome to MCTM ERP", "text"),
    ("LOGIN_COMPANY", "Company line", "Mosharaf Composite Textile Mills Ltd.", "text"),
    ("LOGIN_TAGLINE", "Small line under it", "COMMERCIAL · FACTORY · PROCUREMENT · HRM", "text"),
    ("LOGIN_HEADING", "Form heading", "Sign in", "text"),
    ("LOGIN_HINT", "Text under the heading", "Use your Employee ID and password", "text"),
    ("LOGIN_USER_LABEL", "User box label", "User ID", "text"),
    ("LOGIN_USER_PLACEHOLDER", "User box example", "e.g. MCTL-0012", "text"),
    ("LOGIN_PASS_LABEL", "Password box label", "Password", "text"),
    ("LOGIN_BUTTON", "Button text", "Login", "text"),
    ("LOGIN_FORGOT", "Help text beside the button", "Forgot password? Ask IT.", "text"),
    ("LOGIN_ERROR", "Wrong login message", "Wrong User ID or password. Please try again.", "text"),
    ("LOGIN_FOOTER", "Footer ({year} = this year)", "© {year} Mosharaf Composite Textile Mills Ltd.", "text"),
    ("LOGIN_TAB_TITLE", "Browser tab title", "Sign in | MCTM ERP", "text"),
    ("LOGIN_BG", "Main colour (right side, button)", "#0E4C5A", "color"),
    ("LOGIN_ACCENT", "Accent colour (bar, small line, rings)", "#D4A23A", "color"),
    ("LOGIN_LOGO_WIDTH", "Logo width (px)", "160", "number"),
    # the software developer's card (bottom right); an empty name hides the card
    ("LOGIN_DEV_NAME", "Developed by (empty = no card)", "Kahs Technology", "text"),
    ("LOGIN_DEV_MOBILE", "Developer mobile", "01531954615", "text"),
    ("LOGIN_DEV_EMAIL", "Developer email", "info@kahstechnology.com", "text"),
    ("LOGIN_DEV_WEB", "Developer website", "", "text"),
    # the line at the bottom of every page: "<company> © <year> · <application>"
    ("LOGIN_APP_COMPANY", "Page footer: company name", "Kahs Technology", "text"),
    ("LOGIN_APP_TITLE", "Page footer: application name", "Kahs ERP", "text"),
]
APP_FIELDS = [f for f in LOGIN_FIELDS if f[0] in ("LOGIN_APP_COMPANY", "LOGIN_APP_TITLE")]
LOGIN_LOGO = "LOGIN_LOGO"          # core_app_image key


def get_many(fields):
    """{key: value} with the defaults for keys not saved"""
    from .models import AppSetting
    vals = {k: d for k, _, d, _ in fields}
    try:
        saved = dict(AppSetting.objects.filter(key__in=list(vals)).values_list("key", "value"))
        vals.update(saved)
        missing = [k for k in vals if k not in saved]
        if missing:            # keep every setting in core_app_setting (the defaults written the first time)
            AppSetting.objects.bulk_create([AppSetting(key=k, value=str(vals[k])[:200]) for k in missing],
                                           ignore_conflicts=True)
    except Exception:          # before migrate
        pass
    return vals


def login_settings():
    v = get_many(LOGIN_FIELDS)
    v["LOGIN_FOOTER"] = v["LOGIN_FOOTER"].replace("{year}", str(dt.date.today().year))
    return {k.lower()[6:]: val for k, val in v.items()}     # LOGIN_WELCOME -> welcome


def save(key, value):
    from .models import AppSetting
    AppSetting.objects.update_or_create(key=key, defaults={"value": (value or "")[:200]})


def image(key):
    from .models import AppImage
    try:
        return AppImage.objects.filter(key=key).first()
    except Exception:
        return None
