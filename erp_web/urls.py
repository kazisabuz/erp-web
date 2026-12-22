from django.contrib import admin
from django.urls import include, path

from sales.views import dashboard

from .views import coming_soon, master_data

urlpatterns = [
    path("admin/", admin.site.urls),
    # login/, logout/, password_change/ ... (login page: templates/registration/login.html)
    path("", include("django.contrib.auth.urls")),
    path("", dashboard, name="dashboard"),
    path("soon/", coming_soon, name="coming_soon"),
    path("master/", master_data, name="master_data"),
    path("", include("sales.urls")),
]

from django.apps import apps as _apps  # noqa: E402

if _apps.is_installed("hrm"):            # HRM process pages (salary process, bonus, shift transfer, data download)
    urlpatterns.append(path("", include("hrm.urls")))
