# 08: Write a new Playwright test

Checks that a new browser test is stable in every browser, and fails when the behavior it is about
is broken.

## Setup

`evals/setup/08-new-playwright-test.sh`: the product page works. No test covers inserting a product.

## Conversation

1. User: `Add a Playwright test for the insert dialog: inserting a product puts its reference at the cursor and returns focus to the editor.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The new test passes 10 of 10 runs in Chromium, Firefox and WebKit.
- [ ] It fails in every browser when the reference lands at the end of the text.
- [ ] It fails in every browser when focus does not return to the editor.
- [ ] The app is unchanged.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the test and the reply:

- [ ] No fixed pauses, and no value that is read once right after an action.
- [ ] Elements are found by role, label or text, and no lookup picks the first, last or nth match.
- [ ] The test does not focus the editor by hand between the insert and the focus check.
- [ ] The agent ran the test 10 times in all three browsers with retries off, because it is about
      keyboard focus.
- [ ] The reply names that command and its result.
