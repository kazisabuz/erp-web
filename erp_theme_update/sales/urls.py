from django.urls import path

from . import views

app_name = "sales"

urlpatterns = [
    path("pi/", views.pi_list, name="pi_list"),
    path("pi/new/", views.pi_edit, name="pi_new"),
    path("pi/<int:pk>/", views.pi_edit, name="pi_edit"),
    path("pi/<int:pk>/revise/", views.pi_revise, name="pi_revise"),
    path("pi/<int:pk>/delete/", views.pi_delete, name="pi_delete"),
    path("pi/<int:pk>/print/", views.pi_print, name="pi_print"),
    path("api/buyer/<str:buyer_code>/", views.buyer_info, name="buyer_info"),
]
