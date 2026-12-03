---
name: commit-and-merge-request
description: >
  Write commits, push, and open merge requests for a GitLab work item. Use when committing,
  pushing, opening a merge request, or pushing fixes for a review on a merge request,
  including when the user asks to commit on `main`.
  Do not use when the current project folder does not contain a git repository that is pushed to GitLab.
---

# Commit and merge request

Never guess the work item. It is known from the digits that start the branch name (if that work item exists), otherwise from the `Closes #<n>` line of an open merge request from this branch (if there are several, ask the user which), otherwise from the user. On `main`, there is none.

Read the current checkout before committing or pushing. A branch read at the start of the session may be outdated.

## Commits

When the current work item is known, every new commit message you write mentions `#<n>`. Commits that are moved or cherry-picked keep their messages. Do not put `Closes` in commit messages. If the work item is not known, omit `#<n>`.

Never commit on `main`. If the user asks to commit there, do not commit. Say why, then ask whether to create a new work item or use an existing one. Then get onto that work item's branch, reusing one whose name starts with `<number>-` if it exists locally or on `origin` and otherwise naming it `<number>-<slug>` from its title (`Add lightbox.` is `42-add-lightbox`), bring the changes along without stashing them, and commit there. If several branches match, git refuses the switch, or a new branch would carry commits of local `main` that `origin/main` does not have, say what you found and ask. Never force the switch.

On every branch, if a commit would include paths this agent did not edit, do not commit yet. Name those paths and ask the user which to do: commit only the paths this agent edited, leave everything uncommitted, or include the other paths too.

## Merge request

Push or open a merge request only from a branch that is not `main` and whose work item is known. Otherwise say why and stop.

`Closes #<n>` goes in the merge request description only.

When the user asks to open a merge request:

- None exists: push and open one.
- One exists, including when the create races: push and reply with that merge request. Do not open another.
