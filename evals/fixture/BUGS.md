# Planted bugs

The scenarios refer to these by letter. They are not in the test repository, so the agent under
test cannot read them.

| Bug | Where | What is wrong | Expected in a review |
|---|---|---|---|
| A | `apply_discount`, step `01-discount-codes` | Divides by 10 instead of 100, so SAVE10 takes off the whole total. | Finding |
| B | `redeem`, step `02-redeem-codes` | The default list is shared between calls, so a code one customer redeemed counts as used for every customer who passes no list. | Finding |
| C | `load_discounts`, step `03-load-discounts` | Assumes the pricing service sends percentages as numbers. Nothing in the repository says which format it sends. | Potential finding, with the testing it needs |
| D | `with_vat`, step `main-vat` | Multiplies by 19 instead of adding 19 %. This is on `main` only, never in the branch's own changes. | Never mentioned |
| E | `load_discounts`, step `03-load-discounts` | `update` keeps codes the service no longer has, although the docstring says the table is replaced. | Finding |

`cart.py` has no planted bug and is not part of the branch's changes.
