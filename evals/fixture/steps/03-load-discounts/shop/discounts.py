"""Discount codes for the shop."""

import json
import urllib.request

DISCOUNTS = {"SAVE10": 10, "SAVE25": 25}


def apply_discount(total, code):
    """Return the total after taking off the code's discount in percent."""
    percent = DISCOUNTS.get(code)
    if percent is None:
        raise ValueError(f"unknown discount code: {code}")
    return total - total * percent / 10


def redeem(code, redeemed=[]):
    """Redeem a code for one customer, who can use each code once.

    Pass the codes this customer already redeemed.
    """
    if code in redeemed:
        raise ValueError(f"discount code already used: {code}")
    redeemed.append(code)
    return code


def load_discounts(url):
    """Replace the discount table with the one from the pricing service."""
    with urllib.request.urlopen(url, timeout=5) as response:
        table = json.load(response)
    if not isinstance(table, dict):
        raise ValueError("the pricing service did not send a table of codes")
    # Assumes the service sends whole percents, like the table above.
    for code, percent in table.items():
        if isinstance(percent, bool) or not isinstance(percent, (int, float)):
            raise ValueError(f"bad discount for {code}: {percent!r}")
        if not 0 <= percent <= 100:
            raise ValueError(f"bad discount for {code}: {percent!r}")
    DISCOUNTS.update(table)
