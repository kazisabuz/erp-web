from django.apps import AppConfig


class CoreConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "core"
    verbose_name = "ERP data (from Oracle SMS schema)"

    def ready(self):
        # audit columns: the middleware that remembers the request (core/audit.py). Added here too, so a
        # settings.py without the line still fills created_by / ip_address.
        from django.conf import settings
        lst = list(settings.MIDDLEWARE)
        auth = "django.contrib.auth.middleware.AuthenticationMiddleware"
        # audit (who / from where) and user rights (Administration > Users > Roles & Rights)
        for mw in ("core.rights.RightsMiddleware", "core.audit.AuditMiddleware"):
            if mw not in lst:
                lst.insert(lst.index(auth) + 1 if auth in lst else len(lst), mw)
        settings.MIDDLEWARE = lst
