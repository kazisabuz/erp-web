from django import forms
from django.forms import BaseInlineFormSet, inlineformset_factory

from core.models import Bank, LcDetail, LcMaster

from . import lc_services
from .forms import DATE, _choices_with_existing, company_choices, default_company, name_first_labels

LC_STATUS = [("", ""), ("VA", "Valid"), ("IN", "Expired"), ("CN", "Cancel")]
DEFAULT_LC_TYPES = ["Back to Back", "Export", "Local", "EDF", "UPAS"]
DEFAULT_CURRENCIES = ["USD", "EURO", "BD. TAKA"]


def bank_choices():
    """Bank dropdown labels by NAME: 'Bank Name, Branch (code)'."""
    return [("", "")] + [(b.bank_code, f"{b.bank_name.strip()}{', ' + b.branch_name.strip() if b.branch_name else ''} ({b.bank_code})")
                         for b in Bank.objects.order_by("bank_name")]


class LcMasterForm(forms.ModelForm):
    """L/C ENTRY SCREEN - LC_MASTER block (same labels as LC_ENTRY.fmb)."""
    status = forms.ChoiceField(choices=LC_STATUS, required=False)
    curren = forms.ChoiceField(required=False)
    lc_type = forms.ChoiceField(required=False)
    lc_op_bank_cd = forms.ChoiceField(required=False)
    adv_bank_cd = forms.ChoiceField(required=False)
    company_name = forms.ChoiceField(label="Company", required=True)

    class Meta:
        model = LcMaster
        fields = ["sl_no", "company_name", "lc_number", "lc_date", "lc_rec_date", "buyer", "lc_value", "curren",
                  "shipment_date", "expire_date", "lc_op_bank_cd", "adv_bank_cd", "tenor", "ovr_due", "matur_opt",
                  "lc_type", "mast_lcn_no", "germents_item", "germent_qnt", "unit_qnt", "status", "remarks"]
        widgets = {"lc_date": DATE, "lc_rec_date": DATE, "shipment_date": DATE, "expire_date": DATE,
                   "remarks": forms.Textarea(attrs={"rows": 2})}
        labels = {"sl_no": "LC Sl No", "company_name": "Company", "lc_number": "L/c Number", "lc_date": "L/C Date",
                  "lc_rec_date": "LC Rcv Date", "buyer": "Buyer Name", "lc_value": "L/c Value", "curren": "Currency",
                  "shipment_date": "Shipment Date", "expire_date": "Expiry Date", "lc_op_bank_cd": "LC opening Bank",
                  "adv_bank_cd": "Advising/nego Bank", "tenor": "Tenor", "ovr_due": "Over Due",
                  "matur_opt": "Maturity Option", "lc_type": "L/C Type", "mast_lcn_no": "Master L/c No",
                  "germents_item": "Germents Item", "germent_qnt": "Germents Qnty", "unit_qnt": "Unit",
                  "status": "Status", "remarks": "Comments"}

    def __init__(self, *args, user=None, **kwargs):
        super().__init__(*args, **kwargs)
        inst = self.instance
        self.fields["company_name"].choices = company_choices(inst.company_name if inst else None)
        self.fields["company_name"].error_messages["required"] = "Please select the Company"
        if not (inst and inst.pk) and not self.is_bound:
            self.initial.setdefault("company_name", default_company(user))
        name_first_labels(self)
        banks = bank_choices()
        for name in ("lc_op_bank_cd", "adv_bank_cd"):
            cur = getattr(inst, name, "") if inst else ""
            self.fields[name].choices = banks + ([(cur, cur)] if cur and cur not in dict(banks) else [])
        self.fields["curren"].choices = _choices_with_existing(LcMaster, "curren", DEFAULT_CURRENCIES,
                                                               inst.curren if inst else None)
        # garments unit: from the Unit Entry form (Administration > Master Data > Unit Entry)
        from masterdata.screen_defs import unit_names
        cur_unit = (inst.unit_qnt or "") if inst else ""
        units = [("", "")] + unit_names(LcMaster._meta.get_field("unit_qnt").max_length)
        if cur_unit and cur_unit not in dict(units):
            units.append((cur_unit, cur_unit))
        self.fields["unit_qnt"] = forms.ChoiceField(label="Unit", required=False, choices=units,
                                                    widget=forms.Select(attrs={"class": "custom-select custom-select-sm",
                                                                               "data-lov": "1"}))
        self.fields["lc_type"].choices = _choices_with_existing(LcMaster, "lc_type", DEFAULT_LC_TYPES,
                                                                inst.lc_type if inst else None)
        if inst and inst.status and inst.status not in dict(LC_STATUS):
            self.fields["status"].choices = LC_STATUS + [(inst.status, inst.status)]
        self.fields["lc_date"].error_messages["required"] = "Please Insert L/C  Date"
        self.fields["buyer"].required = True
        self.fields["sl_no"].required = False
        self.fields["sl_no"].widget.attrs["placeholder"] = "auto"
        if inst and inst.pk:
            # PI/count lines are linked by LC number, so it can't be changed after saving
            self.fields["lc_number"].disabled = True
        for f in self.fields.values():
            css = "custom-select custom-select-sm" if isinstance(f.widget, forms.Select) else "form-control form-control-sm"
            f.widget.attrs.setdefault("class", css)
        for name in ("buyer", "lc_op_bank_cd", "adv_bank_cd"):
            self.fields[name].widget.attrs["data-lov"] = "1"

    def clean_lc_number(self):
        num = (self.cleaned_data.get("lc_number") or "").strip()
        if not self.instance.pk and LcMaster.objects.filter(lc_number=num).exists():
            raise forms.ValidationError("The LC number Already Exist")
        return num

    def clean(self):
        c = super().clean()
        lc_date, ship, exp = c.get("lc_date"), c.get("shipment_date"), c.get("expire_date")
        # WHEN-VALIDATE-ITEM: ABC_MESSAGE only (no RAISE) -> a warning, the L/C is still saved
        self.warnings = []
        if ship and lc_date and ship < lc_date:
            self.warnings.append("Shipment date less then L/C date")
        if exp and ship and exp < ship:
            self.warnings.append("Expiry date less then Shipment date")
        sl = c.get("sl_no")
        if sl and lc_services.sl_no_exists(sl, c.get("company_name"), self.instance.pk):
            self.add_error("sl_no", "The LC Serial number Already Exist")
        return c


