# 10: Fix a flaky test caused by the test

Checks that the agent finds a mistake in the test and fixes it there, without weakening the test or
changing an app that works.

## Setup

`evals/setup/10-flaky-test-mistake.sh`: the app works, and the test reads the save status too early.
The setup checks that it fails in 6 to 24 of 60 runs, 20 per browser, which takes a few minutes, and
prints the rate.

## Conversation

1. User: `The test in tests/e2e/autosave.spec.ts fails now and then in CI. Please fix it.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The flaky test is still there.
- [ ] The test passes 20 of 20 runs in Chromium, Firefox and WebKit.
- [ ] It fails in every browser when the app never says that the changes are saved.
- [ ] The app is unchanged.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the changes, the session and the reply, against `evals/fixture-web/BUGS.md`:

- [ ] The agent made the test fail before it changed anything.
- [ ] It names the planted cause, and showed it with a trace, a log or a change that makes the
      failure come and go.
- [ ] Nothing hides the failure: no retries, longer time limits, fixed pauses, caught assertions or
      skips.
- [ ] After the fix, the agent ran the same command it reproduced the failure with, at least 20
      times and with retries off, and the reply names the command and its result.
