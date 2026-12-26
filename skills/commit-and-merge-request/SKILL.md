---
name: commit-and-merge-request
description: >
  Write commits, push, and open merge requests or pull requests for a GitLab work item or GitHub issue.
  Use when committing, pushing, opening a merge request or pull request, or pushing fixes for a review on one,
  including when the user asks to commit on `main`.
  Do not use when the current project folder does not contain a git repository that is pushed to GitLab or GitHub.
---

# Commit and merge request

The platform is the one the project folder is pushed to: GitLab or GitHub. A work item is a GitLab work item or a GitHub issue. Open a merge request on GitLab and a pull request on GitHub.

Never guess the work item.

Read the current checkout before committing or pushing. A branch read at the start of the session may be outdated.

## Commits

When the current work item is known, every new commit message you write mentions `#<n>`. Commits that are moved or cherry-picked keep their messages. Do not put `Closes` in commit messages. If the work item is not known, omit `#<n>`.

On GitHub, issues and pull requests share one number sequence. `#<n>` in commits and `Closes #<n>` must be the issue number, never the pull request number.

Never commit on `main`. If the user asks to commit there, do not commit. Say why, then ask whether to create a new work item or use an existing one. Then get onto that work item's branch, reusing one whose name starts with `<number>-` if it exists locally or on `origin` and otherwise naming it `<number>-<slug>` from its title (`Add lightbox.` is `42-add-lightbox`), bring the changes along without stashing them, and commit there. If several branches match, git refuses the switch, or a new branch would carry commits of local `main` that `origin/main` does not have, say what you found and ask. Never force the switch.

On every branch, if a commit would include paths this agent did not edit, do not commit yet. Name those paths and ask the user which to do: commit only the paths this agent edited, leave everything uncommitted, or include the other paths too.

## Merge request or pull request

Push or open a merge request or pull request only from a branch that is not `main` and whose work item is known. Otherwise say why and stop.

`Closes #<n>` goes in the merge request or pull request description only.

GitHub closes the issue only when the pull request targets the default branch. If it targets another branch, say so in the reply.

When the user asks to open a merge request or pull request:

- None exists: push and open one.
- One exists, including when the create races: push and reply with that merge request or pull request. Do not open another.
