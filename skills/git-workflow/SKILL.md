---
name: git-workflow
description: >
  Create and update GitLab work items, work-item branches, and merge requests related to a work item
  in the repository that is used in this project.
  Use when starting to plan a work item, starting to modify files in the project, creating
  or updating a branch, opening a merge request or pushing fixes for a review on a merge request.
  Do not use when the current project folder does not contain a git repository that is pushed to GitLab.
---

# Git workflow

The current project in GitLab is the one the project folder is pushed to.
Use the GitLab tools already available.

Never guess the current work item. Use the rules below to get this information. You may only continue working without knowing the current work item if the user gave you explicit permission.
Do not change repository files on `main` unless the user gave you explicit permission. Choosing "Continue without a work item" in the "Work item gate" section counts as that permission.

## GitLab not authorized

When the GitLab tools are missing, or the session or a GitLab call says the GitLab server needs authentication, the GitLab step cannot be done. Do not use other ways to reach GitLab, and do not guess work item numbers. Tell the user that GitLab is not authorized and how to fix it:

1. Open the MCP server settings of the agent they use and authenticate or reconnect the GitLab server. Name the command or settings page for that agent if you know it.
2. Finish the login in the browser.
3. Tools that were unavailable when the session started may only appear after reconnecting in that session or starting a new one.

Then say what you would have done in GitLab, so the user can retry or do it by hand. For a new work item, follow the "Work item text" section and give the title, description, and comment ready to paste, and name the links for the user to add. When a linked work item has no number yet, name it by its title. When the user confirmed a split, do this for every resulting work item. For a confirmed split of an existing work item, also give the updated title, description, and comment of the work item it keeps, ready to paste. The "Work item gate" still applies: while GitLab is unavailable, only "Continue without a work item" lets you change files.

## Current work item

The work item of the current branch is known when one of these applies, checked in this order:

1. The branch name starts with digits and a hyphen. The digits are the work item number. Check in GitLab that this work item exists. If it does not, continue with rule 2.
2. An open merge request from this branch has a `Closes #<n>` line in its description. To find it, list the open merge requests of the project and keep those whose source branch equals the current branch. If there is one, use its `Closes #<n>`. If there are several (for example, with different target branches), list them with their target branch and `Closes` line, and ask the user which one belongs to this branch's work item. Do not pick one yourself.
3. The user stated the work item for this branch.

On `main`, there is no current work item.

## Current branch

A branch read from the start of the session is not a reliable source to know which branch is checked out. The current branch may have changed after the session started. Before you state the current checkout, or ask a question that depends on which branch is checked out, read the current checkout and use that for the statement. If that read makes the question obsolete, do not ask it.

A read already made for that statement can be reused until you tell the user or ask. Read the checkout again when you need a newer one, including the check immediately before a checkout in "Update branches".

## Work item gate

Before changing files in the repository, if the current branch is `main` or its work item is not known, ask the user:

1. Create a new work item.
2. Use an existing work item.
3. Continue without a work item.

If the message already chooses one of these, or already gives a work item number, skip the question. Questions, explanations, and planning are not changes to files in the repository. Do not ask for those.

- For 1, follow the instructions in the "New work item" section.
- For 2, follow the instructions in the "Existing work item" section. Do not change files in the repository until the branch for that work item is ready (see the "Work item on a differently named branch" and "Update branches" sections).
- For 3, do the task on the current branch. On `main`, change files but never commit (see the "Commits" section). This choice holds for the current branch for the rest of the conversation, unless the user changes it.

## Work item text

Before writing or checking a work item's title, description, or comment, load the work-item-writing skill and follow it. If you cannot invoke a skill by name, read `../work-item-writing/SKILL.md` relative to the folder of this `SKILL.md` file: the `work-item-writing` folder next to the `git-workflow` skill folder. In this repo that file is `skills/work-item-writing/SKILL.md`. When the skill is installed, it is `.agents/skills/work-item-writing/SKILL.md`. If neither works, tell the user the skill is missing instead of writing or checking the text.

## Comment

A comment holds only what the work-item-writing skill allows (see the "Work item text" section). Add it when you create or edit the work item. Leave out anything an existing comment already says, and skip the comment when nothing is left. Post the comment on the work item.

