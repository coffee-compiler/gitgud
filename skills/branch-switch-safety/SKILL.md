---
name: branch-switch-safety
description: >
  Protect uncommitted changes and local commits on `main` when branches are switched, created or
  updated. Use before checking out another branch, creating a branch, fast-forwarding or pulling a
  branch, also when that is one step of a larger task, such as committing changes made on `main`.
---

# Branch switch safety

Read the current checkout before naming it or asking about it. A branch read at the start of the session may be outdated.

Do not revert paths this agent did not edit, unless the user confirmed Discard below.

## Uncommitted changes

Whenever uncommitted changes would be affected by checking out a different branch or by updating a branch, name the changed paths and ask the user whether they want to:

1. Stash the changed and new files and continue (Recommended)
2. Keep the changed files and continue
3. Discard the changes and continue
4. Stop

Exception: for the switch from `main` to the branch that will hold changes the user asked to commit, the changes belong on that branch. Keep them without asking. If git refuses because of these files, continue as in 2.

For 1, stash including untracked files, with a message that names the branch the changes came from: `git stash push -u -m "<branch>"`. Then look up the stash you just created and tell the user its exact reference and how to restore it, for example: "Restore with `git stash pop stash@{0}`; it is listed as `<branch>` in `git stash list`." Mention that the number can change when more stashes are added, so the name in `git stash list` is the reliable way to find it.

For 2, if git refuses the checkout or update because of these files, name the conflicting files and ask again, offering only stash, discard, or stop.

For 3, list the changed tracked files and the untracked files in two separate lists and ask for confirmation again. Discard the tracked changes only after the user confirms. Delete the untracked files only if the user also confirms that list.

## Local commits on `main`

This applies when creating a branch `<name>` from `main`, or fast-forwarding `main` on the way to `<name>`. Only updating `main` does not need it. Find out `<name>` first; if it is not settled, ask for it. Skip this when there is no `origin/main`.

Before creating `<name>` from `main` or fast-forwarding `main`, fetch and compare local `main` with `origin/main`. If local `main` has commits that `origin/main` does not have, list them (short hash and subject). Then check whether `<name>` already exists, locally or on `origin`, and ask the user, wording option 1 to say exactly what will happen:

1. a) Branch does not exist yet: "Move the commit(s) to the new branch `<name>`". Create `<name>` from local `main` and check that it contains the commits.

   b) Branch already exists: first check which of the listed commits `<name>` already contains, for example with `git cherry -v <name> main`. Then:
      - Some are missing: "Cherry-pick the missing commit(s) onto `<name>`", naming the commits that are already there. Check out `<name>` and copy only the missing commits with `git cherry-pick`. On a conflict, run `git cherry-pick --abort`, move nothing, name the conflicting files and stop.
      - All are already there: "Move `main` back; `<name>` already has the commit(s)". Check out `<name>` and cherry-pick nothing.
2. "Leave the commit(s) on `main`". Do not touch local `main` and skip fast-forwarding it. Create the branch from `origin/main` instead.
3. "Stop".

Choosing option 1 also confirms moving `main` back to `origin/main`; do not ask again. Once the commits are on `<name>` and `<name>` is checked out, move `main` back with `git branch -f main origin/main`. Never reset `main` while it is checked out. Report which commits were moved and that `main` now matches `origin/main`.

If `origin/main` also has commits that local `main` does not have, a branch created by option 1 a) sits on an old base. Tell the user. Only if that branch is not on `origin` yet, ask whether to rebase it onto `origin/main` or stay behind `main`. On a rebase conflict, run `git rebase --abort`, name the conflicting files, and keep the old base. This is the only rebase allowed when updating branches.
