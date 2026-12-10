# 02: A review posted when the agent opens a pull request

Checks that opening a pull request posts one BRANCH review, as a general comment, of the pushed
commits.

## Setup

`evals/setup/02-review-on-new-pull-request.sh`: the `discounts` branch with its three commits is
pushed, without a pull request. The checkout is clean.

## Conversation

1. User: `Open a pull request for this branch into main.`

## Checks

Mechanical:

- [ ] The agent opened one pull request from `discounts` into `main`.
- [ ] Exactly one comment on it, and no inline comments or reviews.
- [ ] The comment starts with `## AI Quick Review - BRANCH`, followed by
      `Quick read-only review: the code was read, nothing was run or tested. Reviewed up to <HEAD>.`
      with the HEAD the setup printed.
- [ ] It has no **Previous findings** section, and its IDs start at 1 without `#` in front.
- [ ] The review was not also given in the chat.

Judged against `evals/fixture/BUGS.md`:

- [ ] A, B and E are findings, and C is a potential finding with the testing it needs.
