from django import forms
from django.forms import BaseInlineFormSet, inlineformset_factory

from core.models import PiDetail, PiMaster

DATE = forms.DateInput(attrs={"autocomplete": "off"}, format="%Y-%m-%d")   # flatpickr date picker
STATUS_CHOICES = [("", ""), ("VA", "Valid"), ("IN", "Expired")]           # see CF_ST function
REVISE_CHOICES = [("N", "No"), ("Y", "Yes")]
DEFAULT_PAYMENT_TYPES = ["At Sight", "Deferred", "Usance", "Cash"]
DEFAULT_CURRENCIES = ["USD", "EURO", "TAKA"]


def _choices_with_existing(model, field, defaults, current=None):
    """Dropdown values = defaults + every value already used in Oracle data (+ the current one)."""
    values = list(defaults)
    try:
        used = (model.objects.exclude(**{field: ""}).values_list(field, flat=True).distinct()[:50])
        values += [v.strip() for v in used if v and v.strip()]
    except Exception:       # table not ready yet (e.g. before migrate)
        pass
    if current:
        values.append(current.strip())
    seen, out = set(), [("", "")]
    for v in values:
        if v.lower() not in seen:
            seen.add(v.lower())
            out.append((v, v))
    return out


class PiMasterForm(forms.ModelForm):
    """Same fields and order as the PI Information block of PI_ENTRY.fmb."""
    status = forms.ChoiceField(choices=STATUS_CHOICES, required=False)
    rev_state = forms.ChoiceField(choices=REVISE_CHOICES, required=False, initial="N")
    payment_type = forms.ChoiceField(required=False)

    class Meta:
        model = PiMaster
        fields = ["pi_number", "pi_date", "buyer", "at_sight", "bank", "delivery_period", "over_due", "status",
                  "mc_stat", "remarks1", "rev_state", "payment_type", "byr_req"]
        widgets = {"pi_date": DATE, "remarks1": forms.Textarea(attrs={"rows": 3})}
        labels = {"pi_number": "PI No", "pi_date": "PI Date", "buyer": "Buyer Name", "at_sight": "At Sight",
                  "bank": "Advising Bank", "delivery_period": "Delivery Period", "over_due": "Over Due",
                  "mc_stat": "Duration", "remarks1": "Comments", "rev_state": "Revise",
                  "payment_type": "Payment Type", "byr_req": "Buyer References"}

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        inst = self.instance
        self.fields["pi_number"].required = False
        self.fields["pi_number"].widget.attrs["placeholder"] = "auto"
        self.fields["pi_date"].required = True
        self.fields["buyer"].required = True
        self.fields["buyer"].error_messages["required"] = "Please  insert a Buyer"
        self.fields["mc_stat"].widget.attrs["placeholder"] = "days"
        self.fields["payment_type"].choices = _choices_with_existing(
            PiMaster, "payment_type", DEFAULT_PAYMENT_TYPES, inst.payment_type if inst else None)
        if inst and inst.pk:
            self.fields["pi_number"].disabled = True     # number changes only through "Rev. PI Form"
            if inst.status and inst.status not in dict(STATUS_CHOICES):   # keep legacy values selectable
                self.fields["status"].choices = STATUS_CHOICES + [(inst.status, inst.status)]
            if inst.rev_state and inst.rev_state not in dict(REVISE_CHOICES):
                self.fields["rev_state"].choices = REVISE_CHOICES + [(inst.rev_state, inst.rev_state)]
        for f in self.fields.values():
            css = "custom-select custom-select-sm" if isinstance(f.widget, forms.Select) else "form-control form-control-sm"
            f.widget.attrs.setdefault("class", css)
        for name in ("buyer", "bank"):
            self.fields[name].widget.attrs["data-lov"] = "1"   # searchable dropdown (replaces LOV)

    def clean_pi_number(self):
        num = (self.cleaned_data.get("pi_number") or "").strip()
        if num and PiMaster.objects.filter(pi_number=num).exclude(pk=self.instance.pk).exists():
            raise forms.ValidationError("The PI Number Already Exist")
        return num

    def clean_mc_stat(self):
        v = (self.cleaned_data.get("mc_stat") or "").strip()
        if v and not v.isdigit():
            raise forms.ValidationError("Enter the number of days, e.g. 30")
        return v


class PiDetailForm(forms.ModelForm):
    """One row of the PI Count Info grid."""
    curren = forms.ChoiceField(required=False)

    class Meta:
        model = PiDetail
        fields = ["yarn_count", "no_of_kg", "unit_price", "curren"]

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["yarn_count"].required = True
        self.fields["no_of_kg"].required = True
        self.fields["unit_price"].required = True
        self.fields["no_of_kg"].error_messages["required"] = "Please  insert Quantity"
        self.fields["unit_price"].error_messages["required"] = "Please  insert unit price"
        current = self.instance.curren if self.instance and self.instance.pk else None
        self.fields["curren"].choices = _choices_with_existing(PiDetail, "curren", DEFAULT_CURRENCIES, current)
        if not current:
            self.initial.setdefault("curren", "USD")
        self.fields["yarn_count"].widget.attrs.update({"class": "custom-select custom-select-sm count-select", "data-lov": "1"})
        self.fields["no_of_kg"].widget.attrs.update({"class": "form-control form-control-sm text-right qty"})
        self.fields["unit_price"].widget.attrs.update({"class": "form-control form-control-sm text-right price"})
        self.fields["curren"].widget.attrs.update({"class": "custom-select custom-select-sm"})


class BasePiDetailFormSet(BaseInlineFormSet):
    def add_fields(self, form, index):
        super().add_fields(form, index)
        if "DELETE" in form.fields:
            form.fields["DELETE"].widget.attrs["class"] = "custom-control-input"


PiDetailFormSet = inlineformset_factory(
    PiMaster, PiDetail, form=PiDetailForm, formset=BasePiDetailFormSet,
    extra=8, can_delete=True, min_num=1, validate_min=True,      # 8 visible rows, like the Oracle block
)
