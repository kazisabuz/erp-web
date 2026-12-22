from django.urls import path

from . import views

app_name = "hrm"
urlpatterns = [
    path("hrm/salary-process/", views.salary_process, name="salary_process"),
    path("hrm/bonus-process/", views.bonus_process, name="bonus_process"),
    path("hrm/shift-transfer/", views.shift_transfer, name="shift_transfer"),
    path("hrm/data-download/", views.data_download, name="data_download"),
]
