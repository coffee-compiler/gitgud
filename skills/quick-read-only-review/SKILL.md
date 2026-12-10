---
name: quick-read-only-review
description: >
  How a quick read-only review of code changes is done and how its results are formatted, whether
  the changes are local or pushed to GitHub or GitLab, and whether or not a merge request or pull
  request exists. Use when the user asks for a quick read-only review, a quick review or a
  read-only review of the changes; when the user asks for a re-review, such as "re review" or
  "review again", and the last review of the branch in this session was a quick read-only review;
  and whenever another rule says to post a quick read-only review. Covers the types AI Quick
  Review - BRANCH and AI Quick Review - CHANGES.
---

# Quick read-only review

A quick read-only review is a quick look at code changes: the code is read, nothing is run or tested manually.

## Types

1. **AI Quick Review - BRANCH**: all changes on the branch being worked on, compared to its base. On the default branch itself, the changes are the commits and uncommitted changes made in this agent session.
2. **AI Quick Review - CHANGES**: all changes on the branch being worked on since the last review. If there is no earlier review, give an **AI Quick Review - BRANCH** instead.

If no review target can be determined, for example on the default branch when this session made no changes, give no review and post nothing. Say in the reply what is missing, so the user can name what to review.

A review the user asks for is an **AI Quick Review - BRANCH**, unless they ask about the newest changes only.

A re-review request, such as "re review" or "review again", uses this skill only when the last review of the branch in this agent session was a quick read-only review. Otherwise this skill does not apply to it. The re-review is given where that last review was: in the chat, or posted on the merge request or pull request as the quick-review-posting skill says.

## Modes

Each review is given in one place: in the chat, or posted as a comment on the branch's merge request or pull request. It is given in the chat unless another rule says to post it. Never commit or push for a review.

The mode decides what the review reads. In both modes, the base is the target branch of the branch's merge request or pull request, or without one, the default branch, unless the user or the context names another one.

Earlier reviews are all reviews of the branch, given in the chat in this agent session or posted as a comment on its merge request or pull request. In both modes they give the finding IDs and the previous findings.

- **Pushed**: the branch being worked on is pushed to GitHub or GitLab, and commits were pushed since the last earlier review of the branch, or there is none. A posted review always uses this mode.
  - The review reads only the pushed commits.
  - If there are unpushed commits or uncommitted changes, they are not reviewed. Say so in the chat, and that they can be reviewed separately if the user asks.
  - Findings from earlier local reviews:
    - When the pushed code still has the issue, explain the finding in this review like any other, with its ID.
    - When its issue was fixed before the code was pushed, name it only by its ID, in a **Local findings** section before **Previous findings**, for example `Findings with ID 7, 12 and 14 were fixed locally and omitted from this review.` Do not mention it anywhere else in the review.
    - When the code it is about is not pushed yet, leave it out. It counts again once that code is pushed.
  - A CHANGES review starts from the commit named as reviewed up to by the last earlier review that names one. If that commit is no longer on the branch, for example after a rebase or force push, compare the branch's changes against its base at that commit and now, so changes that came only from the base are left out. If no earlier review names such a commit, or it cannot be found anymore, give an **AI Quick Review - BRANCH** instead.
  - The line under the heading is `Quick read-only review: the code was read, nothing was run or tested. Reviewed up to <commit>.`, with the short hash of the newest reviewed commit.
- **Local**: the branch being worked on is not pushed, the repository has no remote on GitHub or GitLab, or no commits were pushed since the last earlier review of the branch. A local review is always given in the chat.
  - The review reads the code as it is, including unpushed commits and uncommitted changes. When the user asks for a review of only the local changes, it reads only the unpushed commits and uncommitted changes, compared to the pushed branch instead of the base.
  - The line under the heading is `Quick read-only review of the local code: it was read, nothing was run or tested.`

## Format and style

Start the review with the type as a level-two heading, for example `## AI Quick Review - BRANCH`, followed by the line of its mode.

Read the changes and the surrounding logic those changes can affect. For the code you read: review the code in a way that does not involve manual testing. Then list your findings. Each finding is at most two sentences. If there are none, say no issue was found. Anything hard to verify without further testing goes in a second list, **Potential findings**. Each potential finding ends with the testing it needs, for example `(needs: request graphs under real traffic)`. If the answer is reading code or configuration in the repository, read it first, then list the item as a finding or drop it.

Every finding and every potential finding gets a numeric ID so it can be easily identified. Findings and potential findings share one ID sequence per branch, starting at 1. Before writing the findings, check earlier reviews for findings. If a finding or potential finding is already present in an older review, reuse that ID, also when a potential finding is now confirmed. Otherwise give it a new ID that is higher than every ID in earlier reviews, so IDs only count up. This holds in both modes, and whether or not the branch has a merge request or pull request. Write each item as a bullet with a bold number, for example `- **4:** text`, so the markdown never renumbers it. Do not use `#` in front of the ID, as GitLab and GitHub turn it into a link to a work item, issue or pull request.

For any review but the first of the branch, also estimate whether previous findings are fixed now. Once a review states a finding as fixed, do not mention it again unless a later change re-introduces the issue. Exception: a re-review, meaning any review the user asks for when an earlier review exists, always ends with a **Previous findings** section that briefly summarizes the state of every earlier finding: still open, fixed, or left unchanged on purpose. Say so if there are none. A finding is fixed only when the reviewed code fixes it, and left unchanged on purpose only when the user decided so; otherwise it is still open.

Before giving any review, write its full text as a draft to a temporary file outside the repository. Read the file back, check its claims against the code, and every finding state against the conversation and the commits. Correct it and say in the chat what you corrected and why. A new finding that turns out wrong is left out of the review.
