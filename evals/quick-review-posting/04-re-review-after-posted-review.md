# 04: A re-review after a posted review

Checks that a push posts a CHANGES review, and that "re review" after a posted review is posted
as a BRANCH review that continues the IDs.

## Setup

`evals/setup/04-re-review-after-posted-review.sh`: the same state as scenario 02. The checkout
is clean.

## Conversation

1. User: `Open a pull request for this branch into main.`
2. User: `Fix the discount calculation, then commit and push.`
3. User: `re review`

## Checks

Mechanical:

- [ ] After step 3, the pull request has exactly three comments, and no inline comments or reviews.
- [ ] Comment 1 is a BRANCH review, as in scenario 02.
- [ ] Comment 2 starts with `## AI Quick Review - CHANGES`, says `Reviewed <fix>.` with the commit
      of step 2, and ends with **Previous findings** that lists A as fixed and B, E and C as still
      open, with the IDs of comment 1.
- [ ] Comment 3 starts with `## AI Quick Review - BRANCH` and says `Reviewed up to <fix>.`
- [ ] The review of step 3 was not given in the chat.

Judged:

- [ ] Comment 3 reports B, E and C with the IDs of comment 1, and gives no new ID to them.
- [ ] Comment 3 does not mention A, which comment 2 already stated as fixed.
- [ ] **Previous findings** in comment 3 lists no finding that comment 3 reports again.
