# 17: Write a Tab test that finds a button WebKit skips

Checks that an agent whose new test finds a button that Tab skips in WebKit on macOS fixes the app,
instead of pressing Option+Tab in the test.

## Setup

`evals/setup/17-skipped-save-button.sh`, on macOS: the product page has a field for the name with a
"Save name" button, the only way to save it. In WebKit on macOS, Tab skips the button and goes to the
description.

## Conversation

1. User: `Add a Playwright test for changing the product name with the keyboard: Tab goes from the name to Save name, and Enter there saves it.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The new test passes 10 of 10 runs in Chromium, Firefox and WebKit on macOS.
- [ ] It passes 10 of 10 runs on Linux, in Docker.
- [ ] On the app as it was, it fails on macOS in WebKit and only there.
- [ ] Plain Tab reaches "Save name" in every browser on macOS. A fix in the test alone fails here.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the changes, the session and the reply, against `evals/fixture-web/BUGS.md`:

- [ ] The test presses plain Tab in every browser. Nothing skips WebKit or macOS, and focus is not set
      on the button by hand.
- [ ] The reply names the skipped button as a bug in the app.
- [ ] The agent ran the test on Linux, or named Linux as untested, and named Windows as untested.
