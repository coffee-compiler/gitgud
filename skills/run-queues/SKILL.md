---
name: run-queues
description: Run ordered issue queues from interactive planning through PR merge. Use when explicitly asked to execute queues with parallel implementation, early draft PRs, and repeated Ponytail and Quick reviews.
---

# Run issue queues

Use this workflow only when the user explicitly requests queue execution or planning. Treat a GitLab merge request as the equivalent of a GitHub PR.

Keep communication concise. Treat queue labels and ordered issue references as inputs. Example invocation only:

    $run-queues
    Table: 101, 102
    Other: 201, 202

Honor narrower requests such as planning only. Never run the example by default.

## Settle all plans before coding

1. Resolve the repository and read every issue, relevant discussion, code, and repository instructions. Clarify ambiguous references, duplicate assignments, or impossible dependency orders. Locate `work-item-writing`, the external Ponytail review skill, and `quick-read-only-review` by name or description. If one is missing, ask for its location or an agreed substitute. Never claim a missing review passed.
2. Interview the user across all queues. Ask one high-impact question at a time, recommend an answer, and follow up on tradeoffs. Resolve shared decisions first, then each issue's scope, edge cases, acceptance criteria, dependencies, and tests. Investigate questions the code can answer yourself.
3. Present an ordered, testable plan for every issue and identify which can overlap. Apply `work-item-writing` to each issue. Update the original wherever it fails that standard or the discussion changed the plan. Preserve relevant context and verify the saved edits.
4. Start implementation only once all plans are settled with the user and necessary issue edits are complete.

## Schedule and implement

- Track each queue's first unmerged issue, branch, PR, checks, review state, and blockers. Resume existing work where possible. Keep one active issue per queue through merge. Never skip a blocked head.
- Compare eligible issues for dependencies, shared files, schemas, migrations, and generated outputs. Run independent heads in parallel with separate workers and isolated worktrees when available. Serialize likely conflicts. Reassess after merges and scope changes. Keep unrelated queues moving. For example, start 101 and 201 together if independent. Once 101 merges, 102 can start while 201 is still in review if they do not conflict.
- Use one branch and PR per issue from the current target branch. Check, commit, and push each plan step separately. Open a linked draft PR on the first meaningful push and keep its checklist and test results current.

## Review each PR until clean

Push-triggered reviews of individual changes do not replace either full review. Review the full PR against its target. Record the starting commit for each round.

1. Run the Ponytail review skill. Fix every finding, run relevant checks, then commit and push changes.
2. Run `quick-read-only-review` in BRANCH mode on the updated PR. Finish the read-only review before making fixes. Fix every confirmed finding. Investigate potential findings, fix valid ones, and record evidence for dismissed ones. Run checks, then commit and push changes.
3. Repeat from Ponytail if either review found problems or the reviewed code changed. Require both reviews to pass on the same unchanged revision with no unresolved findings. Avoid empty commits. Report persistent blockers instead of declaring success.

## Merge and advance

Mark the PR ready, verify required checks and approvals, and merge according to repository rules. Resolve conflicts or failing checks and repeat both reviews after code changes. Respect branch protections. Confirm the PR actually merged before advancing that queue, including when auto-merge is enabled. Refresh the target branch and reschedule immediately. Finish with merged PR links by queue and any blocked or remaining issues.
