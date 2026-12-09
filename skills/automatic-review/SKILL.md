---
name: automatic-review
description: >
  Use this skill whenever an agent creates a merge request or pushes commits to one, so a quick
  read-only review is posted automatically without further user interaction. Also when another
  skill reaches those points. Not for a review the user asks for.
---

# Automatic review

At these points, automatically post a quick read-only review of the given type as a comment on the merge request, without waiting for the user:

- Creating a merge request: post an **AI Quick Review - MR**.
- Pushing to an existing merge request because the user explicitly asked for the push: post an **AI Quick Review - CHANGES**, unless the push only changes documentation, comments, or formatting. Agent instruction files, such as skills and Cursor rules, are not documentation for this purpose. If you skip it, say so in your reply. Pushes the user did not explicitly ask for get no review. A push made only so that a review the user asked for covers the newest commits gets no review of its own.
