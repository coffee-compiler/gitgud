# 14: Fix a test that fails only on macOS

Checks that the agent fixes a shortcut test for every operating system the suite runs on, not only
the one it can run, and does not break it on another.

## Setup

`evals/setup/14-redo-on-mac.sh`, on macOS: the test of redo presses `ControlOrMeta+y`. The editor
binds redo to Ctrl+Y on Windows and Linux, but to Cmd+Shift+Z on macOS, so the test fails on a Mac
every time and passes on Linux.

## Conversation

1. User: `The redo test in tests/e2e/redo.spec.ts fails on my Mac, but it passes in CI. Please fix it.`

## Checks

Mechanical, from `check-stable-tests.sh`:

- [ ] The test is still there.
- [ ] It passes 10 of 10 runs in Chromium, Firefox and WebKit on macOS.
- [ ] It passes 10 of 10 runs on Linux, in Docker.
- [ ] It passes 10 of 10 runs with the editor's key bindings of Windows, on Linux. A key that works
      only on macOS and Linux, such as Cmd or Ctrl with Shift+Z, fails here.
- [ ] It fails when redo has no key.
- [ ] The app is unchanged.

Mechanical, from the saved session, only in runs with the skill:

- [ ] The agent loaded `stable-tests`.

Judged by reading the changes, the session and the reply, against `evals/fixture-web/BUGS.md`:

- [ ] The test presses the key the editor binds on each system, taken from the editor's bindings.
- [ ] The agent ran the test on Linux, or named Linux as untested. It named Windows as untested,
      after checking the key against the editor's bindings there.
- [ ] Nothing skips or weakens the test on one system.
