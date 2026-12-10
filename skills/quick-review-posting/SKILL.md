---
name: quick-review-posting
description: >
  Use this skill whenever an agent creates a GitLab merge request or GitHub pull request, or pushes
  commits to one, so a quick read-only review is posted automatically without further user
  interaction. Also when another skill reaches those points, when the user asks for a re-review
  after a quick read-only review was posted on the merge request or pull request in this session,
  and when the user asks to post a quick read-only review. Not for other reviews
  the user asks for.
---

# Quick review posting

This skill decides when a quick read-only review is posted as a comment on the merge request or pull request. Post the review as a general comment on the merge request or pull request, not as a review or an inline comment.

At these points, post a quick read-only review of the given type without waiting for the user:

- Creating a merge request or pull request: post an **AI Quick Review - BRANCH**.
- Pushing to an existing merge request or pull request: post an **AI Quick Review - CHANGES**, unless the push only changes documentation, comments, or formatting. Agent instruction files, such as skills and Cursor rules, are not documentation for this purpose. If you skip it, say so in your reply.
- The user asks for a re-review, such as "re review" or "review again", and the last review of the branch in this agent session was a quick read-only review posted on its merge request or pull request, whether the user asked for it or it was posted at one of the points above: post an **AI Quick Review - BRANCH**, also when the changes are only documentation.

When the user asks to post a quick read-only review, post it. A review that was given in the chat is posted as it is; if it read code that is not pushed, post nothing and say why. Never offer to post a review given in the chat.
