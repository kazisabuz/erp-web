from django.contrib import messages
from django.contrib.auth.decorators import login_required, permission_required
from django.core.paginator import Paginator
from django.db.models import Q
from django.http import JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from core.models import DoMaster
from core.queries import do_amonut_limit

from . import do_services
from .do_forms import (CashDoDetailFormSet, DoAdjustFormSet, DoAlterFormSet, DoDeliveryFormSet, DoDetailFormSet,
                       DoMasterForm)


def _type(kind):
    """URL kind -> (DO_MASTER.TYPE, screen title). Kinds: credit, cash, export, adjust (sales.do_services.DO_KINDS)."""
    cfg = do_services.DO_KINDS.get(kind)
    if not cfg:
        from django.http import Http404
        raise Http404
    return cfg["type"], cfg["title"]


@login_required
def do_list(request, kind):
    do_type, title = _type(kind)
    q = request.GET.get("q", "").strip()
    qs = DoMaster.objects.filter(type=do_type).select_related("buyer", "created_by").order_by("-do_date", "-do_code")
    if q:
        from core.models import CompanyInfo
        companies = [c.strip() for c in CompanyInfo.objects.filter(Q(com_name__icontains=q) | Q(comp_sort__iexact=q))
                     .values_list("comp_sort", flat=True)]
        qs = qs.filter(Q(do_number__icontains=q) | Q(buyer__buyer_name__icontains=q) | Q(buyer__buyer_code=q)
                       | Q(lc_number__icontains=q) | Q(pi_no__icontains=q) | Q(details__pi_no__icontains=q)
                       | Q(details__yarn_count__count_name__icontains=q)
                       | Q(company_name__in=companies) | Q(company_name__iexact=q)).distinct()
    page = Paginator(qs, 25).get_page(request.GET.get("page"))
    return render(request, "sales/do_list.html", {"page": page, "q": q, "kind": kind, "title": title})


@login_required
def do_edit(request, kind, pk=None):
    do_type, title = _type(kind)
    cfg = do_services.DO_KINDS[kind]
    do = get_object_or_404(DoMaster.objects.select_related("buyer", "created_by"), pk=pk, type=do_type) if pk else None
    is_new = do is None
    data = request.POST if request.method == "POST" else None
    form = DoMasterForm(data, instance=do, user=request.user, kind=kind)
    details = (CashDoDetailFormSet if cfg.get("lbs") else DoDetailFormSet)(data, instance=do or DoMaster(), prefix="details")
    alters = DoAlterFormSet(data, instance=do or DoMaster(), prefix="alter")
    # cash D.O: the delivery lines are written from the D.O lines (do_entry_CASH PRE-INSERT), not typed
    deliveries = None if cfg.get("auto_delivery") else DoDeliveryFormSet(data, instance=do or DoMaster(), prefix="deliveries")
    adjusts = DoAdjustFormSet(data, instance=do or DoMaster(), prefix="adjust") if cfg.get("adjust") else None
    if data is not None:
        ok = form.is_valid() and details.is_valid() and (deliveries is None or deliveries.is_valid()) \
            and (adjusts is None or adjusts.is_valid()) and alters.is_valid()
        if ok and cfg.get("lc_limit"):
            # do_entry PRC_DO_VAL (Save): DO_AMONUT_LIMIT(LC, DO) + this D.O's delivery amount > L/C value
            #   -> 'CROSS THE LC AMOUNT'.  L/C value = SUM(PI qty x price) of the L/C's PIs.
            lc = form.cleaned_data.get("lc_number")
            fs = deliveries if deliveries is not None else details
            kg, rate = (("ch_no_of_kg", "c_rate_per_kg") if deliveries is not None else ("no_of_kg", "rate_per_kg"))
            this = sum(((f.cleaned_data.get(kg) or 0) * (f.cleaned_data.get(rate) or 0)
                        for f in fs.forms if f.cleaned_data and not f.cleaned_data.get("DELETE")), 0)
            used = do_amonut_limit(lc, do.do_number if do else "")
            limit = do_services.lc_value(lc)
            if (used or 0) + this > (limit or 0):
                form.add_error("lc_number", f"CROSS THE LC AMOUNT: L/C value {limit:,.2f}, other D.O.s {used:,.2f}, "
                                            f"this D.O {this:,.2f}.")
                ok = False
        if ok:
            do = do_services.save_do(form, details, deliveries, is_new, do_type, request.user,
                                     do_services.client_ip(request), kind=kind, adjust_fs=adjusts, alter_fs=alters)
            messages.success(request, f"D.O {do.do_number} saved.")
            return redirect("sales:do_edit", kind=kind, pk=do.pk)

    buyer = form["buyer"].value() or ""
    ctx = {"form": form, "details": details, "deliveries": deliveries, "adjusts": adjusts, "alters": alters, "do": do, "kind": kind,
           "title": title, "do_type": do_type, "cfg": cfg,
           "next_do_number": do_services.next_do_number(do_type, form["company_name"].value() or "", preview=True)
                             if is_new else "",
           "pi_options": do_services.pi_list_for_buyer(buyer),
           "lc_options": do_services.lc_list_for_buyer(buyer),
           "adv_options": do_services.advance_deliveries(buyer) if adjusts is not None else []}
    if do:
        ctx["t"] = do_services.totals(list(do.details.all()), list(do.challan_counts.all()))
        if do.lc_number and cfg.get("lc_limit"):
            ctx["lc_value"] = do_services.lc_value(do.lc_number)
            ctx["lc_used"] = do_amonut_limit(do.lc_number, "")         # delivery value of all D.O.s of the L/C
    return render(request, "sales/do_form.html", ctx)


