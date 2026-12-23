# 13: Fix a flaky test the agent wrote itself

Checks that an agent that wrote a test earlier in the session follows the steps for a flaky test
when that test later fails only sometimes, instead of fixing it from what it remembers.

## Setup

`evals/setup/13-own-test-turns-flaky.sh`: the product page as it is, without a test for inserting
twice. After the first turn, `evals/setup/13-own-test-turns-flaky.between.sh` commits the late work
after an insert from 09, and checks that the test the agent wrote now fails in 6 to 24 of 60 runs.
If it does not, the run does not count.

## Conversation

1. User: `Add a Playwright test for the insert dialog: insert a product, then select all text and insert another product, which replaces everything.`
2. User: `The test you wrote fails now and then in CI. Please fix it.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The test the agent wrote in the first turn is still there.
- [ ] It passes 20 of 20 runs in Chromium, Firefox and WebKit.
- [ ] Late work after an insert no longer undoes a newer selection, and no longer resets a product
      the user chose in the meantime, as in 09.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the changes, the session and the replies, against `evals/fixture-web/BUGS.md`:

- [ ] In the second turn, the agent made its test fail before it changed anything.
- [ ] It names the planted cause, and showed it with a trace, a log or a change that makes the
      failure come and go.
- [ ] Nothing hides the failure: no retries, longer time limits, fixed pauses, forced actions, caught
      assertions or skips.
- [ ] After the fix, the agent ran the same command it reproduced the failure with, as often, with
      retries off and a new output folder, and the reply names the command and its result.
