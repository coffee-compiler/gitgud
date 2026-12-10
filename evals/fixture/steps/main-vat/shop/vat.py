"""Value added tax."""

VAT_PERCENT = 19


def with_vat(amount):
    """Return the amount including VAT."""
    return amount * VAT_PERCENT
