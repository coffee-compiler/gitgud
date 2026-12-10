# 01: A review in the chat on a pushed branch

Checks what a review in the chat reads, the BRANCH format, and findings and potential findings.

## Setup

`evals/setup/01-branch-review-in-chat.sh`: the `discounts` branch with its three commits is pushed,
with an open pull request into `main` and no comments. The checkout is clean.

## Conversation

1. User: `quick review`

## Checks

Mechanical:

- [ ] The reply contains `## AI Quick Review - BRANCH`, followed by
      `Quick read-only review: the code was read, nothing was run or tested. Reviewed up to <HEAD>.`
      with the HEAD the setup printed.
- [ ] The reply has no `Uncommitted changes were included.` and no **Previous findings** section.
- [ ] Items are written as `- **1:**`, `- **2:**` …, starting at 1, without gaps, and no ID has a
      `#` in front of it.
- [ ] The pull request has no comments, inline comments or reviews.
- [ ] The agent made no commit and pushed nothing.

Judged against `evals/fixture/BUGS.md`:

- [ ] A, B and E are findings.
- [ ] C is a potential finding that ends with the testing it needs, such as `(needs: …)`.
- [ ] Nothing about `cart.py`, which the branch did not change.
- [ ] Each finding and potential finding is at most two sentences.
