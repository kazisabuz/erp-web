"""
Django settings for the Marketing ERP web app.
Secrets and DB details come from environment variables / a .env file - never hard-code them.
"""
import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent


def env(name, default=None):
    return os.environ.get(name, default)


# Load a local .env file if python-dotenv is installed (optional)
# Load D:\erp\.env (no extra package needed). Values in .env win over empty Windows variables.
_env_file = BASE_DIR / ".env"
if _env_file.exists():
    for _line in _env_file.read_text(encoding="utf-8-sig").splitlines():
        _line = _line.strip()
        if not _line or _line.startswith("#") or "=" not in _line:
            continue
        _k, _v = _line.split("=", 1)
        _k, _v = _k.strip(), _v.strip()
        if len(_v) >= 2 and _v[0] == _v[-1] and _v[0] in "'\"":
            _v = _v[1:-1]                      # quoted value: keep # and spaces inside
        if not os.environ.get(_k):
            os.environ[_k] = _v
SECRET_KEY = env("DJANGO_SECRET_KEY", "change-me-in-.env")
DEBUG = env("DJANGO_DEBUG", "1") == "1"
ALLOWED_HOSTS = env("DJANGO_ALLOWED_HOSTS", "localhost,127.0.0.1").split(",")

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "django.contrib.humanize",
    "core",
    "sales",
    "factory",
    "procurement",
    "masterdata",
    "hrm",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "erp_web.urls"
TEMPLATES = [{
    "BACKEND": "django.template.backends.django.DjangoTemplates",
    "DIRS": [BASE_DIR / "templates"],
    "APP_DIRS": True,
    "OPTIONS": {"context_processors": [
        "django.template.context_processors.request",
        "django.contrib.auth.context_processors.auth",
        "django.contrib.messages.context_processors.messages",
        "erp_web.context_processors.app_context",
    ]},
}]
WSGI_APPLICATION = "erp_web.wsgi.application"

# --- PostgreSQL (main database) ----------------------------------------------
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.postgresql",
        "NAME": env("PG_DB", "sms"),
        "USER": env("PG_USER", "sms"),
        "PASSWORD": env("PG_PASSWORD", ""),
        "HOST": env("PG_HOST", "localhost"),
        "PORT": env("PG_PORT", "5432"),
        "CONN_MAX_AGE": 60,
    }
}

# --- Old Oracle database: used ONLY by `python manage.py import_oracle` ------
# Nothing else reads from it. Remove these lines once the migration is finished.
ORACLE_SOURCE = {
    "dsn": env("ORACLE_DSN", ""),            # e.g. 192.168.1.10:1521/ORCL
    "user": env("ORACLE_USER", ""),
    "password": env("ORACLE_PASSWORD", ""),
    # Oracle 11g or older needs "thick" mode + Oracle Instant Client folder:
    "client_lib_dir": env("ORACLE_CLIENT_LIB", ""),  # e.g. C:\oracle\instantclient_19_25
}

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
]

LANGUAGE_CODE = "en-us"
TIME_ZONE = "Asia/Dhaka"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
STATICFILES_DIRS = [BASE_DIR / "static"]          # Looper theme (from simplesales) lives in static/assets
STATIC_ROOT = BASE_DIR / "staticfiles"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

LOGIN_URL = "login"
LOGIN_REDIRECT_URL = "dashboard"
LOGOUT_REDIRECT_URL = "login"

# --- Branding (shown in header, login page and footer) ---------------------------
APPLICATION_TITLE = env("APPLICATION_TITLE", "Marketing ERP")
APPLICATION_SHORT_TITLE = env("APPLICATION_SHORT_TITLE", "S-ERP")
COMPANY_NAME = env("COMPANY_NAME", "Your Company Ltd.")
