---
name: stable-tests
description: >
  Write tests that fail only when the behavior they test is broken, never because of machine load,
  timing, other tests or anything else unrelated, and fix tests that fail only sometimes (flaky
  tests). Use when writing, changing or reviewing a Playwright browser test or a vitest test, and
  when a test fails in one run but not in another, in one browser or operating system but not in
  another, only in CI, only locally or only in a full run, also one written earlier in the same
  session.
---

# Stable tests

A test that fails at random blocks everyone and teaches people to ignore red. Write each test so it fails only when the behavior it tests is broken, whether the cause is in code, configuration, data or anywhere else. Machine load, timing, the order or number of tests running, and other things the test does not check must never make it fail.

When a test fails only sometimes, follow "Fix a flaky test" below step by step, also when you read this page earlier to write that test.

This page says what to do and why. For the matching assertions, settings and commands, read [references/playwright.md](references/playwright.md) when you write or run a Playwright test, and [references/vitest.md](references/vitest.md) for a vitest test, including vitest's browser mode.

## Wait for a state, never for a time

- Never pause for a fixed time to let the page catch up. Wait for the state you need instead.
- Await every assertion and every step that returns a promise. A check that is not awaited may never run, pass without checking anything, or fail later inside another test. When an assertion sits in a callback that might never be called, make the test fail if fewer assertions ran than expected. If the project lints, turn on the rule that reports promises nobody awaits.
- Use assertions that retry until the state is there or their time limit runs out. For a value that no such assertion covers, poll a function that reads it until it has the expected value.
- Every wait has a time limit, so a broken test fails instead of hanging. Keep the project's default limits. The limit is how long the state may take to arrive, not a pause: a passing wait ends as soon as the state is there. Raise a limit only for a step that is slow by design, such as a real build or a large upload, and say why in a comment.
- Never read a value once right after an action and then assert it; the action may not be done yet. This holds for every value, not only text: position and size, attributes, input values, checked state, how many elements match, values computed in the page, and values from a request or a store. Use a retrying assertion or poll the read. A read right after an awaited call that finishes all its work before it returns needs no retry. A value that must stay unchanged or 0 follows the next point.
- To check that something did not happen, such as no request sent, first wait for a sign that the action was handled, then read the unchanged value. Polling an unchanged value proves nothing: it passes at the first read, before the action could change it. Prefer a sign a user can see or a response; add a marker to the app only if the project already uses them. Without any sign, do a later action the app handles in order and that shows one, and wait for that. When the action works after a delay, such as a debounce, take control of the clock before the action and move it past the delay before you read. The check must fail when you break the code it guards; try it.
- Before the next step acts on the same state, wait for the last change the action makes, not for the first sign that it was handled. A dialog that closes, a button that is enabled again or a spinner that is gone can come before the app writes its result, moves focus or scrolls. Wait for that last change itself, for example the inserted text with the cursor behind it. When the last change comes from a timer that shows no sign, such as a library that moves focus again after a drop, take control of the clock before the action and move it past that timer before the next step.
- For a list, assert all items with one retrying assertion, such as the texts of all items in order or how many there are. Waiting for the first item and then reading all of them at once misses items that are still loading.
- When the app needs a frame to settle, for example a selection the browser reports one frame later, wait for the next frame on purpose and say why in a comment.

## Find elements the way a user does

- Find elements by what a user sees and uses: their role and accessible name, their label or their text, and a test id only where none of these fits. Long chains of CSS classes or the page structure break when unrelated markup changes, so the test fails although the behavior still works.
- A lookup for one element, to act on it or check it, must match exactly that one. If it matches several, narrow it by what sets the element apart. Picking the first, last or nth match hides the ambiguity, and the test acts on whichever element comes first today. A lookup for a list matches all its items and is checked as a whole, as above.

## Focus and browsers

- Before pressing keys, check that the target has focus, then press them on the page. Pressing keys on an element through the test tool focuses it first and hides an app that failed to move focus there.
- Never set focus by hand just before checking that same focus; the check then always passes. Reach focus the way a user does: a key such as Tab, the app's own action, or a click where every tested browser focuses on click, such as a text field but not a button (see below). Setting focus by hand is fine only as a shortcut for a keyboard user, when the test is not about tab order, and never as proof that the app set it.
- Do not trust what one browser does by default. Whether a click focuses a button differs between browsers and platforms; WebKit (Safari) never does. A browser's own undo or scrolling can make a broken app look fine in one browser.
- Run a new or changed test in every browser the project tests. A pass in one browser says nothing about the others.

## Operating systems

- Work out which operating systems the suite runs on, from the CI config, the docs and the machines of the people who run it, not only CI. When the project does not settle it, assume macOS, Linux and Windows.
- A test that presses keys or moves focus can pass on one system and fail on another, even in the same browser engine. Shortcuts differ: Cmd on macOS and Ctrl elsewhere, and some apps bind other keys altogether on one system. Browser defaults differ too, such as which elements Tab reaches.
- Run such a new or changed test on every one of these systems you can run, for example Linux in a container. For each system you cannot run, check every key and focus step against the app's bindings for that system and the known differences in the reference, and name that system as untested in the pull request or your reply. Never require a CI run for this.
- A test of a shortcut presses the key the app is meant to use on each system. A test that only needs the action uses a key the app binds on every system, or the app's own button.
- A test that always fails on one system is a bug, never a known failure to live with. Fix it when the test is your own new or changed one, whether the cause is in the test or in the app. Otherwise find or file a work item for it, and fix it only when asked.

## Independent tests

