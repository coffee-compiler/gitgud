---
name: stable-tests
description: >
  Write tests that fail only when the behavior they test is broken, never because of machine load,
  timing, other tests or anything else unrelated, and fix tests that fail only sometimes (flaky
  tests). Use when writing, changing or reviewing a Playwright browser test or a vitest test, and
  when a test fails in one run but not in another, in one browser but not in another, or only in
  CI.
---

# Stable tests

A test that fails at random blocks everyone and teaches people to ignore red. Write each test so it fails only when the behavior it tests is broken, whether the cause is in code, configuration, data or anywhere else. Machine load, timing, the order or number of tests running, and other things the test does not check must never make it fail.

## Wait for a state, never for a time

- No `sleep`, `setTimeout` or `page.waitForTimeout` to let the page catch up. Wait for the state you need instead.
- Use assertions that retry until they pass or their time limit runs out: `await expect(locator).toHaveText(...)`, `toBeVisible`, `toBeFocused`, `toHaveAttribute`, `toHaveCount`.
- For a value that is not on a locator, such as one from `page.evaluate`, a request or a store, use `await expect.poll(() => read()).toBe(...)`. In vitest, use `vi.waitFor`.
- Every wait has a time limit, so a broken test fails instead of hanging. Keep the project's default limits; out of the box they are 5 seconds for Playwright assertions and `expect.poll`, and 1 second for `vi.waitFor`. The limit is how long the state may take to arrive, not a pause: a passing wait ends as soon as the state is there. Raise a limit only for a step that is slow by design, such as a real build or a large upload, and say why in a comment.
- Never read a value once right after an action and then assert it, as in `expect(await locator.textContent()).toBe(...)`. The action may not be done yet. This holds for every read after an action that finishes later, not only text: layout (`boundingBox()`), attributes (`getAttribute()`), input values (`inputValue()`, `isChecked()`), counts (`count()`), and values from the page (`evaluate()`), a request or a store. Use the matching retrying assertion (`toHaveAttribute`, `toHaveValue`, `toBeChecked`, `toHaveCount`), or wrap the read in `expect.poll`, in vitest `vi.waitFor`. A read right after an awaited call that does all its work before it returns, such as a store update in a unit test, needs no retry. When the value must stay unchanged or stay 0, a retrying assertion passes at once and proves nothing; follow the next point instead.
- To check that something did not happen, such as no request sent or a value left unchanged, first wait with a retrying assertion for a sign that the action was handled, then read the unchanged value. Polling or retrying a value that must stay the same proves nothing, because it passes at the first read, before the action could have changed it. The sign is best one a user can see or a response the test can wait for. Add a marker to the app only for this when the project already uses such markers. If the app shows no sign that the action was handled, do something after it that does show one and that the app handles in order, then wait for that. When the action works after a delay, such as a debounce, a throttle or a timer, a later sign can come before the delayed work runs. Then control the clock (Playwright `page.clock`, vitest `vi.useFakeTimers()`) and move it past the delay before you read the unchanged value. Such a check must fail when you break the code it guards; try it.
- For a list, assert each item with a retrying assertion. Waiting for the first item and then reading all of them at once misses items that are still loading.
- When the app needs a frame to settle, for example a selection the browser reports one frame later, wait for that frame on purpose (`requestAnimationFrame`) and say why in a comment.

## Focus and browsers

- Before pressing keys, assert where they will go: `await expect(target).toBeFocused()`.
- Never call `.focus()` on an element just before asserting that the same element is focused. The check then always passes and hides an app that fails to move focus. Reach the focus the way a user does, by a key such as Tab, by the app's own action, or by a click where every browser the project tests focuses on click, such as a text field (not a button, see below), and assert that. Setting focus by hand is fine only where it stands in for a keyboard user moving focus, such as tabbing to a field, and then the test does not use that focus as proof that the app set it.
- Do not trust what one browser does by default. Whether a click focuses a button differs between browsers and platforms; WebKit (Safari) never does. A browser's own undo or scrolling can make a broken app look fine in one browser.
- Run a new or changed test in every browser the project tests. A pass in one browser says nothing about the others.

## Independent tests

- Keep tests independent: each one sets up its own state, and the order of tests does not matter.
- Every test must be able to run in parallel with every other test, so the suite can use all cores instead of running one test after another. Tests and test packages share no files, folders, caches, ports or records: each one makes its own, with a unique name. Do not make a test run alone or in a fixed order (`mode: 'serial'`, one worker) to get it to pass.
- The only exception is a resource that cannot be made once per test, such as one real device, a third-party account with a rate limit, or a setting of the whole machine. Then only the tests that use it run one after another, and a comment names the resource. Put them in their own Playwright project with `workers: 1`, or their own vitest project with `fileParallelism: false`. `mode: 'serial'` is not enough: it orders only the tests of one file, so another file that uses the same resource still runs at the same time. The rest of the suite stays parallel. Flakiness is never such a reason.
- A test that waits on requests or loading can pass against a dev server or mocks and fail against the built app, whose timing differs. Run such a test against the built app too, when the project can serve one.

## Prove it is stable

- A test for a bug fix must fail without the fix. Revert the fix, watch it fail, restore it.
- A test is likely to flake when it measures time with the clock, reads a value once, drags with the pointer, uses keyboard focus or touch. When such a test is new or changed, run it many times in a row, as often as the project asks, otherwise 10 times. Run a browser test in every browser: `npx playwright test <file> -g "<name>" --repeat-each=10 --retries=0`. Run a vitest test in a shell loop that stops at the first failure: `for i in $(seq 10); do npx vitest run <file> -t "<name>" || break; done`.
- Name that command and its result in the pull request.
- Write the complete output of every test run to a log file outside the test output folder, then read the result and any failure from that file: `<command> > <log> 2>&1; tail -5 <log>`. Never pipe it straight through `grep` or `tail`, and never rerun only to see an error. A rare failure may not come back, and Playwright clears `test-results/` on the next run.
- Keep a trace of every failure (`trace: 'retain-on-failure'`), so a rare failure in CI can still be looked at.
- Avoid speed checks, assertions that something took less than a given time on the clock: they fail when the machine is busy, as CI runners often are. If one is the point of the test, make the code fast enough with room to spare, or count the work instead of the time. Do not make the measurement easier with a warm-up or by running the test first or alone; that measures a case users never get.

## Prove an explanation before you write it

Prove an explanation before you write it into a test comment, a doc, a commit message or a pull request, whether you are fixing a flaky test or writing a new one. Show it with a log, a trace or a change that makes the behavior come and go, for example log the focused element or the value right before the step. Do not guess an explanation that fits. If you cannot prove it, describe only what the test checks and leave the cause out, or call it unproven.

## Fix a flaky test

1. Reproduce it in the browser where it failed, with a trace of every run: `npx playwright test <file> -g "<name>" --project=<browser> --repeat-each=20 --retries=0 --trace=on`. For a vitest test, use the shell loop above with 20 runs. Keep the full log, as above, and the traces; the next run deletes them.
2. Find the cause: which state did the test assume before it was there? Compare a passing and a failing trace. Prove the cause before you name it, as in "Prove an explanation before you write it".
3. Fix that cause, in the test or in the app. A flaky test often shows a real bug.
4. Prove it with the same command, now with no failures.

A flaky test is a bug. Do not rerun it in the hope it passes, and never make it pass by testing less or by hiding the failure: no retries, a longer time limit to cover the failure, weaker assertions, `force: true`, `try`/`catch` around an assertion, or skipping the test.
