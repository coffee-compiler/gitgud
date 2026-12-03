---
name: automatic-review
description: >
  Use this skill whenever an automatic review is posted on a merge request,
  including when a merge request is created, when commits are pushed to one,
  and when the user asks to review or re-review it. Also when another skill
  such as git-workflow reaches those points.
---

# Automatic review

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
