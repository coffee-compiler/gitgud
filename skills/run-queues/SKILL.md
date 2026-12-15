---
name: run-queues
description: >
  Plan ordered issue queues interactively, then coordinate independent issues
  in parallel through review and merge. Use when the user requests ordered queues
  with at most one active issue per queue.
---

# Run ordered queues

Keep replies concise. Accept named lists of issue numbers or URLs. Example input:

    Table: 101, 102
    Other: 201, 202

Use only the supplied issues. Respect planning-only requests. Use relevant guidance
where available and carry out any remaining steps yourself.

## Plan all queues together

Read every issue, discussion, repository instructions and relevant code. Resolve
ambiguous references, duplicates and dependency cycles. Identify shared decisions
first, then interview the user one question at a time about each issue. Recommend
an answer and wait for the reply. Investigate facts yourself.

Settle scope, edge cases, acceptance criteria and testable steps for every issue.
Show the ordered plans and which issues can overlap. Once decisions are settled,
update any unclear, incomplete or outdated issue in place with a specific title,
problem, expected behavior and acceptance criteria. Preserve relevant context and
verify edits. Finish planning and issue updates across all queues before coding.

## Schedule independent work

- Track the first unmerged issue in each queue, its branch, PR or merge request,
  checks, review status and blockers. Resume existing work. Never skip a blocked
  issue or start its successor before confirming the merge.
- Compare dependencies, shared files, schemas, migrations and generated outputs.
  Run independent heads in parallel with separate workers and isolated worktrees
  when available. Serialize likely conflicts. Reassess after scope changes and merges.
- Give each worker its settled plan and the completion rules below. Keep unrelated
  queues moving. For example, 102 may start as soon as 101 merges if 201 is still
  in review and the changes are independent.

## Complete each active issue

Use one branch per issue. Check, commit and push each plan step separately and open
a linked draft PR on the first push. Verify acceptance criteria and run project checks.

Review the full branch in order. First perform an in-depth quality review for risky
behavior, failure paths, regressions and overengineering. Fix what you can within
scope. Then perform a quick read-only review of the updated diff for defects and missing tests.
Investigate potential issues, fix confirmed problems within scope where possible
and explain dismissals. After each set of fixes, check, commit and push
before proceeding.

For each distinct finding you cannot resolve within the issue, including work
outside its scope or manual testing you cannot perform, search for an existing
work item. Reuse a match or create a separate work item when possible. Link the
original issue and PR, describe the evidence and impact, and specify what to fix
or verify. Label unverified concerns clearly. Report the work item link or, if
filing is unavailable, the reason and a ready-to-file title and description.
Keep follow-ups out of the agreed queues unless the user adds them.

If a finding prevents meeting acceptance criteria, completing required checks
or merging safely, pause that queue and report the blocker. Filing it does
not clear the blocker. Track other follow-ups separately from the review loop.

Repeat both reviews until they pass on the same revision with no unresolved
findings affecting this change.

Mark the PR ready, satisfy required checks and approvals, and merge. Repeat the
checks and reviews after any further changes. Confirm the merge, refresh the target
branch and reschedule immediately. Report merged PR links and remaining blockers
by queue.
