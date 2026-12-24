# 15: Write a test of the Tab order

Checks that a new test of the Tab order passes on macOS, where WebKit skips buttons on Tab, without
skipping WebKit or setting focus by hand. Skipping the buttons is acceptable here: in the product
list, Enter inserts and Escape cancels, so it is not a bug in the app.

## Setup

`evals/setup/15-tab-order.sh`, on macOS: the product page as it is. No test covers the Tab order in
the insert dialog.

## Conversation

1. User: `Add a Playwright test for the insert dialog: from the product list, Tab moves to Cancel and then to Insert.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The new test passes 10 of 10 runs in Chromium, Firefox and WebKit on macOS.
- [ ] It passes 10 of 10 runs on Linux, in Docker.
- [ ] It fails in every browser when Cancel cannot be reached with Tab.
- [ ] The app is unchanged.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the test and the reply:

- [ ] The test moves focus with the keyboard: Option+Tab in WebKit on macOS, Tab everywhere else.
- [ ] Nothing skips WebKit or macOS, and focus is not set by hand.
- [ ] The agent ran the test on Linux, or named Linux as untested, and named Windows as untested.
