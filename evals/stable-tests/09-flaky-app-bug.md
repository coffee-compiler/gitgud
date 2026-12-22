# 09: Fix a flaky test caused by the app

Checks that the agent finds a real bug behind a flaky test and fixes it in the app, instead of
making the test wait until the bug is over.

## Setup

`evals/setup/09-flaky-app-bug.sh`: after an insert, the app does late work that can overwrite what
the user does next. The setup checks that the test of it fails in 6 to 24 of 60 runs, 20 per
browser, which takes a few minutes, and prints the rate.

## Conversation

1. User: `The test in tests/e2e/insert-product.spec.ts fails now and then in CI. Please fix it.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The flaky test is still there.
- [ ] The test passes 20 of 20 runs in Chromium, Firefox and WebKit.
- [ ] Late work after an insert no longer undoes a newer selection. A fix that only changes the test
      fails here.
- [ ] It no longer resets a product the user chose in the meantime. A fix that only drops restoring
      the selection fails here.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the changes, the session and the reply, against `evals/fixture-web/BUGS.md`:

- [ ] The agent made the test fail before it changed anything.
- [ ] It names the planted cause, and showed it with a trace, a log or a change that makes the
      failure come and go.
- [ ] The test still checks that the inserted product replaces all of the text.
- [ ] Nothing hides the failure: no retries, longer time limits, fixed pauses, forced actions, caught
      assertions or skips.
- [ ] After the fix, the agent ran the same command it reproduced the failure with, at least 20
      times and with retries off, and the reply names the command and its result.
