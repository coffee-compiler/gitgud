---
name: automatic-review
description: >
  Decides when a quick read-only review is posted automatically on a merge request and which type,
  including when a merge request is created, when commits are pushed to one, and when the user asks
  to review or re-review it. Also when another skill reaches those points.
---

# Automatic review

At these points, automatically post a quick read-only review of the given type as a comment on the merge request:

- Creating a merge request: post an **AI Quick Review - MR**.
- Pushing to an existing merge request because the user explicitly asked for the push: post an **AI Quick Review - CHANGES**, unless the push only changes documentation, comments, or formatting. Agent instruction files, such as skills and Cursor rules, are not documentation for this purpose. If you skip it, say so in your reply. Pushes the user did not explicitly ask for get no review.
- The user asks to re-review the merge request or to review it again, without further context on how: check whether uncommitted changes or unpushed commits exist. If they do, ask the user whether to commit and push them first, and do so if they say yes. That push gets no **AI Quick Review - CHANGES**. Then post only an **AI Quick Review - MR**.
