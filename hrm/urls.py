from django.urls import path

from . import dashboard, views

app_name = "hrm"
urlpatterns = [
    path("hrm/my/", dashboard.my_dashboard, name="my_dashboard"),
    path("hrm/my/payslip/", dashboard.my_payslip, name="my_payslip"),
    path("hrm/photo/<int:emp_id>/", dashboard.emp_photo, name="emp_photo"),
    path("hrm/salary-process/", views.salary_process, name="salary_process"),
    path("hrm/bonus-process/", views.bonus_process, name="bonus_process"),
    path("hrm/shift-transfer/", views.shift_transfer, name="shift_transfer"),
    path("hrm/data-download/", views.data_download, name="data_download"),
    path("hrm/leave/apply/", views.leave_apply, name="leave_apply"),
    path("hrm/leave/info/", views.leave_info, name="leave_info"),
    path("hrm/leave/my/", views.leave_my, name="leave_my"),
    path("hrm/leave/approvals/", views.leave_approvals, name="leave_approvals"),
    path("hrm/leave/<int:pk>/attachment/", views.leave_attachment, name="leave_attachment"),
    path("hrm/employee-id-setting/", views.employee_id_setting, name="employee_id_setting"),
    path("hrm/users/", views.users, name="users"),
    path("hrm/users/new/", views.user_edit, name="user_new"),
    path("hrm/users/<int:pk>/", views.user_edit, name="user_edit"),
]