## Links

When the user or the conversation already names a work item that is related to this one, link the two in GitLab. Do not search for related work items. After a confirmed split, link the resulting work items to each other.

## Splitting a work item

After a work item's text is written as in the "Work item text" section, check whether it holds too much work: more than one goal that could be delivered and checked on its own, or more than 8 acceptance criteria. If it does not, keep that one work item.

If it does, name the work items you would split it into and ask the user. Keep the one work item unless they confirm the split. When they confirm, follow the "Work item text" section again for the text of each resulting work item. Link those work items to each other, as in the "Links" section.

The same check applies to an existing work item that has not been started: it has no related merge request, and it is not marked as in progress or assigned in GitLab. When you split it, it keeps one part, and the other parts become new work items.

## Editing an existing work item

Do not rewrite a work item the user did not ask to change. Edit its text only when the user asks, or confirms a suggestion to rewrite it. Change only the part they asked for. Follow the "Work item text" section for the new text of the parts being changed.

A required section is missing when a section the work-item-writing skill marks as required is absent (see the "Work item text" section). Judge that by the content, not by the heading text. A heading spelled differently still counts as that section.

When a required section is still missing, name it and ask whether to rewrite the work item following the "Work item text" section. In the question, name each part that would change, such as the missing sections, the title, or text that fits no section and would move into a comment. Wait for the answer before changing anything they did not ask to change. After they confirm, change only the parts they confirmed. Delete nothing unless the user agrees.

## New work item

Follow the "Work item text" section, then the "Splitting a work item" section, before creating anything in GitLab. Ask what the task is only when it is unclear.

Create the one work item, or each work item of a confirmed split, in the GitLab project the current repository belongs to. No labels. No assignee. Then add its comment (see the "Comment" section) and add its links (see the "Links" section). The comment, the links, and every work item from a confirmed split are part of creating the work item.

Stop once that is done. Do not fetch, create a branch, or check out a branch in this turn. Exception: when this was reached because the user asked to commit on `main` (see the "Commits" section), continue as described there.

## Existing work item

If the work item number is missing, ask for it. If that work item does not exist, say so and ask the user whether to create a new one or stop. Do not invent a number.

If it exists, read the description, comments, and related merge requests before changing files in the repository.

To change its text, follow the "Editing an existing work item" section, then update the work item in GitLab and add its comment (see the "Comment" section).

When it has not been started, follow the "Splitting a work item" section before any branch step in this turn. If the user confirms the split, update the part this work item keeps, add its comment (see the "Comment" section), and create each other part as in the "New work item" section.

Get the branch ready only when this turn will change files in the repository, and only after that, using the "Work item on a differently named branch" and "Update branches" sections.

## When a branch is required

Create, check out, or rename a branch only when this turn will change files in the repository. A turn that only creates or updates a GitLab work item stops once the work item is created or updated, including its comment, its links, and any work items from a confirmed split. It does not fetch, create a branch, or check out.

## Commits

When the current work item is known, every new commit message you write mentions `#<n>`. Commits that are moved or cherry-picked keep their messages. Do not put `Closes` in commit messages. If the work item is not known, omit `#<n>`.

Never commit on `main`. If the user asks to commit there, do not commit. Say why, then ask whether to create a new work item or use an existing one. When that produces more than one work item, ask which of them the changes belong to, and use only that one. Get the branch of the work item the changes belong to ready by following the "Update branches" section (this counts as a turn that changes files in the repository) and keep the changes: skip the question from the "Uncommitted changes" section, because the changes belong on that branch. If git refuses because of these files, follow option 2 of the "Uncommitted changes" section. Then commit there.

## Branch name

`<number>-<slug>`. Lowercase the work item title, turn every run of non-letters and non-digits into one hyphen, and strip hyphens from both ends. Example: `Add lightbox.` is `42-add-lightbox`.

## Work item on a differently named branch

When the user chooses an existing work item while the current branch is not `main` and its name gives no work item (see rule 1 in the "Current work item" section): if the current branch's work item (see the "Current work item" section) is already this number, stay on it without asking. Otherwise, first look locally and on `origin` for a branch whose name starts with `<number>-`. If one exists, name it and the current branch and stop. Otherwise, ask whether to:

