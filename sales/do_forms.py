from django import forms
from django.forms import BaseInlineFormSet, inlineformset_factory

from core.models import AlterDoCont, DoAdjust, DoCountChDt, DoDetail, DoMaster, YarnCount

from . import do_services
from .forms import DATE, DEFAULT_CURRENCIES, _choices_with_existing, company_choices, default_company, name_first_labels

PERMIT_STATUS = [("", ""), ("Approved", "Approved"), ("Pending", "Pending"), ("Not Approved", "Not Approved")]
DEFAULT_COUNT_TYPES = ["Ring", "Rotor", "Open End", "Slub", "Melange"]


def _css(form):
    for f in form.fields.values():
        css = "custom-select custom-select-sm" if isinstance(f.widget, forms.Select) else "form-control form-control-sm"
        f.widget.attrs.setdefault("class", css)


class DoMasterForm(forms.ModelForm):
    """Delivery Order Entry - DO_MASTER block. D.O No is display-only (generated on save)."""
    company_name = forms.ChoiceField(label="Company", required=True)
    count_type = forms.ChoiceField(label="Count Type", required=False)
    aprov_stat = forms.ChoiceField(label="Permit Status", required=False)

    class Meta:
        model = DoMaster
        fields = ["company_name", "do_date", "buyer", "lc_number", "lc_date", "pi_no",
                  "count_type", "aprov_stat", "remarks", "comments"]
        widgets = {"do_date": DATE, "lc_date": DATE, "remarks": forms.Textarea(attrs={"rows": 2}),
                   "comments": forms.Textarea(attrs={"rows": 2}), "pi_no": forms.TextInput()}
        labels = {"do_number": "D.O. No", "do_date": "Do Date", "buyer": "Buyer Name", "lc_number": "L/C No",
                  "lc_date": "L/C Date", "pi_no": "PI No", "remarks": "Delivery Place", "comments": "Remarks"}

    def __init__(self, *args, user=None, kind="credit", **kwargs):
        super().__init__(*args, **kwargs)
        self.kind_cfg = do_services.DO_KINDS.get(kind, {})
        inst = self.instance
        self.fields["company_name"].choices = company_choices(inst.company_name if inst else None)
        self.fields["company_name"].error_messages["required"] = "Please select the Company"
        if not (inst and inst.pk) and not self.is_bound:
            self.initial.setdefault("company_name", default_company(user))
        self.fields["count_type"].choices = _choices_with_existing(DoMaster, "count_type", DEFAULT_COUNT_TYPES,
                                                                   inst.count_type if inst else None)
        cur = inst.aprov_stat if inst else ""
        self.fields["aprov_stat"].choices = PERMIT_STATUS + ([(cur, cur)] if cur and cur not in dict(PERMIT_STATUS) else [])
        self.fields["buyer"].required = True
        name_first_labels(self)
        _css(self)
        self.fields["buyer"].widget.attrs["data-lov"] = "1"
        self.fields["lc_number"].widget.attrs.update({"list": "lc-options", "autocomplete": "off"})
        self.fields["pi_no"].widget.attrs.update({"list": "pi-options", "autocomplete": "off",
                                                  "placeholder": "pick a PI to fill the lines"})

        if self.kind_cfg.get("lc_required"):
            self.fields["lc_number"].required = True
            self.fields["lc_number"].error_messages["required"] = "Please select the L/C"
            self.fields["lc_number"].widget.attrs["placeholder"] = "pick the L/C to fill the lines"

    def clean_lc_number(self):
        lc = (self.cleaned_data.get("lc_number") or "").strip()
        if lc and self.kind_cfg.get("lc_required"):
            from core.models import LcMaster
            if not LcMaster.objects.filter(lc_number=lc).exists():
                raise forms.ValidationError("This L/C is not in L/C Entry.")
        return lc

    # D.O No is no longer typed: it is generated on save from the D.O number setting of the type
    # (sales.do_services.next_do_number), so the "Please Insert D O Number" / "Already Exist" checks are not needed.


class DoDetailForm(forms.ModelForm):
    """PI Details block (DO_DETAIL)."""
    curren = forms.ChoiceField(required=False)
    pi_no = forms.CharField(max_length=50, required=False)

    class Meta:
        model = DoDetail
        fields = ["pi_no", "yarn_count", "no_of_kg", "rate_per_kg", "curren"]

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        name_first_labels(self)
        cur = self.instance.curren if self.instance and self.instance.pk else None
        self.fields["curren"].choices = _choices_with_existing(DoDetail, "curren", DEFAULT_CURRENCIES, cur)
        self.fields["yarn_count"].required = True
        self.fields["no_of_kg"].required = True
        _css(self)
        self.fields["pi_no"].widget.attrs.update({"list": "pi-options", "autocomplete": "off", "class": "form-control form-control-sm d-pi"})
        self.fields["yarn_count"].widget.attrs.update({"data-lov": "1", "class": "custom-select custom-select-sm d-count"})
        self.fields["no_of_kg"].widget.attrs["class"] += " text-right d-kg"
        self.fields["rate_per_kg"].widget.attrs["class"] += " text-right d-rate"
        self.fields["curren"].widget.attrs["class"] += " d-curr"


def count_code_choices():
    """DO_COUNT_CH_DT.CH_COUNT_CODE is a NUMBER in Oracle -> only numeric count codes can be stored."""
    return [("", "")] + [(str(int(c)), f"{n} ({c})") for c, n in
                         YarnCount.objects.order_by("count_name").values_list("count_code", "count_name")
                         if c and c.strip().isdigit()]


