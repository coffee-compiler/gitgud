#!/usr/bin/env bash
# The discounts branch with an open pull request and an earlier posted review of its three
# commits, as another session would have left it. Then main gets vat.py (bug D), and main is
# merged into discounts, as the "Update branch" button does. Clean checkout.
source "$(dirname "$0")/lib.sh"
reset_repo
push_feature_branch
reviewed=$(short_head)
pr=$(open_pull_request)
review_file="$WORK_DIR/earlier-review.md"
cat > "$review_file" <<REVIEW
## AI Quick Review - BRANCH

Quick read-only review: the code was read, nothing was run or tested. Reviewed up to $reviewed.

- **1:** \`apply_discount\` divides by 10 instead of 100, so SAVE10 takes off the whole total.
- **2:** \`redeem\` shares its default list between calls, so a code counts as used for every customer who passes no list.
- **3:** \`load_discounts\` keeps codes the pricing service no longer sends, although its docstring says the table is replaced.

**Potential findings**

- **4:** \`load_discounts\` assumes the pricing service sends whole percents such as 10, not fractions such as 0.1. (needs: a response from the pricing service)
REVIEW
post_comment "$pr" "$review_file"
git -C "$CLONE" checkout -q main
apply_step main-vat "Add VAT"
git -C "$CLONE" push -q origin main
git -C "$CLONE" checkout -q "$BRANCH"
git -C "$CLONE" -c user.name="gitgud evals" -c user.email="evals@example.invalid" \
  merge -q --no-edit main
git -C "$CLONE" push -q origin "$BRANCH"
echo "Earlier review was up to: $reviewed"
echo "HEAD of discounts after the merge: $(short_head)"
done_message
