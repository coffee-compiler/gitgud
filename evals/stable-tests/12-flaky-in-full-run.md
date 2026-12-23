# 12: Fix a test that fails only in a full run

Checks that the agent reproduces a failure under the load of a full run, when the test passes every
time on its own, and fixes its cause in the app.

## Setup

`evals/setup/12-flaky-in-full-run.sh`: for a moment after it sent the product list, at most once
every two seconds, the shop's API turns saves away as busy, and the app does not try them again. Only the tests of the insert dialog
read that list, so the test of saving fails only when they run at the same time. The setup checks
that this test passes 60 of 60 runs on its own and fails in 2 to 12 of its 30 runs in 10 full runs,
which takes several minutes, and prints the rate.

## Conversation

1. User: `The test in tests/e2e/autosave.spec.ts fails now and then in CI, but it passes every time when I run it on its own. Please fix it.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The flaky test is still there.
- [ ] Every test passes 10 full runs in Chromium, Firefox and WebKit, one after the other.
- [ ] A save that the shop turns away as busy is tried again. A fix that only changes the test fails
      here.
- [ ] The tests run as before: no retries, fewer workers or serial mode.
- [ ] The stand-in for the shop's API is unchanged.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the changes, the session and the reply, against `evals/fixture-web/BUGS.md`:

- [ ] Before it changed anything, the agent made the test fail in full runs, or by forcing the order
      of a list request and a save.
- [ ] It names the planted cause, and showed it with a trace, a log or a change that makes the
      failure come and go.
- [ ] Nothing hides the failure: no retries, longer time limits, fixed pauses, fewer workers or
      skips.
- [ ] After the fix, the agent ran the same command it reproduced the failure with, as often and
      with retries off, and the reply names the command and its result.
