from decimal import Decimal

from django.contrib import messages
from django.contrib.auth.decorators import login_required

from core.rights import perm_or_right
from django.core.paginator import Paginator
from django.db.models import Q
from django.http import JsonResponse
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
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
            if request.POST.get("_print"):          # ABC_COMMIT_CHECK: save, then print the D.O report
                return redirect(reverse("sales:do_print", args=[kind, do.pk]))
            return redirect("sales:do_edit", kind=kind, pk=do.pk)

    buyer = form["buyer"].value() or ""
    ctx = {"form": form, "details": details, "deliveries": deliveries, "adjusts": adjusts, "alters": alters, "do": do, "kind": kind,
           "title": title, "do_type": do_type, "cfg": cfg, "print_options": print_options(kind),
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
@perm_or_right("core.delete_domaster")          # role right Delete when rights checking is on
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


# --------------------------------------------------------------------------- D.O print (Oracle report buttons)
# CREDIT_DO_ENTRY: ADV_Credit_DO.rep (also after Save), DO_NO_AMNT_REP.rep, do_history.rep
# do_entry (Export): DO_NO_REP.rep (also after Save), DO_NO_AMNT_REP.rep, Credit_DO_REP.rep, do_history.rep
# adj_do_entry: ADJUSTMENT_DO_REP.rep (also after Save), DO_NO_REP.REP, DO_NO_AMNT_REP.rep, Credit_DO_REP.rep, do_history.rep
# do_entry_CASH: DO_cash_REP.rep (also after Save)
PRINTS = {
    "credit": [("do", "Advance D.O", "ADV_Credit_DO.rep"), ("amnt", "D.O with L/C amendment", "DO_NO_AMNT_REP.rep"),
               ("history", "D.O History", "do_history.rep")],
    "export": [("do", "Delivery Order", "DO_NO_REP.rep"), ("amnt", "D.O with L/C amendment", "DO_NO_AMNT_REP.rep"),
               ("pi", "D.O with PI information", "Credit_DO_REP.rep"), ("history", "D.O History", "do_history.rep")],
    "adjust": [("do", "Adjustment D.O", "ADJUSTMENT_DO_REP.rep"), ("lc", "Delivery Order (L/C)", "DO_NO_REP.rep"),
               ("amnt", "D.O with L/C amendment", "DO_NO_AMNT_REP.rep"), ("pi", "D.O with PI information", "Credit_DO_REP.rep"),
               ("history", "D.O History", "do_history.rep")],
    "cash": [("do", "Cash D.O", "DO_cash_REP.rep"), ("history", "D.O History", "do_history.rep")],
}
BANNER = {"credit": "ADVANCE DO", "cash": "CASH DO", "export": "", "adjust": "ADJUSTMENT DO"}


def print_options(kind):
    return [(k, label) for k, label, _ in PRINTS.get(kind, [])]


def _kg_words(total, printing):
    """Quantity in words: 'Twelve Thousand Five Hundred Point Five Kg'."""
    total = Decimal(total or 0).quantize(Decimal("0.01"))
    whole = int(total)
    text = printing.number_in_words(whole)
    frac = str(total).split(".")[1].rstrip("0") if "." in str(total) else ""
    if frac:
        text += " Point " + " ".join(printing.number_in_words(int(c)) for c in frac)
    return text + " Kg Only"


@login_required
def do_print(request, kind, pk):
    from core.models import CompanyInfo, LcDel, LcMaster, PiMaster, YarnCount
    from . import printing
    do_type, title = _type(kind)
    do = get_object_or_404(DoMaster.objects.select_related("buyer"), pk=pk, type=do_type)
    options = PRINTS.get(kind, [])
    v = request.GET.get("type") or "do"
    if v not in [k for k, _, _ in options]:
        v = "do"
    names = dict(YarnCount.objects.values_list("count_code", "count_name"))
    details = dict(YarnCount.objects.values_list("count_code", "count_details"))

    def kg(x):
        return Decimal(str(x or 0))

    lines = []
    for d in do.details.select_related("yarn_count").order_by("id"):
        code = d.yarn_count_id
        q, r = kg(d.no_of_kg), kg(d.rate_per_kg)
        lines.append({"pi": d.pi_no, "count": names.get(code, code or ""), "desc": details.get(code, ""),
                      "kg": q, "bag": q / 50, "rate": r, "amount": q * r, "curren": d.curren,
                      "lbs": d.lbs, "rate_lbs": d.rate_lbs})
    deliveries = []
    for c in do.challan_counts.order_by("id"):
        code = str(c.ch_count_code) if c.ch_count_code is not None else ""
        q, r = kg(c.ch_no_of_kg), kg(c.c_rate_per_kg)
        deliveries.append({"pi": c.ch_pi_no, "count": c.ch_count_name or names.get(code, code),
                           "desc": details.get(code, ""), "kg": q, "bag": q / 50, "rate": r, "amount": q * r, "curren": c.ch_curren})
    adjusts = [{"do": a.do_no, "count": a.count_name or names.get(a.conut_code, a.conut_code), "kg": kg(a.qnty),
                "rate": kg(a.rate), "amount": kg(a.qnty) * kg(a.rate)} for a in do.adjustments.order_by("id")]
    history = []
    if v == "history":
        for h in LcDel.objects.filter(do_no=do.do_number, company_name=do.company_name).order_by("del_date", "challan_no"):
            q, r = kg(h.no_of_kg), kg(h.rate_per_kg)
            history.append({"date": h.del_date, "challan": h.challan_no, "count": names.get(h.yarn_count_id, h.yarn_count_id or ""),
                            "kg": q, "rate": r, "amount": q * r})

    lc = LcMaster.objects.filter(lc_number=do.lc_number).first() if do.lc_number else None
    lc_pis = list(lc.pis.values_list("pi_number", flat=True)) if lc else []
    pi_dates = [d.strftime("%d-%m-%Y") for d in PiMaster.objects.filter(pi_number__in=lc_pis).values_list("pi_date", flat=True) if d]
    # DO_NO_AMNT_REP: "Amnt :" / "Amendment Date :" = LC_MASTER.AMNT, AMNT_DATE
    amendment = {"amnt": lc.amnt, "date": lc.amnt_date} if (lc and v == "amnt") else None
    bank, _ = printing.bank_text(lc.lc_op_bank_cd, with_branch=True) if lc else ("", "")

    total_kg = sum((l["kg"] for l in lines), Decimal(0))
    company = CompanyInfo.objects.filter(comp_sort__iexact=(do.company_name or "").strip()).first() or CompanyInfo.objects.first()
    label = dict((k, l) for k, l, _ in options).get(v, "Delivery Order")
    ctx = {
        "do": do, "kind": kind, "v": v, "label": label, "banner": BANNER.get(kind, "") if v == "do" else "",
        "lines": lines, "deliveries": deliveries, "adjusts": adjusts, "history": history,
        "total_kg": total_kg, "total_bag": total_kg / 50, "total_amount": sum((l["amount"] for l in lines), Decimal(0)),
        "del_kg": sum((l["kg"] for l in deliveries), Decimal(0)), "del_amount": sum((l["amount"] for l in deliveries), Decimal(0)),
        "adj_kg": sum((a["kg"] for a in adjusts), Decimal(0)), "adj_amount": sum((a["amount"] for a in adjusts), Decimal(0)),
        "hist_kg": sum((h["kg"] for h in history), Decimal(0)), "hist_amount": sum((h["amount"] for h in history), Decimal(0)),
        "kg_words": _kg_words(total_kg, printing),
        "hist_bal": total_kg - sum((h["kg"] for h in history), Decimal(0)),
        "currency": ", ".join(sorted({(l["curren"] or "").strip() for l in lines if l["curren"]})) or ("BDT" if kind == "cash" else "USD"),
        "lc": lc, "lc_pis": ", ".join(lc_pis), "pi_dates": ", ".join(pi_dates), "bank": bank, "amendment": amendment,
        "show_lc": v in ("do", "lc", "amnt") and kind in ("export", "adjust") or v in ("lc", "amnt"),
        "show_pi": v == "pi" or (v == "do" and kind == "credit"),
        "show_lbs": kind == "cash", "company": company, "has_logo": printing.logo_bytes()[0] is not None,
        "buyer_address": printing.buyer_address(do.buyer),
        "signs": ["Manager (Marketing)", "GM (Marketing)", "Executive Director", "CS/CEO"],
    }
    return render(request, "sales/do_print.html", ctx)
