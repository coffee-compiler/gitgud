---
name: work-item
description: >
  Find the current work item (GitLab work item or GitHub issue), decide which work item a task
  belongs to, and create or edit work items in GitLab or GitHub. Use when starting to plan a work item, before changing files in the
  repository, when the current work item is needed, and when creating or editing a work item.
  Not about how its text is worded.
  Do not use when the current project folder does not contain a git repository that is pushed to GitLab or GitHub.
---

# Work item

A work item is a GitLab work item or a GitHub issue.

The current project in GitLab or GitHub is the one the project folder is pushed to (`origin`). If it is unclear which platform that is, ask the user.

On GitHub, issues and pull requests share one number sequence. Always check that a number belongs to an issue, not a pull request.

Creating or editing a work item means writing its title and description and, if there is anything to add that does not fit there, posting it as a comment on the work item.

Never guess the current work item. Use the rules below to get this information. You may only continue working without knowing the current work item if the user gave you explicit permission.
Do not change repository files on `main` unless the user gave you explicit permission. Choosing "Continue without a work item" below counts as that permission.
On every branch, do not revert paths this agent did not edit, unless the user confirmed discarding them.

## Current work item

Read the current checkout before relying on the branch name. A branch read at the start of the session may be outdated.

The work item of the current branch is known when one of these applies, checked in this order:

1. The branch name starts with digits and a hyphen. The digits are the work item number. Check in GitLab or GitHub that this work item exists. If it does not, or if the number is a GitHub pull request, continue with rule 2.
2. An open merge request or pull request from this branch has a `Closes #<n>` line in its description. On GitHub, any closing keyword counts, such as `Closes`, `Fixes` or `Resolves`. To find it, list the open merge requests or pull requests of the project and keep those whose source branch equals the current branch. On GitHub, ignore pull requests from forks with the same branch name. If there is one, use the work item its closing line names. If there are several (for example, with different target branches), list them with their target branch and closing line, and ask the user which one belongs to this branch's work item. Do not pick one yourself.
3. The user stated the work item for this branch.

On `main`, there is no current work item.

## Work item gate

Before changing files in the repository, if the current branch is `main` or its work item is not known, ask the user:

1. Create a new work item.
2. Use an existing work item.
3. Continue without a work item.

If the message already chooses one of these, or already gives a work item number, skip the question. Questions, explanations, and planning are not changes to files in the repository. Do not ask for those.

- For 1, follow "New work item".
- For 2, follow "Existing work item". Do not change files in the repository until the branch for that work item is ready.
- For 3, do the task on the current branch. On `main`, change files but never commit. This choice holds for the current branch for the rest of the conversation, unless the user changes it.

## Editing an existing work item

Do not rewrite a work item the user did not ask to change. Rewrite its text only when the user asks, or confirms a suggestion to rewrite it, and change only the parts they asked for.

## New work item

Ask what the task is only when it is unclear.

Create the work item in the GitLab or GitHub project the current repository belongs to. No labels. No assignee.

Stop once that is done. Do not fetch, create a branch, or check out a branch in this turn. Exception: when the user asked to commit on `main` and chose a new work item for it, continue by getting its branch ready and committing there.

## Existing work item

If the work item number is missing, ask for it. If that work item does not exist, say so and ask the user whether to create a new one or stop. Do not invent a number. If the number is a GitHub pull request, say so and ask for the issue number.

If it exists, read the description, comments, and related merge requests or pull requests before changing files in the repository.

To change its text, follow "Editing an existing work item", then update the work item in GitLab or GitHub.

Get its branch ready only when this turn will change files in the repository, and only after that. A turn that only creates or updates a work item stops there.
