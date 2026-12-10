#!/usr/bin/env bash
# The discounts branch with its first two commits pushed and an open pull request without
# comments. The third commit, which loads discounts from the pricing service (bugs C and E), is
# committed but not pushed.
source "$(dirname "$0")/lib.sh"
reset_repo
git -C "$CLONE" checkout -q -b "$BRANCH"
apply_step 01-discount-codes "Add discount codes"
apply_step 02-redeem-codes "Redeem each discount code once per customer"
git -C "$CLONE" push -q -f -u origin "$BRANCH"
pushed=$(short_head)
open_pull_request >/dev/null
apply_step 03-load-discounts "Load discounts from the pricing service"
echo "Pushed HEAD of discounts: $pushed"
echo "Unpushed commit: $(short_head)"
done_message