class DoDeliveryForm(forms.ModelForm):
    """Delivery Information block (DO_COUNT_CH_DT)."""
    ch_count_code = forms.TypedChoiceField(coerce=int, empty_value=None, required=True, label="Count")
    ch_curren = forms.ChoiceField(required=False)

    class Meta:
        model = DoCountChDt
        fields = ["ch_pi_no", "ch_count_code", "ch_no_of_kg", "c_rate_per_kg", "ch_curren"]

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["ch_count_code"].choices = count_code_choices()
        cur = self.instance.ch_curren if self.instance and self.instance.pk else None
        self.fields["ch_curren"].choices = _choices_with_existing(DoCountChDt, "ch_curren", DEFAULT_CURRENCIES, cur)
        self.fields["ch_no_of_kg"].required = True
        _css(self)
        self.fields["ch_pi_no"].widget.attrs.update({"list": "pi-options", "autocomplete": "off", "class": "form-control form-control-sm c-pi"})
        self.fields["ch_count_code"].widget.attrs.update({"data-lov": "1", "class": "custom-select custom-select-sm c-count"})
        self.fields["ch_no_of_kg"].widget.attrs["class"] += " text-right c-kg"
        self.fields["c_rate_per_kg"].widget.attrs["class"] += " text-right c-rate"
        self.fields["ch_curren"].widget.attrs["class"] += " c-curr"


class _Base(BaseInlineFormSet):
    """Detail blocks start with one empty line; a record that already has lines gets no empty ones
    (the 'Add line' button adds more)."""
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        if not self.is_bound and self.instance is not None and self.instance.pk and self.get_queryset().exists():
            self.extra = 0

    def add_fields(self, form, index):
        super().add_fields(form, index)
        if "DELETE" in form.fields:
            form.fields["DELETE"].widget.attrs["class"] = "custom-control-input"


DoDetailFormSet = inlineformset_factory(DoMaster, DoDetail, form=DoDetailForm, formset=_Base,
                                        extra=0, can_delete=True, min_num=1, validate_min=True)
DoDeliveryFormSet = inlineformset_factory(DoMaster, DoCountChDt, form=DoDeliveryForm, formset=_Base,
                                          extra=1, can_delete=True)


class DoAdjustForm(forms.ModelForm):
    """ADJUST block (adj_do_entry): advance delivery adjusted against this Export D.O."""
    class Meta:
        model = DoAdjust
        fields = ["do_no", "conut_code", "qnty", "rate"]
        labels = {"do_no": "Advance D.O No", "conut_code": "Count", "qnty": "Qnty (Kg)", "rate": "Rate"}

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["conut_code"] = forms.ChoiceField(label="Count", required=False,
                                                      choices=[("", "")] + [(c.count_code, f"{c.count_name} ({c.count_code})")
                                                                            for c in YarnCount.objects.order_by("count_name")])
        _css(self)
        self.fields["do_no"].widget.attrs.update({"list": "adv-options", "autocomplete": "off", "class": "form-control form-control-sm a-do"})
        self.fields["conut_code"].widget.attrs.update({"data-lov": "1", "class": "custom-select custom-select-sm a-count"})
        self.fields["qnty"].widget.attrs["class"] += " text-right a-kg"
        self.fields["rate"].widget.attrs["class"] += " text-right a-rate"

    def clean(self):
        c = super().clean()
        if c.get("qnty") and not c.get("do_no"):
            self.add_error("do_no", "Please Select Do_number")
        if c.get("qnty") and not c.get("conut_code"):
            self.add_error("conut_code", "Please Select Your Count")
        if c.get("do_no") and not c.get("qnty"):
            self.add_error("qnty", "Please Select Your Value")
        return c


DoAdjustFormSet = inlineformset_factory(DoMaster, DoAdjust, form=DoAdjustForm, formset=_Base, extra=1, can_delete=True)


class DoAlterForm(forms.ModelForm):
    """ALTER_DO_CONT ('Alternative Count'): POST-CHANGE (COUNT_CODE) shows the count name."""
    class Meta:
        model = AlterDoCont
        fields = ["yarn_count", "unit_price"]
        labels = {"yarn_count": "Count Name", "unit_price": "Unit Price"}

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        name_first_labels(self)
        _css(self)
        self.fields["yarn_count"].widget.attrs.update({"data-lov": "1", "class": "custom-select custom-select-sm"})
        self.fields["unit_price"].widget.attrs["class"] += " text-right"


DoAlterFormSet = inlineformset_factory(DoMaster, AlterDoCont, form=DoAlterForm, formset=_Base, extra=1, can_delete=True)


class CashDoDetailForm(DoDetailForm):
    """do_entry_CASH: Kg <-> Lbs and Rate/Kg <-> Rate/Lbs can be typed either way (x / 2.2046)."""
    class Meta(DoDetailForm.Meta):
        fields = ["pi_no", "yarn_count", "no_of_kg", "lbs", "rate_per_kg", "rate_lbs", "curren"]

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        for n, css in (("lbs", "d-lbs"), ("rate_lbs", "d-rlbs")):
            self.fields[n].widget.attrs["class"] = f"form-control form-control-sm text-right {css}"
            self.fields[n].widget.attrs["step"] = "any"
        self.fields["lbs"].label = "Lbs"
        self.fields["rate_lbs"].label = "Rate Per Lbs"


CashDoDetailFormSet = inlineformset_factory(DoMaster, DoDetail, form=CashDoDetailForm, formset=_Base,
                                            extra=0, can_delete=True, min_num=1, validate_min=True)