1. Stay on the current branch and use it for this work item.
2. Rename the branch to `<number>-<slug>`. The wording of this option depends on the branch:
   - Not pushed: "Rename the branch". Rename it locally.
   - Pushed, no merge request: "Rename locally and on the remote". Rename it locally, push the new name with `-u`, then delete the old remote branch.
   - Pushed, with a merge request: "Rename locally and on the remote and create a new merge request". Rename it locally, push the new name with `-u`, open a new merge request (see the "Merge request" section), close the old merge request with a note linking the new one, then delete the old remote branch.

## Uncommitted changes

Whenever uncommitted changes would be affected by checking out a different branch or by updating a branch, name the changed paths and ask the user whether they want to:

1. Stash the changed and new files and continue (Recommended)
2. Keep the changed files and continue
3. Discard the changes and continue
4. Stop

For 1, stash including untracked files, with a message that names the branch the changes came from: `git stash push -u -m "<branch>"`. Then look up the stash you just created and tell the user its exact reference and how to restore it, for example: "Restore with `git stash pop stash@{0}`; it is listed as `<branch>` in `git stash list`." Mention that the number can change when more stashes are added, so the name in `git stash list` is the reliable way to find it.

For 2, if git refuses the checkout or update because of these files, name the conflicting files and ask again, offering only stash, discard, or stop.

For 3, list the changed tracked files and the untracked files in two separate lists and ask for confirmation again. Discard the tracked changes only after the user confirms. Delete the untracked files only if the user also confirms that list.

## Local commits on `main`

Before the steps in the "Update branches" section create a branch from `main` or fast-forwards `main`, fetch and compare local `main` with `origin/main`. If local `main` has commits that `origin/main` does not have, list them (short hash and subject). Then check whether the branch for this work item already exists, locally or on `origin`, and ask the user, wording option 1 to say exactly what will happen:

1. a) Branch does not exist yet: "Move the commit(s) to the new branch `<name>`". Create `<name>` from local `main` and check that it contains the commits.

   b) Branch already exists: first check which of the listed commits `<name>` already contains, for example with `git cherry -v <name> main`. Then:
      - Some are missing: "Cherry-pick the missing commit(s) onto `<name>`", naming the commits that are already there. Check out `<name>` and copy only the missing commits with `git cherry-pick`. On a conflict, run `git cherry-pick --abort`, move nothing, name the conflicting files and stop.
      - All are already there: "Move `main` back; `<name>` already has the commit(s)". Check out `<name>` and cherry-pick nothing.
2. "Leave the commit(s) on `main`". Do not touch local `main` and skip fast-forwarding it. Create the branch from `origin/main` instead.
3. "Stop".

Choosing option 1 also confirms moving `main` back to `origin/main`; do not ask again. Once the commits are on `<name>` and `<name>` is checked out, move `main` back with `git branch -f main origin/main`. Never reset `main` while it is checked out. Report which commits were moved and that `main` now matches `origin/main`.

If `origin/main` also has commits that local `main` does not have, a branch created by option 1 a) sits on an old base. Tell the user. Only if that branch is not on `origin` yet, ask whether to rebase it onto `origin/main` or stay behind `main`. On a rebase conflict, run `git rebase --abort`, name the conflicting files, and keep the old base. This is the only rebase this skill allows.

## Update branches

Do this only when this turn will change files in the repository. Before fast-forwarding `main` or creating a branch from it, follow the instructions in the "Local commits on `main`" section. When a fast-forward of the work-item branch fails because the histories have split, stop and say that branch has diverged. Do not rebase, merge, or force-push to make that update succeed.

If the current branch was kept for this work item (the user chose to stay, or it already belongs to it), that is the branch. Otherwise, look locally and on `origin` for a branch whose name starts with `<number>-`. The same name on both sides is one branch. If one name exists, that is the branch. If two different names match, stop and name them. If none exists, the branch name is `<number>-<slug>` from the work item title. Do not invent a second slug. Do not check out or create it in this step.

