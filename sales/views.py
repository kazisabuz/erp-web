from django.contrib import messages
from django.contrib.auth.decorators import login_required

from core.rights import perm_or_right
from django.core.paginator import Paginator
from django.db.models import Q
from django.http import JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from django.forms import inlineformset_factory

from core.models import Buyer, PiDetail, PiMaster, YarnCount

from . import services
from .forms import BasePiDetailFormSet, PiDetailForm, PiDetailFormSet, PiMasterForm


@login_required
def pi_list(request):
    """Replaces Enter-Query / Execute-Query and the SEARCH.PI_SR block."""
    q = request.GET.get("q", "").strip()
    qs = PiMaster.objects.select_related("buyer", "created_by").order_by("-pi_date", "-id")
    if q:
        from core.models import CompanyInfo
        companies = CompanyInfo.objects.filter(Q(com_name__icontains=q) | Q(comp_sort__iexact=q)).values_list("comp_sort", flat=True)
        qs = qs.filter(Q(pi_number__icontains=q) | Q(buyer__buyer_name__icontains=q) | Q(buyer__buyer_code=q)
                       | Q(bank__bank_name__icontains=q) | Q(nego_bank__bank_name__icontains=q)
                       | Q(company_name__in=[c.strip() for c in companies]) | Q(company_name__iexact=q)
                       | Q(details__yarn_count__count_name__icontains=q)).distinct()
    page = Paginator(qs, 25).get_page(request.GET.get("page"))
    return render(request, "sales/pi_list.html", {"page": page, "q": q})


@login_required
def pi_edit(request, pk=None):
    pi = get_object_or_404(PiMaster.objects.select_related("created_by"), pk=pk) if pk else None
    is_new = pi is None
    if request.method == "POST":
        form = PiMasterForm(request.POST, instance=pi, user=request.user)
        formset = PiDetailFormSet(request.POST, instance=pi or PiMaster())
        if form.is_valid() and formset.is_valid():
            try:
                pi = services.save_pi(form, formset, is_new, request.user)
            except ValueError as e:
                messages.error(request, str(e))
            else:
                messages.success(request, f"PI {pi.pi_number} saved.")
                return redirect("sales:pi_edit", pk=pi.pk)
    elif is_new and request.GET.get("copy"):
        # 'Save as PI' (PI_ENTRY_SAVE): new PI pre-filled from another PI's master values and lines
        src = get_object_or_404(PiMaster, pk=request.GET["copy"])
        master, lines = services.copy_initial(src)
        form = PiMasterForm(initial=master, user=request.user)
        FS = inlineformset_factory(PiMaster, PiDetail, form=PiDetailForm, formset=BasePiDetailFormSet,
                                   extra=max(0, len(lines) - 1), can_delete=True, min_num=1, validate_min=True)
        formset = FS(instance=PiMaster(), initial=lines)
        messages.info(request, f"Copied from PI {src.pi_number}. Check the values and save to create the new PI.")
    else:
        form = PiMasterForm(instance=pi, user=request.user)
        formset = PiDetailFormSet(instance=pi or PiMaster())
    lc_numbers = services.lc_numbers_for_pi(pi.pi_number) if pi else []
    count_info = dict(YarnCount.objects.values_list("count_code", "count_details"))   # Description column
    # ?layout=classic shows the earlier Oracle-style layout (same fields, same saving)
    tpl = "sales/pi_form_classic.html" if request.GET.get("layout") == "classic" else "sales/pi_form.html"
    return render(request, tpl, {"form": form, "formset": formset, "pi": pi,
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
@perm_or_right("core.delete_pimaster")          # role right Delete when rights checking is on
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
    """Port of report PI_m1.rep (P_1 = PI number). Browser Print -> PDF.
    ?type=sight forces the At Sight wording (PI_m_at_sight), ?type=deferred the 150/180-days wording;
    without it the wording follows the PI's AT_SIGHT value, like the report."""
    from . import printing
    pi = get_object_or_404(PiMaster.objects.select_related("buyer"), pk=pk)
    lines = list(pi.details.select_related("yarn_count").order_by("unit_price", "id"))   # ORDER BY UNIT_PRICE
    for d in lines:
        d.amount = (d.no_of_kg or 0) * (d.unit_price or 0)
        d.bags = (d.no_of_kg or 0) / 50                                                   # CF_BAG
        d.hs = (d.hs_code or "").strip() or (d.yarn_count.hs_code.strip() if d.yarn_count else "")
    total_qty = sum((d.no_of_kg or 0) for d in lines)
    total_amount = sum((d.amount for d in lines), 0)
    currencies = sorted({(d.curren or "").strip() for d in lines if d.curren})
    currency = currencies[0] if len(currencies) == 1 else "/".join(currencies) or "USD"   # CF_CURR
    t = request.GET.get("type")
    sight = printing.is_sight(pi.at_sight) if t not in ("sight", "deferred") else t == "sight"
    adv_bank, adv_swift = printing.bank_text(pi.bank_id, with_branch=True)
    nego_bank, nego_swift = printing.bank_text(pi.nego_bank_id, with_branch=False)
    mc = (pi.mc_stat or "").strip()
    ctx = {
        "pi": pi, "lines": lines, "total_qty": total_qty, "total_amount": total_amount, "currency": currency,
        "amount_words": f"{printing.number_in_words(total_amount)} Only",
        "company": printing.company_for(pi), "has_logo": printing.logo_bytes()[0] is not None,
        "buyer_address": printing.buyer_address(pi.buyer),
        "sight": sight, "at_sight_text": "At" if sight else printing.at_sight_text(pi.at_sight),
        "currency_text": printing.currency_text(pi.payment_type),
        "adv_bank": adv_bank, "adv_swift": adv_swift, "nego_bank": nego_bank, "nego_swift": nego_swift,
        "validity_days": mc, "validity_words": printing.number_in_words(int(mc)) if mc.isdigit() else "",
        "other_conditions": printing.other_conditions(),
        "interest": printing.interest_clause(pi.over_due),
        "cash_clause": printing.cash_clause(pi.company_name),
        "txt": printing.fixed_text(),
        "delivery_text": printing.delivery_text(pi.delivery_period),
    }
    return render(request, "sales/pi_print.html", ctx)


@login_required
def company_logo(request):
    """Serves COMP_LOGO.CM_PIC (LONG RAW) for the print header."""
    from django.http import Http404, HttpResponse
    from . import printing
    data, mime = printing.logo_bytes()
    if not data:
        raise Http404
    return HttpResponse(data, content_type=mime)


@login_required
def buyer_info(request, buyer_code):
    """AJAX: replaces POST-CHANGE(BUYER_CODE) + KEY-NEXT-ITEM(BYER_NAME)."""
    b = get_object_or_404(Buyer, buyer_code=buyer_code)
    return JsonResponse({"remark": b.buyer_remark, "nego_bank": b.default_nego_bank_id})


@login_required
def dashboard(request):
    from django.db.models import Count
    # an employee (user linked to an HRM employee, not staff) lands on his own dashboard (HRM > My Dashboard)
    if not request.user.is_staff and not request.user.is_superuser and not request.GET.get("main"):
        from django.apps import apps as _apps
        if _apps.is_installed("hrm"):
            from hrm.leave import employee_of
            if employee_of(request.user) is not None:
                return redirect("hrm:my_dashboard")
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
