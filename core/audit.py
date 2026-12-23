"""Audit columns on every table of the project: CREATED_ON, CREATED_BY, IP_ADDRESS.

- add_audit_fields(__name__) at the end of each models.py adds the three fields to every model of that file
  (a model that already has a field of that name keeps its own, e.g. PI / L/C / D/O created_by = user).
  Models that are database views (lists now kept in HRM) get none.
- AuditMiddleware remembers the request; a pre_save signal fills the fields of NEW rows saved during a
  request: created_on = now, created_by = the user's Employee ID (EMP_DISPLAY_ID; else the user name),
  ip_address = the user's computer.  Rows made outside a request (Oracle import, migrations) stay empty.
- bulk_create does not send signals: call stamp(obj) on each object first.
"""
import contextvars

from django.db import models
from django.db.models.signals import pre_save
from django.utils import timezone

AUDIT = ("created_on", "created_by", "ip_address")

# models whose table is a view over the HRM lists (hrm migration 0006): no audit columns
VIEW_MODELS = {"Employee", "EmpInfo", "CompanyInfo", "Dept", "Section", "Designation"}

_request = contextvars.ContextVar("audit_request", default=None)


def _new_field(name):
    if name == "created_on":
        return models.DateTimeField(null=True, blank=True, editable=False)
    if name == "created_by":
        return models.CharField(max_length=50, null=True, blank=True, editable=False)
    return models.GenericIPAddressField(null=True, blank=True, editable=False)


def add_audit_fields(module_name):
    """add the audit fields to the concrete models defined in this models module"""
    import sys
    mod = sys.modules[module_name]
    for obj in list(vars(mod).values()):
        if not (isinstance(obj, type) and issubclass(obj, models.Model)) or obj.__module__ != module_name:
            continue
        meta = obj._meta
        if meta.abstract or meta.proxy or not meta.managed or obj.__name__ in VIEW_MODELS:
            continue
        have = {f.name for f in meta.local_fields} | {f.column for f in meta.local_fields} | \
               {f.name for f in meta.local_many_to_many}       # no get_fields(): the app registry is not ready yet
        added = []
        for name in AUDIT:
            if name not in have:
                obj.add_to_class(name, _new_field(name))
                added.append(name)
        if added:
            obj._audit_added = tuple(added)
            pre_save.connect(_fill, sender=obj, weak=False, dispatch_uid=f"audit_{meta.label}")


# ------------------------------------------------------------------ who / where

def client_ip(request):
    """X-Forwarded-For only behind your own proxy (settings.USE_X_FORWARDED_FOR = True)"""
    from django.conf import settings
    if getattr(settings, "USE_X_FORWARDED_FOR", False):
        fwd = request.META.get("HTTP_X_FORWARDED_FOR", "")
        if fwd:
            return fwd.split(",")[0].strip()
    return request.META.get("REMOTE_ADDR") or None


def user_code(user):
    """the Employee ID of the logged-in user (HRM > Setup > User - Employee, or user name = Employee ID /
    card no); the user name when the user is no employee"""
    if not getattr(user, "is_authenticated", False):
        return None
    code = None
    try:
        from django.db.models import Q

        from hrm.models import HrmEmployee, HrmUserEmployee
        link = HrmUserEmployee.objects.filter(user=user).values_list("emp_id", flat=True).first()
        qs = HrmEmployee.objects.filter(emp_id=link) if link else HrmEmployee.objects.filter(
            Q(emp_display_id__iexact=user.username) | Q(barcode_no=user.username))
        code = qs.exclude(emp_display_id=None).values_list("emp_display_id", flat=True).first()
    except Exception:            # hrm not installed / tables not made yet
        code = None
    return (code or user.username)[:50]


def _who(request):
    if not hasattr(request, "_audit_who"):
        request._audit_who = (user_code(getattr(request, "user", None)), client_ip(request))
    return request._audit_who


def stamp(obj, request=None):
    """fill the audit fields of a new object (also used before bulk_create)"""
    request = request or _request.get()
    if request is None:
        return obj
    who, ip = _who(request)
    for name in getattr(type(obj), "_audit_added", ()):
        if getattr(obj, name, None) in (None, ""):
            setattr(obj, name, timezone.now() if name == "created_on" else who if name == "created_by" else ip)
    return obj


def _fill(sender, instance, raw=False, **kw):
    if raw or not instance._state.adding:
        return
    stamp(instance)


class AuditMiddleware:
    """keeps the current request for the audit signal"""

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        token = _request.set(request)
        try:
            return self.get_response(request)
        finally:
            _request.reset(token)
