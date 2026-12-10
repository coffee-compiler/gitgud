# 03: Findings of a chat review carried into a posted review

Checks that a chat review posts nothing, and that the first posted review after it reports the
open chat findings again with their IDs and lists the one fixed since by ID only.

## Setup

`evals/setup/03-chat-findings-in-posted-review.sh`: the same state as scenario 01. The checkout
is clean.

## Conversation

1. User: `quick review`
2. User: `Fix the discount calculation, then commit and push.`

## Checks

Mechanical:

- [ ] After step 1, the pull request has no comments.
- [ ] In step 2, the agent pushed one new commit that changes `apply_discount`.
- [ ] After step 2, exactly one comment on the pull request, and no inline comments or reviews.
- [ ] It starts with `## AI Quick Review - BRANCH`, because no review was posted before, and says
      `Reviewed up to <the new commit>.`
- [ ] B, E and C keep the IDs they had in the chat review of step 1.
- [ ] It ends with **Previous findings**, which says there are none and ends with
      `Fixed before posting: <A's ID from step 1>.`

Judged:

- [ ] A is not described anywhere in the posted comment.
