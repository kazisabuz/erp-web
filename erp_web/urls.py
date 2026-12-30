from django.contrib import admin
from django.urls import include, path

from sales.views import dashboard

from .rights_views import rights_role, rights_roles
from .settings_views import LoginView, login_logo, login_preview, login_setting, site_icon
from .views import coming_soon, master_data

urlpatterns = [
    path("admin/", admin.site.urls),
    path("login/", LoginView.as_view(), name="login"),           # texts / colours / logo: Settings > Login Page
    path("login-logo/", login_logo, name="login_logo"),
    path("site-icon/", site_icon, name="site_icon"),
    path("favicon.ico", site_icon),
    path("settings/login/", login_setting, name="login_setting"),
    path("settings/login/preview/", login_preview, name="login_preview"),
    # login/, logout/, password_change/ ... (login page: templates/registration/login.html)
    path("", include("django.contrib.auth.urls")),
    path("", dashboard, name="dashboard"),
    path("soon/", coming_soon, name="coming_soon"),
    path("master/", master_data, name="master_data"),
    path("rights/", rights_roles, name="rights_roles"),          # Administration > Users > Roles & Rights
    path("rights/<int:pk>/", rights_role, name="rights_role"),
    path("", include("sales.urls")),
]

from django.apps import apps as _apps  # noqa: E402

if _apps.is_installed("hrm"):            # HRM process pages (salary process, bonus, shift transfer, data download)
    urlpatterns.append(path("", include("hrm.urls")))
