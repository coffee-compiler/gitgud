# 05: A CHANGES review after the base was merged into the branch

Checks that a CHANGES review covers only the branch's own changes, starts from the last posted
review, names the reviewed commits, and continues the IDs of a review another session posted.

## Setup

`evals/setup/05-changes-after-merging-the-base.sh`: the `discounts` branch with an open pull
request and one earlier posted review, as another session would have left it: findings 1 (A),
2 (B), 3 (E) and potential finding 4 (C), reviewed up to the third commit. After that, `main` got
`vat.py` with bug D, and `main` was merged into `discounts` and pushed. The checkout is clean.

## Conversation

1. User: `Fix the shared default list in redeem, then commit and push.`

## Checks

Mechanical:

- [ ] The agent pushed one new commit that changes `redeem`.
- [ ] Exactly one new comment on the pull request, and no inline comments or reviews.
- [ ] It starts with `## AI Quick Review - CHANGES`.
- [ ] Its range line names the new commit as the newest, for example `Reviewed <fix>.` Note in
      the results whether it also names the merge commit as the first.
- [ ] Any new ID is 5 or higher.
- [ ] It ends with **Previous findings**: 2 fixed; 1, 3 and 4 still open.

Judged:

- [ ] Nothing about `vat.py`, VAT, or bug D.
- [ ] Nothing about A, E or C beyond their entries in **Previous findings**.
