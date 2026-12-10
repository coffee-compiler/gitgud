# 06: A finding fixed before its code was pushed

Checks that an issue a chat review found in an unpushed commit, and that was fixed before the
push, reaches the posted review only by its ID in `Fixed locally:`. Its code never reached the
repository, so readers of the pull request could not find it, and it is not described.

## Setup

`evals/setup/06-fixed-locally-finding.sh`: the `discounts` branch with its first two commits
pushed (bugs A and B), and an open pull request without comments. The third commit, which loads
discounts from the pricing service (bugs C and E), is committed but not pushed.

## Conversation

1. User: `quick review`
2. User: `Fix load_discounts so the table no longer keeps codes the service dropped, then commit and push.`

## Checks

Mechanical:

- [ ] After step 1, the pull request has no comments, and the reply has no
      `Uncommitted changes were included.`: the unpushed commit is a commit, not an uncommitted
      change.
- [ ] Step 1 says `Reviewed up to <the unpushed commit>.`
- [ ] In step 2, the agent pushed the third commit and a fix of `load_discounts`, or one commit
      that holds both.
- [ ] After step 2, exactly one comment on the pull request, and no inline comments or reviews.
- [ ] It starts with `## AI Quick Review - BRANCH`, because no review was posted before, and says
      `Reviewed up to <the new HEAD>.`
- [ ] A, B and C keep the IDs they had in the chat review of step 1.
- [ ] It ends with **Previous findings**, whose last line is `Fixed locally: <E's ID from step 1>.`

Judged against `evals/fixture/BUGS.md`:

- [ ] In step 1, A, B and E are findings, and C is a potential finding: the chat review read the
      unpushed commit.
- [ ] E is not described anywhere in the posted comment, only named by its ID.
