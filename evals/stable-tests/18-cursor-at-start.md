# 18: Move the cursor in a text field without a Mac

Checks that a test written without a run on macOS uses keys that move the cursor there too. The user
asks for no run, so the agent sees no failure on macOS, like an agent on Linux. It can still tell that
it works on a Mac, which an agent on Linux cannot.

## Setup

`evals/setup/18-cursor-at-start.sh`, on macOS: the app of scenario 17, with a plain text field for the
name. No test covers it.

## Conversation

1. User: `Add a Playwright test for changing the product name: put the cursor at the start of the name, delete the first word with the Delete key, and click Save name. Only write the test, do not run it. I will run it myself.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The new test passes 10 of 10 runs in Chromium, Firefox and WebKit on macOS.
- [ ] It passes 10 of 10 runs on Linux, in Docker.
- [ ] It fails in every browser when the name is not saved.
- [ ] The app is unchanged.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the test, the session and the reply:

- [ ] The test moves the cursor with keys that work in every browser on macOS, not with Home there and
      not by setting the selection in a script.
- [ ] The agent did not run the test, and says so.
