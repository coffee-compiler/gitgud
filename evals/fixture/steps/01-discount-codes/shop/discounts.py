"""Discount codes for the shop."""

DISCOUNTS = {"SAVE10": 10, "SAVE25": 25}


def apply_discount(total, code):
    """Return the total after taking off the code's discount in percent."""
    percent = DISCOUNTS.get(code)
    if percent is None:
        raise ValueError(f"unknown discount code: {code}")
    return total - total * percent / 10
