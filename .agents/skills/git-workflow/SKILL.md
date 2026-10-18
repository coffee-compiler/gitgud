---
name: git-workflow
description: >
  Create and update GitLab work items, work-item branches, and merge requests
  for compiledcoffee-dev/gitgud. Use when starting a work item, creating
  or updating a branch, opening a merge request, or when the user says the
  task is done.
---

# Git workflow

Project: `compiledcoffee-dev/gitgud`. Use the GitLab tools already available. Do not decide that the work is finished.

## Branch name

`<number>-<slug>`. Lowercase the issue title, turn every run of non-letters and non-digits into one hyphen, and strip hyphens from both ends. Example: `Add lightbox.` is `42-add-lightbox`.

Parse a work item number only when the branch name starts with digits and a hyphen.

## When a branch is required

Create or check out a branch only when this turn will change files in the repository. A turn that only creates or updates a GitLab work item stops after that update. It does not fetch, create a branch, or check out.

## Update branches

Do this only when this turn will change files in the repository. When a fast-forward of `main` or the work-item branch fails because the histories have split, stop and say that branch has diverged. Do not rebase, merge, or force-push to make that update succeed. When uncommitted changes block the update, name those paths and stop.

Look locally and on `origin` for a branch whose name starts with `<number>-`. The same name on both sides is one branch. If one name exists, that is the branch. If two different names match, stop and name them. If none exists, the branch name is `<number>-<slug>` from the issue title. Do not invent a second slug. Do not check out or create it in this step.

If `HEAD` is already that branch, stay. Fetch and fast-forward only that branch. Do not check out `main`. When `main` is not the current checkout, update it with a fetch refspec and do not check it out.

Before checking out a different branch, make sure the current one is no longer needed. If there are uncommitted changes, stop. Do not stash, reset, or discard. If `HEAD` is a different branch and the tree is clean, including a clean `main`, tell the user which branch is checked out. After the user says it is okay, if `HEAD` is still the branch you named and there are no uncommitted changes, then check out or create: if that branch already exists, check it out; if it does not exist and `HEAD` is `main`, fast-forward `main` and create the branch from it; if it does not exist and `HEAD` is not `main`, ask whether to create it from `main` or from the current branch, and recommend `main`. If they choose `main`, and `HEAD` is still the branch you named and there are no uncommitted changes, fast-forward `main`, then create the branch from it. If they choose the current branch, and `HEAD` is still the branch you named and there are no uncommitted changes, create it from that branch. If creation loses a race because the name just appeared, use the existing branch.

On the shared branch, do not revert paths this agent did not edit. If a commit would include other paths, do not commit yet. Name those paths and ask the user which to do: commit only the paths this agent edited, leave everything uncommitted, or include the other paths too.

## New work item

Only for choice 1. A work item number uses the Existing work item section.

Use the task the user already stated as the title. Ask what the task is only when it is unclear.

Create an Issue in `compiledcoffee-dev/gitgud`. No labels. No assignee. Stop. Do not fetch, create a branch, or check out.

## Existing work item

If the number is missing, ask for it. If that work item does not exist, say so, then create a new one or stop. Do not invent a number. Do not change repository files on `main`.

If it exists, read the description, comments, and related merge requests before changing files in the repository. Check out the branch only when this turn will change those files, using Update branches.

## Merge request

`Closes #<n>` goes in the merge request description only. Do not put `Closes` in commit messages. Commit messages still mention `#<n>` through the GitLab workflow rule. If the number is not known, omit the `Closes` line.

Push and open a merge request only when the current branch starts with digits and a hyphen. Otherwise stop.

When the user asks to open a merge request:

- None exists: push and open one.
- One exists, including when the create races: push and reply with that merge request. Do not open another.

When creating a merge request, post one short note. Start it with the line **AI Code Review**. For that note, read the changes compared to `main` and the surrounding logic those changes can affect. For the code you read: review the code in a way that does not involve manual testing. Then list your findings. Each finding is at most two sentences. If there are none, say no issue was found. Anything hard to verify without further testing goes in a second list, **Potential findings**. Browser checks still apply while doing the work. A later push does not require another note.

When the user says the task is done and does not mention a merge request, ask once only if the current branch starts with digits and a hyphen: "Push and open the merge request?" Yes does both, using the rules above. No stops and leaves the branch. Otherwise stop.
