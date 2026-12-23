from django.contrib import messages
from django.contrib.auth.decorators import login_required

from core.rights import perm_or_right
from django.core.paginator import Paginator
from django.db.models import Q
from django.http import Http404, JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from core.models import LcMaster

from . import lc_services
from .lc_forms import LcDetailFormSet, LcMasterForm


@login_required
def lc_list(request):
    """L/C L I S T + 'Search LC' / 'Search SRL No.'"""
    q = request.GET.get("q", "").strip()
    qs = LcMaster.objects.select_related("buyer").order_by("-lc_date", "-id")
    if q:
        from core.models import Bank, CompanyInfo
        banks = list(Bank.objects.filter(bank_name__icontains=q).values_list("bank_code", flat=True))
        companies = [c.strip() for c in CompanyInfo.objects.filter(Q(com_name__icontains=q) | Q(comp_sort__iexact=q))
                     .values_list("comp_sort", flat=True)]
        f = (Q(lc_number__icontains=q) | Q(buyer__buyer_name__icontains=q) | Q(buyer__buyer_code=q)
             | Q(pis__pi_number__icontains=q) | Q(lc_op_bank_cd__in=banks) | Q(adv_bank_cd__in=banks)
             | Q(company_name__in=companies) | Q(company_name__iexact=q) | Q(mast_lcn_no__icontains=q))
        if q.isdigit():
            f |= Q(sl_no=int(q))
        qs = qs.filter(f).distinct()
    page = Paginator(qs, 25).get_page(request.GET.get("page"))
    return render(request, "sales/lc_list.html", {"page": page, "q": q})


@login_required
def lc_edit(request, pk=None):
    lc = get_object_or_404(LcMaster.objects.select_related("created_by", "buyer"), pk=pk) if pk else None
    is_new = lc is None
    if request.method == "POST":
        form = LcMasterForm(request.POST, instance=lc, user=request.user)
        formset = LcDetailFormSet(request.POST, instance=lc or LcMaster())
        if form.is_valid() and formset.is_valid():
            lc = lc_services.save_lc(form, formset, is_new, request.user)
            for w in getattr(form, "warnings", []):
                messages.warning(request, w)
            messages.success(request, f"L/C {lc.lc_number} saved.")
            return redirect("sales:lc_edit", pk=lc.pk)
    else:
        initial = {}
        if is_new and request.GET.get("pi"):                 # "L C Form" button on the PI screen
            from core.models import PiMaster
            pi = PiMaster.objects.filter(pi_number=request.GET["pi"]).first()
            if pi:
                initial = {"buyer": pi.buyer_id, "adv_bank_cd": pi.bank_id or ""}
                if pi.company_name:
                    initial["company_name"] = pi.company_name
        form = LcMasterForm(instance=lc, initial=initial, user=request.user)
        formset = LcDetailFormSet(instance=lc or LcMaster(),
                                  initial=[{"pi_number": request.GET["pi"]}] if is_new and request.GET.get("pi") else None)

    current = [(f["pi_number"].value() or "").strip() for f in formset.forms]
    buyer_code = (form["buyer"].value() or "") if form else ""
    ctx = {
        "form": form, "formset": formset, "lc": lc,
        "pi_options": lc_services.open_pis_for_buyer(buyer_code, include=[c for c in current if c]),
        "summary": lc_services.count_summary([c for c in current if c]) if lc else [],
        "documents": lc_services.documents(lc.lc_number) if lc else [],
        "amendments": lc.amendments.order_by("amnt_date") if lc else [],
        "lc_bank_branch": lc_services.bank_branch(lc.lc_op_bank_cd) if lc and lc.lc_op_bank_cd else "",
        "next_sl_no": lc_services.next_sl_no("", None) if is_new else None,
    }
    if lc:
        ctx["pi_total"] = sum((p.pi_value or 0) for p in lc.pis.all())
        ctx["summary_kg"] = sum((r["kg"] for r in ctx["summary"]), 0)
        ctx["summary_total"] = sum((r["total"] for r in ctx["summary"]), 0)
    return render(request, "sales/lc_form.html", ctx)


@login_required
@perm_or_right("core.delete_lcmaster")          # role right Delete when rights checking is on
@require_POST
def lc_delete(request, pk):
    lc = get_object_or_404(LcMaster, pk=pk)
    if not lc_services.can_delete(lc):
        messages.error(request, "Cannot delete master record when matching detail records exist. "
                                "Remove all PI lines first and save.")
        return redirect("sales:lc_edit", pk=pk)
    number = lc.lc_number
    lc.delete()
    messages.success(request, f"L/C {number} deleted.")
    return redirect("sales:lc_list")


# ------------------------------------------------------------------ AJAX helpers
@login_required
def api_pi_info(request):
    info = lc_services.pi_info(request.GET.get("pi", "").strip())
    if not info:
        raise Http404("PI not found")
    return JsonResponse(info)


@login_required
def api_lc_buyer(request):
    """Buyer changed: open PIs of the buyer + 'The Buyer has Advanced' check."""
    code = request.GET.get("buyer", "").strip()
    return JsonResponse({"pis": lc_services.open_pis_for_buyer(code),
                         "advance_dos": lc_services.buyer_has_advance(code)})


@login_required
def api_bank_branch(request):
    return JsonResponse({"branch": lc_services.bank_branch(request.GET.get("bank", ""))})


@login_required
def api_next_sl_no(request):
    from django.utils.dateparse import parse_date
    return JsonResponse({"sl_no": lc_services.next_sl_no(request.GET.get("company", ""),
                                                         parse_date(request.GET.get("rec_date", "") or ""))})
