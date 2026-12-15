from django.contrib import messages
from django.contrib.auth.decorators import login_required, permission_required
from django.core.paginator import Paginator
from django.db.models import Q
from django.http import JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from core.models import Buyer, PiMaster, YarnCount

from . import services
from .forms import PiDetailFormSet, PiMasterForm


@login_required
def pi_list(request):
    """Replaces Enter-Query / Execute-Query and the SEARCH.PI_SR block."""
    q = request.GET.get("q", "").strip()
    qs = PiMaster.objects.select_related("buyer").order_by("-pi_date", "-id")
    if q:
        qs = qs.filter(Q(pi_number__icontains=q) | Q(buyer__buyer_name__icontains=q) | Q(buyer__buyer_code=q))
    page = Paginator(qs, 25).get_page(request.GET.get("page"))
    return render(request, "sales/pi_list.html", {"page": page, "q": q})


@login_required
def pi_edit(request, pk=None):
    pi = get_object_or_404(PiMaster, pk=pk) if pk else None
    is_new = pi is None
    if request.method == "POST":
        form = PiMasterForm(request.POST, instance=pi)
        formset = PiDetailFormSet(request.POST, instance=pi or PiMaster())
        if form.is_valid() and formset.is_valid():
            try:
                pi = services.save_pi(form, formset, is_new)
            except ValueError as e:
                messages.error(request, str(e))
            else:
                messages.success(request, f"PI {pi.pi_number} saved.")
                return redirect("sales:pi_edit", pk=pi.pk)
    else:
        form = PiMasterForm(instance=pi)
        formset = PiDetailFormSet(instance=pi or PiMaster())
    lc_numbers = services.lc_numbers_for_pi(pi.pi_number) if pi else []
    count_info = dict(YarnCount.objects.values_list("count_code", "count_details"))   # Description column
    return render(request, "sales/pi_form.html", {"form": form, "formset": formset, "pi": pi,
                                                  "lc_numbers": lc_numbers, "count_info": count_info})


@login_required
@require_POST
def pi_revise(request, pk):
    pi = get_object_or_404(PiMaster, pk=pk)
    try:
        new = services.revise_pi(pi)
    except ValueError as e:
        messages.error(request, str(e))
        return redirect("sales:pi_edit", pk=pk)
    messages.info(request, f"PI revised as {new.pi_number}.")
    return redirect("sales:pi_edit", pk=new.pk)


@login_required
@permission_required("core.delete_pimaster", raise_exception=True)
@require_POST
def pi_delete(request, pk):
    pi = get_object_or_404(PiMaster, pk=pk)
    if not services.can_delete(pi):
        messages.error(request, "Cannot delete master record when matching detail records exist.")
        return redirect("sales:pi_edit", pk=pk)
    number = pi.pi_number
    pi.delete()
    messages.success(request, f"PI {number} deleted.")
    return redirect("sales:pi_list")


@login_required
def pi_print(request, pk):
    """Replaces Run_product(REPORTS,'PI_m.rep', P_1 => PI_NUMBER). Browser Print -> PDF."""
    pi = get_object_or_404(PiMaster.objects.select_related("buyer", "bank", "nego_bank"), pk=pk)
    qty, amount = services.totals(pi)
    variant = "sight" if request.GET.get("type") == "sight" else "deferred"   # At Sight / 150-180 days
    return render(request, "sales/pi_print.html", {
        "pi": pi, "details": pi.details.select_related("yarn_count"), "total_qty": qty, "total_amount": amount,
        "variant": variant})


@login_required
def buyer_info(request, buyer_code):
    """AJAX: replaces POST-CHANGE(BUYER_CODE) + KEY-NEXT-ITEM(BYER_NAME)."""
    b = get_object_or_404(Buyer, buyer_code=buyer_code)
    return JsonResponse({"remark": b.buyer_remark, "nego_bank": b.default_nego_bank_id})


@login_required
def dashboard(request):
    from django.db.models import Count
    from core.models import Buyer, DoMaster, LcMaster, PiDetail
    today = __import__("django.utils.timezone", fromlist=["localdate"]).localdate()
    stats = {
        "pis": PiMaster.objects.count(),
        "pis_year": PiMaster.objects.filter(pi_date__year=today.year).count(),
        "lcs": LcMaster.objects.count(),
        "dos": DoMaster.objects.count(),
        "buyers": Buyer.objects.exclude(buyer_name__startswith="UNKNOWN").count(),
        "pi_lines": PiDetail.objects.count(),
    }
    recent = PiMaster.objects.select_related("buyer").order_by("-pi_date", "-id")[:10]
    top_buyers = (PiMaster.objects.values("buyer__buyer_name").annotate(n=Count("id"))
                  .order_by("-n")[:5])
    return render(request, "sales/dashboard.html", {"stats": stats, "recent": recent, "top_buyers": top_buyers})
