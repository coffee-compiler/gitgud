---
name: run-issue
description: >
  Take one issue from an interactive planning session through merge. Use when
  asked to implement a single issue with early draft PR creation, a posted review
  per commit, and repeated in-depth and quick read-only reviews.
---

# Run one issue

Accept an issue number or URL. Keep replies concise and respect requests to stop
at a particular stage. PR also means merge request on GitLab. Use relevant
guidance when available. Otherwise do the work yourself as described below.

## Settle the plan

Read the issue, discussion, repository instructions and relevant code. Resolve
ambiguous references and look for existing work. Answer factual questions from
the repository. Ask the user one decision at a time, recommend an answer, explain
the tradeoff briefly and wait for their reply. Follow up until scope, edge cases,
acceptance criteria and tests are settled. Summarize the agreed steps.

Only then edit the original issue if needed. Give it a specific title and describe
the problem, expected behavior and verifiable acceptance criteria. Preserve relevant
context, remove superseded requirements and verify the saved text.

## Implement and post a review per commit

Use the issue branch and reuse an existing PR when applicable. Check each meaningful
step, commit it separately and push immediately. Open a linked draft PR on the first
push if none exists.

After every commit, including fixes and documentation changes, post a quick read-only
review on the PR before the next commit. Cover the full branch on opening and the
new commit thereafter. Identify the revision and report concrete findings with
locations and consequences, potential concerns to check, or a clean result. Verify
the post. Reuse an equivalent automatic post. Track findings through resolution.

## Review and merge

Verify acceptance criteria and run project checks. Repeat both reviews on the full
diff against the target branch. Per-commit reviews alone cannot satisfy this loop.

1. Perform an in-depth quality review. Trace risky code through callers, failure
   paths and data changes. Look for regressions, missing safeguards, unnecessary
   abstractions and overengineering. Fix in-scope findings you can resolve
   with the simplest change that preserves agreed behavior.
2. Perform a fresh quick read-only review of the updated branch. Read the diff and
   surrounding code without editing or running tests during the review. Look for
   correctness gaps, unintended changes and missing tests. Investigate potential problems,
   fix confirmed issues within scope where possible and explain dismissals.

After each stage with fixes, check, commit, push and post as above before continuing.
Skip empty commits.

For each distinct finding you cannot resolve within the issue, including work
outside its scope or manual testing you cannot perform, search for an existing
work item. Reuse a match or create a separate work item when possible. Link the
original issue and PR, describe the evidence and impact, and specify what to fix
or verify. Label unverified concerns clearly. Report the work item link or, if
filing is unavailable, the reason and a ready-to-file title and description.

If a finding prevents meeting acceptance criteria, completing required checks
or merging safely, pause the merge and report the blocker. Filing it does
not clear the blocker. Track other follow-ups separately from the review loop.

Repeat from step 1 until both reviews pass on the same revision with no unresolved
findings affecting this change.

Mark the PR ready, verify required checks and approvals, and merge under repository
rules. Apply the same commit and review process to conflict or CI fixes. Confirm the
merge and report the issue and PR links, checks and outcome, or the specific blocker.
