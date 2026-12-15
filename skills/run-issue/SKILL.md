---
name: run-issue
description: >
  Use when explicitly asked to take a single issue from interactive planning through
  merge, posting a Quick review after every commit and repeating Ponytail and Quick
  reviews until both are clean.
---

# Run one issue

Keep replies concise. Accept an issue number or URL, for example `$run-issue 101`.
Use the issue the user supplied. Respect narrower requests such as planning only.
On GitLab, use a merge request wherever this skill says PR.

## Settle the plan

1. Read the issue, discussion, repository instructions and relevant code. Resolve any
   ambiguity about the repository or issue. Check for an existing branch and PR.
2. Locate `work-item-writing`, `quick-read-only-review`, `quick-review-posting` and
   the external Ponytail review skill. If any are missing, ask where to find them or
   agree on a substitute with the user. Never count an unavailable review as clean.
3. Interview the user one question at a time. Recommend an answer, explain the tradeoff
   briefly, and wait for the reply before following up. Investigate facts yourself.
   Cover scope, edge cases, acceptance criteria and tests. Summarize the agreed steps.
4. Once decisions are settled, check the issue against `work-item-writing` and the plan.
   Rewrite the original only where needed, preserve relevant context and verify any
   edits. Then start implementing.

## Implement and post a review for every commit

Work on the issue branch. Reuse an existing PR when applicable. For each meaningful
step, run relevant checks, commit and push that commit separately. Open a linked
draft PR immediately after the first push if none exists.

After **every commit**, including review fixes and documentation-only changes, use
`quick-read-only-review` and `quick-review-posting` to post a review on the PR before
the next commit. Use BRANCH when opening the PR and CHANGES for each subsequent push
or push to an existing PR. Verify the review was posted for that commit. Reuse an
automatic post covering the same commit and scope to avoid duplicates. Track findings
through resolution, including any from earlier commits.

## Review the full branch until clean

After implementation, verify the agreed acceptance criteria and run the project checks.
Repeat these steps against the full PR diff. Keep review and editing separate.

1. Run Ponytail. Fix all findings, check the fixes, then commit, push and post the
   per-commit review if anything changed.
2. Run `quick-read-only-review` in BRANCH mode on the updated PR. Fix confirmed
   findings and investigate potential ones. Fix valid concerns and record evidence
   for dismissals. Check, commit, push and post the per-commit review for any fixes.
3. Repeat from Ponytail after any fix or revision change. A CHANGES review cannot
   replace the full branch review. Finish only when both full reviews are clean on
   the same revision and no finding remains unresolved. Avoid empty commits.

Mark the PR ready, verify required checks and approvals, and merge under repository
rules. If conflict resolution or CI fixes change the code, follow the same commit
and review steps again. Confirm the merge before reporting success. Return the
issue and PR links, check results and merge status. Report any blocker precisely.
