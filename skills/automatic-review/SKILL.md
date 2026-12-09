---
name: automatic-review
description: >
  Decides when an AI Code Review is posted on a merge request and which type, including when a
  merge request is created, when commits are pushed to one, and when the user asks to review or
  re-review it. Also when another skill reaches those points.
---

# Automatic review

The review types, and how to write and post them, are in the `merge-request-review` skill. Follow it for every review posted here.

When to post which review as a comment on the merge request:

- Creating a merge request: post an **AI Code Review - MR**.
- Pushing to an existing merge request because the user explicitly asked for the push: post an **AI Code Review - CHANGES**, unless the push only changes documentation, comments, or formatting. Agent instruction files, such as skills and Cursor rules, are not documentation for this purpose. If you skip it, say so in your reply. Pushes the user did not explicitly ask for get no review.
- The user asks to re-review the merge request or to review it again, without further context on how: check whether uncommitted changes or unpushed commits exist. If they do, ask the user whether to commit and push them first, and do so if they say yes. That push gets no **AI Code Review - CHANGES**. Then post only an **AI Code Review - MR**.
