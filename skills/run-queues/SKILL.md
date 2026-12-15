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
behavior, failure paths, regressions and overengineering. Fix every finding. Then
perform a quick read-only review of the updated diff for defects and missing tests.
After reading, fix confirmed issues and investigate potential ones, fixing valid
concerns and documenting dismissals. After each set of fixes, check, commit and push
before proceeding. Repeat both reviews until clean on the same revision.

Mark the PR ready, satisfy required checks and approvals, and merge. Repeat the
checks and reviews after any further changes. Confirm the merge, refresh the target
branch and reschedule immediately. Report merged PR links and remaining blockers
by queue.
