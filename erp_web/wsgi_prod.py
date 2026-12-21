"""WSGI entry for the deployed server (waitress): the Django app plus WhiteNoise, which serves the collected
static files (theme, CSS, JS) from STATIC_ROOT when DEBUG is off - no IIS / nginx needed."""
import os

from django.conf import settings
from django.core.wsgi import get_wsgi_application

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "erp_web.settings")
application = get_wsgi_application()

# with DEBUG off Django prints no errors; send server errors (tracebacks) to server.log
import logging  # noqa: E402
_h = logging.StreamHandler()
_h.setLevel(logging.ERROR)
_h.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(name)s: %(message)s"))
logging.getLogger("django.request").addHandler(_h)

try:
    from whitenoise import WhiteNoise
    application = WhiteNoise(application, root=str(settings.STATIC_ROOT), prefix=settings.STATIC_URL,
                             max_age=7 * 24 * 3600)
except ImportError:            # pip install whitenoise
    pass
