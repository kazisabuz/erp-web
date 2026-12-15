from django.contrib import admin
from django.urls import include, path

from sales.views import dashboard

urlpatterns = [
    path("admin/", admin.site.urls),
    # login/, logout/, password_change/ ... (login page: templates/registration/login.html)
    path("", include("django.contrib.auth.urls")),
    path("", dashboard, name="dashboard"),
    path("", include("sales.urls")),
]
