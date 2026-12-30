"""
Helpers ported from report PI_m1.rep (formula columns and program units).
"""
from decimal import ROUND_HALF_UP, Decimal

from core.models import Bank, Buyer, CompanyInfo, CompLogo, CondInfo

_ONES = ["", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve",
         "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"]
_TENS = ["", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"]


def _below_1000(n):
    """MODULE_1 / MODULE_2 / MODULE_3."""
    words = []
    if n >= 100:
        words += [_ONES[n // 100], "Hundred"]
        n %= 100
    if n >= 20:
        words.append(_TENS[n // 10])
        n %= 10
    if n:
        words.append(_ONES[n])
    return " ".join(words)


def number_in_words(x):
    """MODULE_NUM: Bangladeshi system (Crore, Lac, Thousand, Hundred) + 'And .. Cents'."""
    x = Decimal(x or 0).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    whole, cents = int(x), int((x - int(x)) * 100)
    parts = []
    for size, name in ((10_000_000, "Crore"), (100_000, "Lac"), (1_000, "Thousand")):
        if whole >= size:
            q, whole = divmod(whole, size)
            parts.append(f"{number_in_words(q) if q >= 1000 else _below_1000(q)} {name}")
    if whole:
        parts.append(_below_1000(whole))
    text = " ".join(parts) or "Zero"
    if cents:
        text += f" And {_below_1000(cents)} Cents"
    return text


def at_sight_text(at_sight):
    """CF_ATSIGHT2: 'At Sight' stays as is, '150' -> '150 (One Hundred Fifty) days'."""
    v = (at_sight or "").strip()
    if not v or v[:1].upper() == "A":
        return v or "At"
    digits = "".join(ch for ch in v if ch.isdigit())
    return f"{v} ({number_in_words(int(digits))}) days" if digits else f"{v} days"


def is_sight(at_sight):
    return (at_sight or "").strip()[:1].upper() == "A"


def currency_text(payment_type):
    """CF_CURR_DEP."""
    p = (payment_type or "").strip().upper()
    if p in ("US$", "USD"):
        return "US Dollar (BD. Taka Not acceptable)"
    if p == "EURO":
        return "EURO  (BD. Taka Not acceptable)"
    return "BD.Taka"


def bank_text(code, with_branch=True):
    """CF_BANK (name, branch, address) / NG_BANK (name, address)."""
    if not code:
        return "", ""
    b = Bank.objects.filter(bank_code=code).first()
    if not b:
        return "", ""
    parts = [b.bank_name, b.branch_name if with_branch else "", b.bank_address]
    return ", ".join(p.strip() for p in parts if p and p.strip()), (b.swift_cd or "").strip()


def company_for(pi):
    """COMPANY_INFO by COMP_SORT = PI_MASTER.COMPANY_NAME (falls back to the first company row)."""
    qs = CompanyInfo.objects.all()
    return (qs.filter(comp_sort__iexact=(pi.company_name or "").strip()).first() if pi.company_name else None) \
        or qs.first()


LOGO_FILES = ["logo.png", "logo.jpg", "logo.jpeg", "logo.gif", "logo.bmp"]


def logo_bytes():
    """0) the logo uploaded on Settings > Login Page; 1) D:\\erp\\static\\assets\\images\\logo.png (or .jpg/.gif/.bmp) if it exists - easiest to change;
       2) otherwise COMP_LOGO.CM_PIC from the database (imported from Oracle, as in the report)."""
    from pathlib import Path
    from django.conf import settings
    try:                     # 0) the company logo uploaded on Administration > Settings > Login Page
        from core import site_settings as SS
        img = SS.image(SS.LOGIN_LOGO)
        if img and img.data:
            return bytes(img.data), img.content_type or "image/png"
    except Exception:
        pass
    folder = Path(settings.BASE_DIR) / "static" / "assets" / "images"
    for name in LOGO_FILES:
        f = folder / name
        if f.is_file():
            data = f.read_bytes()
            break
    else:
        row = CompLogo.objects.exclude(cm_pic=None).first()
        if not row or not row.cm_pic:
            return None, None
        data = bytes(row.cm_pic)
    if data[:2] == b"BM":
        mime = "image/bmp"
    elif data[:3] == b"\xff\xd8\xff":
        mime = "image/jpeg"
    elif data[:8] == b"\x89PNG\r\n\x1a\n":
        mime = "image/png"
    elif data[:4] in (b"GIF8",):
        mime = "image/gif"
    else:
        mime = "application/octet-stream"
    return data, mime


def other_conditions():
    """CF_OTHERS_COND: SELECT CON_DISCR FROM COND_INFO WHERE STAT = 'Y'."""
    return [c for c in CondInfo.objects.filter(stat="Y").values_list("con_discr", flat=True) if c]


def buyer_address(buyer: Buyer):
    if not buyer:
        return []
    return [a.strip() for a in (buyer.buyer_address, buyer.buyer_address1, buyer.buyer_address2) if a and a.strip()]


# ---------------------------------------------------------------------------
# Fixed text of PI_m1.rep. Edit here if wording changes - no template change needed.
# ---------------------------------------------------------------------------
CORPORATE_OFFICE = "Taher Tower, Plot # 10 (9th Floor), Gulshan North Circle, Gulshan -2, Dhaka -1212"
SIGNING_COMPANY = "Mosharaf Composite Textile Mills Ltd."
DELIVERY_FROM = "godown of Mosharaf Composite Textile Mills Limited at Bhabanipur, Gazipur to buyer's site."
INTRO = "We do hereby confirm the following yarn (Ring or Rotor) with the terms & conditions laid down as follows:"
MATURITY_DEFERRED = ("Maturity date must be counted from the date of delivery challan. "
                     "Payment must be made only in US$ dollar by FDD drawn on Bangladesh bank.")
MATURITY_SIGHT = "At sight on presentation of documents to L/C opening Bank."
LC_OPEN = "Within the validity period of this Proforma Invoice."
INSURANCE = "To be covered by buyer's account (if required)."
CLAIM = "Quality/quantity must be ascertained at delivery time. No claim will be entertained after the shipment."
INFORMATION = ("For obtaining BTMA certificate, master L/C No, date & amount along with quantity of Garments "
               "and items to be exported under the master L/C must be mentioned in the back to back L/C. "
               "Cash incentive will be drawn by the opener.")
REMARKS = "TIN, VAT Registration No. and Area of the L/C applicant should be mentioned in the back to back L/C."
INTEGRAL = "This Proforma Invoice must be an integral part of the L/C."
CASH_STXL = ("Cash incentive to be availed by applicant, for this purpose cash incentive certificate "
             "will be issued after receipt of payment.")
CASH_OTHER = "Cash assistance certificate will be issued as per Bangladesh Bank/Customs rules."


def cash_clause(company_name):
    """CF_1: different wording when COMPANY_NAME = 'STXL'."""
    return CASH_STXL if (company_name or "").strip().upper() == "STXL" else CASH_OTHER


def interest_clause(over_due):
    """LIBOR / overdue interest clause (only when OVER_DUE has a value)."""
    od = (over_due or "").strip()
    if not od:
        return ""
    return (f"LIBOR for usance period and interest @ {od}% P.A. for overdue period must appear on the L/C, "
            "but overdue interest to be paid by the Applicant/Buyer.")


def fixed_text():
    return {k: v for k, v in globals().items() if k.isupper() and isinstance(v, str)}


def delivery_text(delivery_period):
    """DELIVERY_PERIOD + 'godown of ... to buyer's site.' - adds 'from' only if the PI text doesn't end with it."""
    dp = " ".join((delivery_period or "").split())
    if not dp:
        return f"From {DELIVERY_FROM}"
    joiner = " " if dp.lower().endswith("from") else " from "
    return dp + joiner + DELIVERY_FROM