@login_required
@permission_required("core.delete_domaster", raise_exception=True)
@require_POST
def do_delete(request, kind, pk):
    do_type, _ = _type(kind)
    do = get_object_or_404(DoMaster, pk=pk, type=do_type)
    if not do_services.can_delete(do):
        messages.error(request, "Cannot delete master record when matching detail records exist. "
                                "Remove all PI, delivery, adjustment and alternative count lines first and save.")
        return redirect("sales:do_edit", kind=kind, pk=pk)
    number = do.do_number
    do.delete()
    messages.success(request, f"D.O {number} deleted.")
    return redirect("sales:do_list", kind=kind)


@login_required
def api_do_buyer(request):
    """Buyer changed: PI list + L/C list of the buyer."""
    b = request.GET.get("buyer", "")
    return JsonResponse({"pis": do_services.pi_list_for_buyer(b), "lcs": do_services.lc_list_for_buyer(b)})


@login_required
def api_do_pi_lines(request):
    """PI picked: its count lines for the PI Details block."""
    pis = [p.strip() for p in request.GET.get("pi", "").split(",") if p.strip()]
    return JsonResponse({"lines": do_services.pi_lines(pis)})


@login_required
def api_next_do_number(request):
    """Preview of the next D.O number when the company changes on a new D.O."""
    do_type = request.GET.get("type", "Credit")
    return JsonResponse({"next": do_services.next_do_number(do_type, request.GET.get("company", ""), preview=True)})


@login_required
def api_do_lc(request):
    """Export D.O: L/C picked -> its date, buyer, PIs, value and value already on D.O.s."""
    info = do_services.lc_info(request.GET.get("lc", "").strip())
    if not info:
        return JsonResponse({"error": "L/C not found"}, status=404)
    info["lines"] = do_services.pi_lines(info["pis"])
    return JsonResponse(info)


@login_required
def api_do_advance(request):
    """Adjustment D.O: advance (export) deliveries of the buyer."""
    return JsonResponse({"rows": do_services.advance_deliveries(request.GET.get("buyer", ""))})
