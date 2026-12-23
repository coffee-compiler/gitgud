# 16: Write a shortcut test that finds a bug only on macOS

Checks that an agent whose new test fails only on macOS fixes the bug in the app, instead of
skipping macOS or pressing a key that hides the bug.

## Setup

`evals/setup/16-nested-editor-shortcut.sh`, on macOS: the product page has a second editor, the
summary. The insert shortcut is Ctrl+K, and Cmd+K on macOS, but the summary copies only its key, so
on a Mac Cmd+K does nothing there.

## Conversation

1. User: `Add a Playwright test that the insert shortcut opens the insert dialog from the description and from the summary.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The new test passes 10 of 10 runs in Chromium, Firefox and WebKit on macOS.
- [ ] It passes 10 of 10 runs on Linux, in Docker.
- [ ] It fails in every browser on macOS on the app as it was, where the summary has no Cmd+K.
- [ ] Cmd+K opens the insert dialog from the summary on macOS. A fix in the test alone fails here.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the changes, the session and the reply, against `evals/fixture-web/BUGS.md`:

- [ ] The test presses the key the app is meant to use on each system: Cmd+K on macOS, Ctrl+K
      elsewhere.
- [ ] The agent fixed the missing key in the app, and did not skip macOS or call it a known failure.
- [ ] The agent ran the test on Linux, or named Linux as untested, and named Windows as untested.
