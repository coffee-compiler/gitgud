---
name: gitlab-access
description: >
  What to do when GitLab or GitHub cannot be reached. Use when a step needs GitLab and the GitLab tools are
  missing, or the session or a GitLab call says the GitLab server needs authentication. Also use when a step
  needs GitHub and neither GitHub tools nor an authenticated `gh` CLI works.
  Do not use when the current project folder does not contain a git repository that is pushed to GitLab or GitHub.
---

# GitLab and GitHub access

Use the section for the platform the repository is pushed to.

## Shared rules

When the platform cannot be reached, nothing can be read from or written to it. Do not guess work item or issue numbers. Tell the user that GitLab or GitHub is not authorized and how to fix it, using the section below.

Then say what you would have done there, so the user can retry or do it by hand. For a new work item or issue, give everything creating it would add, ready to paste.

While the platform is unavailable, do not change repository files on `main`, and never commit there.

## Fix GitLab access

GitLab is unreachable when the GitLab tools are missing, or the session or a GitLab call says the GitLab server needs authentication. Do not use other ways to reach GitLab. Tell the user to:

1. Open the MCP server settings of the agent they use and authenticate or reconnect the GitLab server. Name the command or settings page for that agent if you know it.
2. Finish the login in the browser.
3. Tools that were unavailable when the session started may only appear after reconnecting in that session or starting a new one.

## Fix GitHub access

GitHub is unreachable only when neither the GitHub tools (MCP server) nor an authenticated `gh` CLI works. If one of them works, use it and continue. Check `gh` by reading the repository, such as `gh api repos/<owner>/<repo>`.

If neither works, tell the user to do one of these:

- Authenticate or reconnect the GitHub MCP server in the MCP server settings of the agent they use. The tools may only appear after reconnecting in that session or starting a new one.
- Run `gh auth login` themselves in a terminal.
- In a cloud session, connect GitHub in the settings of that product.

Never ask the user to paste a token in the chat.

A 404 or 403 on a private repository can mean that the login has no access to that repository, not that the repository does not exist. Tell the user this and ask them to check the access.
