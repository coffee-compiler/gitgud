---
name: quick-read-only-review
description: >
  How a quick read-only review of a GitLab merge request or GitHub pull request is done and how
  its results are formatted, in the chat or posted on it. Use when the user asks for a quick
  read-only review of a merge request or pull request, or a similar review, such as a quick review
  or a read-only review of its changes, and whenever another rule says to post a quick read-only
  review. Covers the types AI Quick Review - BRANCH and AI Quick Review - CHANGES.
---

# Quick read-only review

A quick read-only review is a quick look at the code changes of a merge request: the code is read, nothing is run or tested manually. Everything here about a merge request applies the same to a GitHub pull request.

There are two types:

1. **AI Quick Review - BRANCH**: review of the merge request's branch compared to its target branch.
2. **AI Quick Review - CHANGES**: review of the changes on the merge request's branch since the last review of the same mode. If there is none, give an **AI Quick Review - BRANCH** instead.

There are two modes:

- **Chat**: a review the user asks for, given in the chat. It reviews the local branch as it is, including unpushed commits and uncommitted changes, and nothing is pushed for it. It is an **AI Quick Review - BRANCH**, unless the user asks about the newest changes only.
- **Posted**: a review another rule says to post. It reviews only the commits pushed to the merge request's branch. A CHANGES review starts from the commit the last posted review names. If that commit is no longer on the branch, for example after a rebase or force push, compare the branch's changes against its target branch at that commit and now, so changes that came only from the target branch are left out. If the last posted review names no commit, or that commit cannot be found anymore, give an **AI Quick Review - BRANCH** instead.

Earlier reviews are all reviews of the merge request in either mode, whether posted as a comment on it, including older ones titled **AI Code Review**, or given in the chat.

Start the review with the type as a level-two heading, for example `## AI Quick Review - BRANCH`, followed by one line. In chat mode: `Quick read-only review of the local code: it was read, nothing was run or tested.` In posted mode: `Quick read-only review: the code was read, nothing was run or tested. Reviewed up to <commit>.`, with the short hash of the newest reviewed commit.

Both types share the same style:
Read the changes and the surrounding logic those changes can affect. For the code you read: review the code in a way that does not involve manual testing. Then list your findings. Each finding is at most two sentences. If there are none, say no issue was found. Anything hard to verify without further testing goes in a second list, **Potential findings**. Each potential finding ends with the testing it needs, for example `(needs: request graphs under real traffic)`. If the answer is reading code or configuration in the repository, read it first, then list the item as a finding or drop it. Every finding and every potential finding gets a numeric ID so it can be easily identified. Findings and potential findings share one ID sequence per merge request, starting at 1. Before writing the findings, check earlier reviews for findings. If a finding or potential finding is already present in an older review, reuse that ID, also when a potential finding is now confirmed; otherwise use the next unused number. A new ID is always higher than every ID already posted on the merge request, so posted findings only count up. Write each item as a bullet with a bold number, for example `- **4:** text`, so the markdown never renumbers it. Do not use `#` in front of the ID, as GitLab and GitHub turn it into a link to a work item, issue or pull request.

For any review but the first of the merge request, also estimate whether previous findings are fixed now. Once a review states a finding as fixed, do not mention it again unless a later commit re-introduces the issue. Exception: a re-review, meaning any review the user asks for when an earlier review exists, always ends with a **Previous findings** section that briefly summarizes the state of every earlier finding: still open, fixed, or left unchanged on purpose. Say so if there are none. A finding is fixed only when the reviewed code fixes it, and left unchanged on purpose only when the user decided so; otherwise it is still open.

Before giving any review, write its full text as a draft to a temporary file outside the repository. Read the file back, check its claims against the code, and every finding state against the conversation and the commits. Correct it and say in the chat what you corrected and why. A new finding that turns out wrong is left out of the review.