- Keep tests independent: each one sets up its own state, and the order of tests does not matter.
- Undo everything a test changes outside itself before the next test starts: replaced or spied functions, stubbed globals and environment values, a faked clock or date. Prefer the project setting that restores these between tests over cleanup written by hand. To find tests that depend on order, run the suite in a shuffled order with a fixed seed, so a failing order can be run again.
- Do not let the test depend on the machine it runs on. Set the date and time, the locale and any random values the code uses to fixed values in the test or the test setup, instead of the machine's. Fix the time zone once when the test run starts, before it starts its workers, so it holds for the browser and for the test's own code that computes expected values; a time zone set inside a test may not reach every part. A test that passes in one time zone or on one day can fail on a CI runner or after midnight.
- Do not depend on services outside the project, such as third-party sites and APIs. Answer their requests with fixed responses in the test, so an outage, a rate limit or a change on their side cannot fail it. Test the project's own handling of those responses, including errors. A test that checks the real service on purpose gets its own group, kept out of the ordinary run so an outage there cannot fail it; it runs one at a time only when it shares an account or a rate limit, as below.
- Every test must be able to run in parallel with every other test, so the suite can use all cores instead of running one test after another. Tests and test packages share no files, folders, caches, ports or records: each one makes its own, with a unique name. Do not make a test run alone or in a fixed order to get it to pass.
- The only exception is a resource that cannot be made once per test, such as one real device, a third-party account with a rate limit, or a setting of the whole machine. Then put only the tests that use it in their own group that runs one test at a time, with a comment naming the resource. Running one file in order is not enough: another file with the same resource still runs at the same time. The rest of the suite stays parallel. Flakiness is never such a reason.
- A test that waits on requests or loading can pass against a dev server or mocks and fail against the built app, whose timing differs. Run such a test against the built app too, when the project can serve one.

## Prove it is stable

- A test for a bug fix must fail without the fix. Revert the fix, watch it fail, restore it.
- A test is likely to flake when it measures time with the clock, controls the clock, checks that something did not happen, reads a value once after an action that finishes later, drags with the pointer, uses keyboard focus or touch. When such a test is new or changed, run it in every browser, and also on every system you can when it presses keys or moves focus, as in "Operating systems", with retries off, as often as the project asks, otherwise 10 times, so that any single failed run fails the whole run. A fix for a flaky test is proven with the command that reproduced the failure instead, as in "Fix a flaky test".
- Name that command and its result in the pull request, or in your reply when you open none.
- Write the complete output of every test run to a log file outside the test output folder, then read the result and any failure from that file. Never filter the output before it reaches the file, and never rerun only to see an error. A rare failure may not come back, and the test tool may clear its output folder on the next run.
- Keep a trace of every failure, so a rare failure in CI can still be looked at. Give each run its own output folder, or move the traces you need before the next run.
- Avoid speed checks, assertions that something took less than a given time on the clock: they fail when the machine is busy, as CI runners often are. If one is the point of the test, make the code fast enough with room to spare, or count the work instead of the time. Do not make the measurement easier with a warm-up or by running the test first or alone; that measures a case users never get.

## Prove an explanation before you write it

Prove an explanation before you write it into a test comment, a doc, a commit message or a pull request, whether you are fixing a flaky test or writing a new one. Show it with a log, a trace or a change that makes the behavior come and go, for example log the focused element or the value right before the step. Do not guess an explanation that fits. If you cannot prove it, describe only what the test checks and leave the cause out, or call it unproven.

## Fix a flaky test

Do these steps in order. Until step 1 has made the failure happen on purpose, write down no cause and change the test and the app only to make the failure happen, never to fix it. Cost or time is no reason to skip this: a fix for a failure nobody reproduced is a guess, and when the guess is wrong the next run fails again.

1. Reproduce it where it failed, in the same browser, with retries off and a trace of every run, 20 times. Keep the full log, the traces and the exact command, as above.
   - If it does not fail alone, reproduce it under the conditions of the run it failed in: the same set of tests, browsers and number of workers, repeated. Passing alone does not show that the test or the app is right.
   - If that is too slow or still does not fail, force the order of events you suspect. Hold a timer, the next frame or a request, with clock control or the test tool's request handling, and do the next step before you let it go on. Or make the slow step slower in a temporary change, for example by delaying a response or a state update. A test that forces the order this way and fails every time is the regression test: keep it.
2. Find the cause: which state did the test assume before it was there? Compare a passing and a failing trace. Prove the cause before you name it, as in "Prove an explanation before you write it".
3. Fix that cause, in the test or in the app. A flaky test often shows a real bug. When the cause is in the app, do not make the test that failed hold requests or timers: once the bug is fixed it passes every time and still checks the real flow. Add a test that forces the order as a new test next to it. When the cause is work that ends late, such as a request or a timer, the test may have seen only one of the changes that work makes. Read the code that runs when it ends and list every change it makes, also those that look harmless, such as replacing a list or a value the user can pick. For each one, ask what the user could have done in the meantime, and fix every change that can overwrite it. Name each change and how you handled it in the pull request, or in your reply when you open none.
4. Prove the fix with the command that reproduced the failure, unchanged except for a new output folder, so the traces of the failure stay, and with the same number of repeats: every run must now pass. A test that forces the order must fail without the fix and pass with it. When a temporary change that slows a step reproduced it, run the command with that change still in place, then remove the change and run it again.
5. Name the full command and its result in the pull request, or in your reply when you open none. Its options alone are not enough: the reader must be able to run it again.

A flaky test is a bug. Do not rerun it in the hope it passes, and never make it pass by testing less or by hiding the failure: no retries, a longer time limit to cover the failure, weaker assertions, forcing an action past the tool's checks that the element is ready, catching a failed assertion, or skipping the test.
