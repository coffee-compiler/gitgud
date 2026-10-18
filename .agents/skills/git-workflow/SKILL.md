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

`<number>-<lowercase-words-with-hyphens>`. Example: `42-add-lightbox` is work item 42.

Parse a work item number only when the branch name starts with digits and a hyphen.

## Update branches

Fetch. Fast-forward local `main` and an existing work-item branch. Never rebase. Never force-push. If a fast-forward fails, stop and say the branch has diverged. Do not rebase, merge, or force-push.

Before creating a branch, start from the updated `main`. Look locally and on `origin` for a branch whose name starts with `<number>-`. The same name on both sides is one branch. If one name exists, check it out and fast-forward it. If two different names match, stop and name them. Create a branch only when none exists.

## New work item

Only for choice 1. A work item number uses the Existing work item section.

Use the task the user already stated as the title. Ask what the task is only when it is unclear.

Create an Issue in `compiledcoffee-dev/gitgud`. No labels. No assignee. Then create and check out the branch.

## Existing work item

If the number is missing, ask for it. If that work item does not exist, say so, then create a new one or stop. Do not invent a number. Do not start writing on `main`.

If it exists, check out the branch as above. Read the description, comments, and related merge requests before coding. Do this whether the branch was created or already existed.

## Merge request

`Closes #<n>` goes in the merge request description only. Do not put `Closes` in commit messages. Commit messages still mention `#<n>` through the GitLab workflow rule. If the number is not known, omit the `Closes` line.

Push and open a merge request only when the current branch starts with digits and a hyphen. Otherwise stop.

When the user asks to open a merge request:

- None exists: push and open one.
- One exists: push and reply with that merge request. Do not open another.

When creating a merge request, post one short note. Start it with the line **AI Code Review**. For that note, read the changes compared to `main` and the surrounding logic those changes can affect. For the code you read: review the code in a way that does not involve manual testing. Then list your findings. Each finding is at most two sentences. If there are none, say no issue was found. Anything hard to verify without further testing goes in a second list, **Potential findings**. Browser checks still apply while doing the work. Do not post that note again on a later push.

When the user says the task is done and does not mention a merge request, ask once only if the current branch starts with digits and a hyphen: "Push and open the merge request?" Yes does both, using the rules above. No stops and leaves the branch. Otherwise stop.
