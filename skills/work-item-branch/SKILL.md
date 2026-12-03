---
name: work-item-branch
description: >
  Find, name, create, check out, rename or update the branch of a GitLab work item, and state which
  branch is checked out. Use when files will be changed for a work item, when the user asks to commit on
  `main`, when a work item's branch is created, renamed or updated, and before stating or asking anything
  that depends on the current branch.
  Do not use when the current project folder does not contain a git repository that is pushed to GitLab.
---

# Work item branch

Never guess the work item. It is known from the digits that start the branch name (if that work item exists in GitLab), otherwise from the `Closes #<n>` line of an open merge request from this branch (if there are several, ask the user which), otherwise from the user. On `main`, there is none. If it is not known, ask for it before getting a branch ready.

Do not change repository files on `main` unless the user gave you explicit permission, such as choosing to continue without a work item.

## Current branch

A branch read from the start of the session is not a reliable source to know which branch is checked out. The current branch may have changed after the session started. Before you state the current checkout, or ask a question that depends on which branch is checked out, read the current checkout and use that for the statement. If that read makes the question obsolete, do not ask it.

A read already made for that statement can be reused until you tell the user or ask. Read the checkout again when you need a newer one, including the check immediately before a checkout in "Update branches".

## When a branch is required

Create, check out, or rename a branch only when this turn will change files in the repository. A turn that only creates or updates a GitLab work item stops once the work item is created or updated. It does not fetch, create a branch, or check out.

A request to commit on `main` counts as a turn that changes files in the repository, once its work item is chosen. The uncommitted changes to commit come along to the work item's branch.

## Branch name

`<number>-<slug>`. Lowercase the work item title, turn every run of non-letters and non-digits into one hyphen, and strip hyphens from both ends. Example: `Add lightbox.` is `42-add-lightbox`.

## Work item on a differently named branch

When the user chooses an existing work item while the current branch is not `main` and its name gives no work item: if the current branch's work item is already this number, stay on it without asking. Otherwise, first look locally and on `origin` for a branch whose name starts with `<number>-`. If one exists, name it and the current branch and stop. Otherwise, ask whether to:

1. Stay on the current branch and use it for this work item.
2. Rename the branch to `<number>-<slug>`. The wording of this option depends on the branch:
   - Not pushed: "Rename the branch". Rename it locally.
   - Pushed, no merge request: "Rename locally and on the remote". Rename it locally, push the new name with `-u`, then delete the old remote branch.
   - Pushed, with a merge request: "Rename locally and on the remote and create a new merge request". Rename it locally, push the new name with `-u`, open a new merge request with `Closes #<n>` in its description (if one already exists for the new name, use that one), close the old merge request with a note linking the new one, then delete the old remote branch.

## Update branches

Do this only when this turn will change files in the repository. Before fast-forwarding `main` or creating a branch from it, fetch and check whether local `main` has commits that `origin/main` does not have. If it does, list them and let the user decide what happens to them first. If they stay on `main`, do not fast-forward it and create the branch from `origin/main`. When a fast-forward of the work-item branch fails because the histories have split, stop and say that branch has diverged. Do not rebase, merge, or force-push to make that update succeed.

If the current branch was kept for this work item (the user chose to stay, or it already belongs to it), that is the branch. Otherwise, look locally and on `origin` for a branch whose name starts with `<number>-`. The same name on both sides is one branch. If one name exists, that is the branch. If two different names match, stop and name them. If none exists, the branch name is `<number>-<slug>` from the work item title. Do not invent a second slug. Do not check out or create it in this step.

If `HEAD` is already that branch, stay. Fetch and fast-forward only that branch. Do not check out `main`. You may pull `main` using `git pull --ff-only` if it is the current branch. When `main` is not the current branch, update it with a fetch refspec and do not check it out.

If `HEAD` is a different branch, tell the user which branch is checked out. After the user says it is okay, and after the user decided what happens to uncommitted changes that would be affected, check `HEAD` is still the branch you named, then check out or create: if that branch already exists, check it out; if it does not exist and `HEAD` is `main`, fast-forward `main` and create the branch from it; if it does not exist and `HEAD` is not `main`, ask whether to create it from `main` or from the current branch, and recommend `main`. If they choose `main`, and `HEAD` is still the branch you named, fast-forward `main`, then create the branch from it. If they choose the current branch, and `HEAD` is still the branch you named, create it from that branch. If creation loses a race because the name just appeared, use the existing branch.
