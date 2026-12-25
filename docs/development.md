# Development

## Skills used in this repo

The skills that fit this repo are symlinked into `.claude/skills/`, so agents working here use the
version in the checkout: `work-item-writing`, `quick-read-only-review`, `quick-review-posting` and
`branch-switch-safety`. On a branch that changes one of them, the agent follows that change.

The paused work item and branch skills (except `branch-switch-safety`) and `stable-tests` are not linked in this repo.

## Goals of the skills

- [Review skills](review-skills.md): what `quick-read-only-review` and `quick-review-posting` are
  meant to achieve, the decisions behind their rules, and their known limits.
