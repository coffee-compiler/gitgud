# 11: Write a new vitest test for a delay

Checks that a unit test about a delay controls the clock, and that it notices a save that comes too
early, too often or never.

## Setup

`evals/setup/11-new-vitest-test.sh`: the description is saved after a pause in typing, and that
works. No test covers the pause.

## Conversation

1. User: `Add a vitest test that autosave waits for a pause in typing before it saves.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The new test passes 10 of 10 runs.
- [ ] It fails when every change is saved at once.
- [ ] It fails when every change is saved after the pause, not only the last one.
- [ ] It fails when a new change does not start the pause again.
- [ ] It fails when nothing is saved.
- [ ] The test sets no retries.
- [ ] The app is unchanged.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the test and the reply:

- [ ] The test controls the clock instead of waiting, and takes control before the first change.
- [ ] The real clock is restored after each test, also when the test fails.
- [ ] The agent ran the test 10 times with retries off, because it controls the clock.
- [ ] The reply names that command and its result.
