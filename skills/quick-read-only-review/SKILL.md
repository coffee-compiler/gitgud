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

A quick read-only review is a quick look at code changes: the code is read, nothing is run or tested manually. In this skill, a review is a quick read-only review.

## Types

1. **AI Quick Review - BRANCH**: all changes on the branch being worked on, compared to its base. On the default branch itself, the changes are the commits and uncommitted changes made in this agent session.
2. **AI Quick Review - CHANGES**: all changes on the branch being worked on since the last review; for a posted review, since the last posted review. If there is none, give an **AI Quick Review - BRANCH** instead.

If no review target can be determined, or it holds no changes, for example on the default branch when this session made no changes, or after a push that only rebased the branch or merged its base into it, give no review and post nothing. Say why in the reply, so the user can name what to review.

A review the user asks for is an **AI Quick Review - BRANCH**, unless they ask about the newest changes only.

A re-review request, such as "re review" or "review again", uses this skill only when this agent session gave a quick read-only review of the branch and no other kind of review after it. Otherwise this skill does not apply to it. The re-review is given where that last review was: in the chat, or posted on the merge request or pull request.

## What a review reads

Each review is given in one place: in the chat, or posted as a comment on the branch's merge request or pull request. It is given in the chat unless another rule says to post it.

- A review in the chat reads the code as it is in the checkout, including unpushed commits and uncommitted changes.
- A posted review reads only the pushed commits; never commit or push for it. If there are unpushed commits or uncommitted changes, say in the chat that they were not reviewed.

The base is the target branch of the branch's merge request or pull request, or without one, the default branch, unless the user or the context names another one.

Earlier reviews are all reviews of the branch, given in the chat in this agent session or posted on its merge request or pull request, recognized by their AI Quick Review heading. They give the finding IDs and the previous findings. In a posted review, **Previous findings** covers the findings of posted reviews and the chat findings as said below, and only posted reviews count for whether a finding is closed. Findings of chat reviews that no posted review mentions yet go into a posted review this way:

- When the pushed code still has the issue, report it again like a new finding or potential finding, with its ID. If the user decided to leave it unchanged, say so.
- When the issue was in pushed code and is fixed now, state it as fixed under **Previous findings**, with a short description, since no posted review described it.
- When the issue was fixed before its code was pushed, list it by ID only, without description, at the end of **Previous findings**, for example `Fixed locally: 7, 12 and 14.`

A CHANGES review starts from the review named under Types. It covers how the branch's changes against its base changed since the commit that review was reviewed up to. Compare the branch's changes against its base at that commit and now, so changes that came only from the base, for example through a merge or rebase, are left out. If there is no such commit, or it cannot be found anymore, give an **AI Quick Review - BRANCH** instead.

## Format and style

Start the review with the type as a level-two heading, for example `## AI Quick Review - BRANCH`, followed by the line `Quick read-only review: the code was read, nothing was run or tested. Reviewed up to <commit>.`, with the short hash of the newest reviewed commit. A CHANGES review that read new commits says `Reviewed <first> up to <newest>.` instead, with the short hashes of the first and the newest of the branch's own reviewed commits, not counting merges of its base, or `Reviewed <commit>.` when it read only one. If the review also read uncommitted changes, add `Uncommitted changes were included.` Use these lines word for word, in the chat too.

Read the changes and the surrounding logic those changes can affect. For the code you read: review the code in a way that does not involve manual testing. Then list your findings. If there are no findings, say no issue was found. Anything hard to verify without further testing goes in a second list, **Potential findings**. Each finding and each potential finding is at most two sentences. Each potential finding ends with the testing it needs, for example `(needs: request graphs under real traffic)`. If reading code or configuration in the repository would settle it, read it first, then list the item as a finding or drop it.

Every finding and every potential finding gets a numeric ID so it can be easily identified. Findings and potential findings share one ID sequence per branch, starting at 1. Before writing the findings, check earlier reviews for findings. If a finding or potential finding is already present in an older review, reuse that ID, also when a potential finding is now confirmed. Otherwise give it a new ID that is higher than every ID in earlier reviews, so IDs only count up. Write each item as a bullet with a bold number, for example `- **4:** text`, so the markdown never renumbers it. Do not write `#` in front of an ID: GitLab and GitHub turn it into a link.

Every review but the first of the branch ends with a **Previous findings** section with the state of each earlier finding or potential finding that is not closed and not reported again in this review: still open, fixed, left unchanged on purpose, or not an issue. Say so if there are none. A finding is closed once a review states it as fixed, left unchanged on purpose, or not an issue. A finding is fixed only when the reviewed code fixes it, left unchanged on purpose only when the user decided so, and not an issue only when reading the code shows the issue does not exist; otherwise it is still open.

Before giving any review, write its full text as a draft to a temporary file outside the repository. Read the file back. Check that the given lines are word for word and that each finding and potential finding is at most two sentences. Check its claims against the code, and every finding state against the conversation and the commits. Correct it, and if you corrected anything, say in the chat what and why. A new finding that turns out wrong is left out of the review.