If `HEAD` is already that branch, stay. Fetch and fast-forward only that branch. Do not check out `main`. You may pull `main` using `git pull --ff-only` if it is the current branch. When `main` is not the current branch, update it with a fetch refspec and do not check it out.

If `HEAD` is a different branch, tell the user which branch is checked out. After the user says it is okay, and after the question from the "Uncommitted changes" section is resolved, check `HEAD` is still the branch you named, then check out or create: if that branch already exists, check it out; if it does not exist and `HEAD` is `main`, fast-forward `main` and create the branch from it; if it does not exist and `HEAD` is not `main`, ask whether to create it from `main` or from the current branch, and recommend `main`. If they choose `main`, and `HEAD` is still the branch you named, fast-forward `main`, then create the branch from it. If they choose the current branch, and `HEAD` is still the branch you named, create it from that branch. If creation loses a race because the name just appeared, use the existing branch.

On every branch, do not revert paths this agent did not edit, unless the user confirmed Discard in the "Uncommitted changes" section. If a commit would include other paths, do not commit yet. Name those paths and ask the user which to do: commit only the paths this agent edited, leave everything uncommitted, or include the other paths too.

## Merge request

Push or open a merge request only from a branch that is not `main` and whose work item is known (see the "Current work item" section). Otherwise say why and stop.

`Closes #<n>` goes in the merge request description only.

When the user asks to open a merge request:

- None exists: push and open one.
- One exists, including when the create races: push and reply with that merge request. Do not open another.

### Automatically review merge requests

There are two kinds of automatic reviews:

1. **AI Code Review - MR**: review of all pushed commits in the work-item branch compared to `main`.
2. **AI Code Review - CHANGES**: review of the commits newly pushed to the work-item branch, compared to the state before the push.

Both kinds of reviews share the same style:
Read the changes and the surrounding logic those changes can affect. For the code you read: review the code in a way that does not involve manual testing. Then list your findings. Each finding is at most two sentences. If there are none, say no issue was found. Anything hard to verify without further testing goes in a second list, **Potential findings**. Each potential finding ends with the testing it needs, for example `(needs: request graphs under real traffic)`. If the answer is reading code or configuration in the repository, read it first, then list the item as a finding or drop it. Every finding and every potential finding gets a numeric ID so it can be easily identified. Findings and potential findings share one ID sequence per merge request, starting at 1. Before writing the findings, check earlier reviews on the merge request for findings. If a finding or potential finding is already present in an older review, reuse that ID, also when a potential finding is now confirmed; otherwise use the next unused number. Write each item as a bullet with a bold number, for example `- **4:** text`, so GitLab never renumbers it. Do not use `#` in front of the ID, as this represents work item numbers in GitLab.

For any review but the first that is posted on the merge request, also estimate whether previous findings are fixed now. Once a review states a finding as fixed, do not mention it again unless a later commit re-introduces the issue. Exception: a re-review (see below) always ends with a **Previous findings** section that briefly summarizes the state of every earlier finding: still open, fixed, or left unchanged on purpose. Say so if there are none. A finding is fixed only when a commit fixes it, and left unchanged on purpose only when the user decided so; otherwise it is still open.

Before posting any review, write its full text as a draft to a temporary file outside the repository. Read the file back, check its claims against the code, and every finding state against the conversation and the commits. Correct it, say in the chat what you corrected and why, then post the corrected text on the merge request without waiting for the user. A new finding that turns out wrong is left out of the review.

When to post which review as a comment on the merge request:

- Creating a merge request: post an **AI Code Review - MR**.
- Pushing to an existing merge request because the user explicitly asked for the push: post an **AI Code Review - CHANGES**, unless the push only changes documentation, comments, or formatting. Agent instruction files, such as skills and Cursor rules, are not documentation for this purpose. If you skip it, say so in your reply. Pushes the user did not explicitly ask for get no review.
- The user asks to re-review the merge request or to review it again, without further context on how: check whether uncommitted changes or unpushed commits exist. If they do, ask the user whether to commit and push them first, and do so if they say yes. That push gets no **AI Code Review - CHANGES**. Then post only an **AI Code Review - MR**.
