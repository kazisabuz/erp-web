from django import forms
from django.forms import BaseInlineFormSet, inlineformset_factory

from core.models import PiDetail, PiMaster

DATE = forms.DateInput(attrs={"autocomplete": "off"}, format="%Y-%m-%d")   # flatpickr date picker
STATUS_CHOICES = [("", "---------"), ("VA", "Valid"), ("IN", "Expired")]   # see CF_ST function
WIDE = {"byr_req", "remarks1", "remarks2", "delivery_period"}


class PiMasterForm(forms.ModelForm):
    status = forms.ChoiceField(choices=STATUS_CHOICES, required=False)

    class Meta:
        model = PiMaster
        fields = ["pi_number", "pi_date", "buyer", "company_name", "bank", "nego_bank", "payment_type",
                  "at_sight", "over_due", "libor", "mc_stat", "status", "delivery_period", "byr_req",
                  "remarks1", "remarks2"]
        widgets = {"pi_date": DATE,
                   "remarks1": forms.Textarea(attrs={"rows": 2}),
                   "remarks2": forms.Textarea(attrs={"rows": 2})}
        labels = {"pi_number": "PI Number (blank = auto)", "nego_bank": "Negotiating bank",
                  "mc_stat": "Validity (days)", "byr_req": "Buyer requirement", "libor": "LIBOR"}

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["pi_number"].required = False
        self.fields["pi_date"].required = True
        self.fields["buyer"].required = True
        self.fields["buyer"].error_messages["required"] = "Please  insert a Buyer"
        if self.instance and self.instance.pk:
            self.fields["pi_number"].disabled = True     # number changes only through "Revise"
            cur = self.instance.status
            if cur and cur not in dict(STATUS_CHOICES):   # keep unexpected legacy values selectable
                self.fields["status"].choices = STATUS_CHOICES + [(cur, cur)]
        for f in self.fields.values():
            css = "custom-select" if isinstance(f.widget, forms.Select) else "form-control"
            f.widget.attrs.setdefault("class", css)
        for name in ("buyer", "bank", "nego_bank"):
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
    class Meta:
        model = PiDetail
        fields = ["yarn_count", "no_of_kg", "unit_price", "bag", "curren"]

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["yarn_count"].required = True
        self.fields["no_of_kg"].required = True
        self.fields["unit_price"].required = True
        self.fields["no_of_kg"].error_messages["required"] = "Please  insert Quantity"
        self.fields["unit_price"].error_messages["required"] = "Please  insert unit price"
        self.fields["yarn_count"].widget.attrs.update({"class": "custom-select", "data-lov": "1"})
        self.fields["no_of_kg"].widget.attrs.update({"class": "form-control text-right qty"})
        self.fields["unit_price"].widget.attrs.update({"class": "form-control text-right price"})
        self.fields["bag"].widget.attrs.update({"class": "form-control text-right"})
        self.fields["curren"].widget.attrs.update({"class": "form-control", "placeholder": "USD"})


class BasePiDetailFormSet(BaseInlineFormSet):
    def add_fields(self, form, index):
        super().add_fields(form, index)
        if "DELETE" in form.fields:
            form.fields["DELETE"].widget.attrs["class"] = "custom-control-input"


PiDetailFormSet = inlineformset_factory(
    PiMaster, PiDetail, form=PiDetailForm, formset=BasePiDetailFormSet, extra=3, can_delete=True, min_num=1, validate_min=True,
)
