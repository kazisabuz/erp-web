from django.contrib.auth.decorators import login_required
from django.shortcuts import render


@login_required
def coming_soon(request):
    """Menu items whose Oracle form/report is not migrated yet."""
    return render(request, "coming_soon.html", {"title": request.GET.get("t", "Coming soon"),
                                                "oracle": request.GET.get("f", "")})
