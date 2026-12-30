"""Administration > Settings > Login Page: every text, the colours and the logo of the login page
(core/site_settings.py), and the login page itself (Option 1 design)."""
import re

from django.contrib import messages
from django.contrib.auth import views as auth_views
from django.contrib.auth.decorators import login_required
from django.http import Http404, HttpResponse
from django.shortcuts import redirect, render
from django.views.decorators.cache import cache_control

from core import rights as R
from core import site_settings as SS
from core.models import AppImage

IMAGE_TYPES = {"image/png": "png", "image/jpeg": "jpg", "image/gif": "gif", "image/webp": "webp"}
MAX_LOGO = 2 * 1024 * 1024
COLOR = re.compile(r"^#[0-9a-fA-F]{6}$")


class LoginView(auth_views.LoginView):
    """the sign-in page with its texts, colours and logo from the settings"""
    template_name = "registration/login.html"

    def get_context_data(self, **kw):
        ctx = super().get_context_data(**kw)
        ctx["lp"] = SS.login_settings()
        return ctx


@cache_control(max_age=300)
def login_logo(request):
    """the login page logo (no sign-in needed): the uploaded one, else the company logo"""
    img = SS.image(SS.LOGIN_LOGO)
    if img and img.data:
        return HttpResponse(bytes(img.data), content_type=img.content_type or "image/png")
    from sales import printing
    data, mime = printing.logo_bytes()
    if not data:
        raise Http404
    return HttpResponse(data, content_type=mime)


def site_icon(request):
    """/favicon.ico: the KAHS software icon (the company logo is for the login page and the reports)"""
    from django.templatetags.static import static
    return redirect(static("assets/favicon.ico"))


def _can(user):
    return user.is_superuser or (R.checking(user) and R.allowed(user, "page:login_setting", "edit")) \
        or (not R.checking(user) and user.is_staff)


@login_required
def login_setting(request):
    if not _can(request.user):
        messages.error(request, "You have no right to change the login page.")
        return redirect("dashboard")
    vals = SS.get_many(SS.LOGIN_FIELDS)
    if request.method == "POST":
        errs = []
        for key, label, default, kind in SS.LOGIN_FIELDS:
            v = request.POST.get(key, "").strip()
            if kind == "color" and not COLOR.match(v):
                errs.append(f"{label}: give a colour like #0E4C5A.")
                continue
            if kind == "number" and not (v.isdigit() and 40 <= int(v) <= 400):
                errs.append(f"{label}: a number from 40 to 400.")
                continue
            vals[key] = v if v or kind == "text" else default
        f = request.FILES.get("logo")
        if f:
            ctype = (getattr(f, "content_type", "") or "").lower()
            if ctype not in IMAGE_TYPES:
                errs.append("Logo: use a PNG, JPG, GIF or WEBP picture.")
            elif f.size > MAX_LOGO:
                errs.append("Logo: the picture is larger than 2 MB.")
        if errs:
            for e in errs:
                messages.error(request, e)
        else:
            for key, *_ in SS.LOGIN_FIELDS:
                SS.save(key, vals[key])
            if f:
                AppImage.objects.update_or_create(key=SS.LOGIN_LOGO, defaults={
                    "data": f.read(), "content_type": f.content_type, "name": f.name[:150]})
            elif request.POST.get("remove_logo"):
                AppImage.objects.filter(key=SS.LOGIN_LOGO).delete()
            messages.success(request, "Login page saved. Open the preview to see it.")
            return redirect("login_setting")
    img = SS.image(SS.LOGIN_LOGO)
    fields = [{"key": k, "label": lbl, "value": vals[k], "default": d, "kind": kind} for k, lbl, d, kind in SS.LOGIN_FIELDS]
    return render(request, "settings/login_setting.html", {"fields": fields, "has_logo": bool(img),
                                                           "logo_name": img.name if img else ""})


@login_required
def login_preview(request):
    """the login page as users see it, without signing out (the form does nothing here)"""
    from django.contrib.auth.forms import AuthenticationForm
    return render(request, "registration/login.html", {"form": AuthenticationForm(), "lp": SS.login_settings(),
                                                       "preview": True})
