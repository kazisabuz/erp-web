from django.urls import path

from . import report_views, screen_views, do_views, lc_views, views

app_name = "sales"

urlpatterns = [
    path("pi/", views.pi_list, name="pi_list"),
    path("pi/new/", views.pi_edit, name="pi_new"),
    path("pi/<int:pk>/", views.pi_edit, name="pi_edit"),
    path("pi/<int:pk>/revise/", views.pi_revise, name="pi_revise"),
    path("pi/<int:pk>/delete/", views.pi_delete, name="pi_delete"),
    path("pi/<int:pk>/print/", views.pi_print, name="pi_print"),
    path("company-logo/", views.company_logo, name="company_logo"),
    # L/C entry (LC_ENTRY.fmb)
    path("lc/", lc_views.lc_list, name="lc_list"),
    path("lc/new/", lc_views.lc_edit, name="lc_new"),
    path("lc/<int:pk>/", lc_views.lc_edit, name="lc_edit"),
    path("lc/<int:pk>/delete/", lc_views.lc_delete, name="lc_delete"),
    path("api/lc/pi-info/", lc_views.api_pi_info, name="api_pi_info"),
    path("api/lc/buyer/", lc_views.api_lc_buyer, name="api_lc_buyer"),
    path("api/lc/bank-branch/", lc_views.api_bank_branch, name="api_bank_branch"),
    path("api/lc/next-sl-no/", lc_views.api_next_sl_no, name="api_next_sl_no"),
    # Delivery orders (CREDIT_DO_ENTRY.fmb; kind = credit)
    path("do/<str:kind>/", do_views.do_list, name="do_list"),
    path("do/<str:kind>/new/", do_views.do_edit, name="do_new"),
    path("do/<str:kind>/<int:pk>/", do_views.do_edit, name="do_edit"),
    path("do/<str:kind>/<int:pk>/delete/", do_views.do_delete, name="do_delete"),
    path("do/<str:kind>/<int:pk>/print/", do_views.do_print, name="do_print"),
    path("api/do/buyer/", do_views.api_do_buyer, name="api_do_buyer"),
    path("api/do/pi-lines/", do_views.api_do_pi_lines, name="api_do_pi_lines"),
    path("api/do/next-number/", do_views.api_next_do_number, name="api_next_do_number"),
    path("api/do/lc/", do_views.api_do_lc, name="api_do_lc"),
    # reports (sales/report_defs.json + PostgreSQL functions rpt.*)
    path("report/<slug:key>/", report_views.report_page, name="report"),
    # generic screens (sales/screen_defs.py): challan, bill, exchange, documents, audits, production planning
    path("s/<slug:key>/", screen_views.screen_list, name="screen_list"),
    path("s/<slug:key>/new/", screen_views.screen_edit, name="screen_new"),
    path("s/<slug:key>/grid/", screen_views.screen_grid, name="screen_grid"),
    path("s/<slug:key>/<int:pk>/", screen_views.screen_edit, name="screen_edit"),
    path("s/<slug:key>/<int:pk>/delete/", screen_views.screen_delete, name="screen_delete"),
    path("s/<slug:key>/<int:pk>/action/<slug:name>/", screen_views.screen_action, name="screen_action"),
    path("s/<slug:key>/fill/<str:field>/", screen_views.screen_fill, name="screen_fill"),
    path("api/do/advance/", do_views.api_do_advance, name="api_do_advance"),
    path("api/buyer/<str:buyer_code>/", views.buyer_info, name="buyer_info"),
]