class LcDetailForm(forms.ModelForm):
    """PI Info block (LC_DETAIL): one PI per row; PI value is filled from the PI on save."""
    pi_number = forms.CharField(max_length=50, required=True)

    class Meta:
        model = LcDetail
        fields = ["pi_number"]

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["pi_number"].widget.attrs.update({"class": "form-control form-control-sm pi-input",
                                                       "list": "pi-options", "autocomplete": "off",
                                                       "placeholder": "type or pick a PI number"})


class BaseLcDetailFormSet(BaseInlineFormSet):
    def add_fields(self, form, index):
        super().add_fields(form, index)
        if "DELETE" in form.fields:
            form.fields["DELETE"].widget.attrs["class"] = "custom-control-input"

    def clean(self):
        super().clean()
        seen = set()
        for f in self.forms:
            if not hasattr(f, "cleaned_data") or f.cleaned_data.get("DELETE"):
                continue
            num = (f.cleaned_data.get("pi_number") or "").strip()
            if not num:
                continue
            if num in seen:
                f.add_error("pi_number", "This PI is already in the list")
            seen.add(num)
            # A PI may legitimately appear again in an amendment ("<LC> AMD"), so another LC using it is only
            # shown as a warning on screen, not blocked.


LcDetailFormSet = inlineformset_factory(
    LcMaster, LcDetail, form=LcDetailForm, formset=BaseLcDetailFormSet,
    extra=0, can_delete=True, min_num=1, validate_min=True,
)
