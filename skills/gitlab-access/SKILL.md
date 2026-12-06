---
name: gitlab-access
description: >
  What to do when GitLab cannot be reached. Use when a step needs GitLab and the GitLab tools are
  missing, or the session or a GitLab call says the GitLab server needs authentication.
  Do not use when the current project folder does not contain a git repository that is pushed to GitLab.
---

# GitLab access

When the GitLab tools are missing, or the session or a GitLab call says the GitLab server needs authentication, nothing can be read from or written to GitLab. Do not use other ways to reach GitLab, and do not guess work item numbers. Tell the user that GitLab is not authorized and how to fix it:

1. Open the MCP server settings of the agent they use and authenticate or reconnect the GitLab server. Name the command or settings page for that agent if you know it.
2. Finish the login in the browser.
3. Tools that were unavailable when the session started may only appear after reconnecting in that session or starting a new one.

Then say what you would have done in GitLab, so the user can retry or do it by hand. For a new work item, give everything creating it would add, ready to paste.

While GitLab is unavailable, if the current branch is `main` or its work item is not known, change files in the repository only if the user chooses to continue without a work item. On `main`, that choice allows changing files but never committing.
