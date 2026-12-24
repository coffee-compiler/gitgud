# Playwright details for stable tests

The rules and their reasons are in [../SKILL.md](../SKILL.md). This page only names the Playwright tools that carry them out, in the same order.

## Wait for a state

- Never use `page.waitForTimeout` or a `setTimeout` promise.
- Retrying assertions, one per kind of value:
  - text: `toHaveText`, `toContainText`
  - visible: `toBeVisible`, `toBeHidden`
  - focus: `toBeFocused`
  - attribute: `toHaveAttribute`, `toHaveClass`
  - input value: `toHaveValue`; checkbox: `toBeChecked`
  - number of matches: `toHaveCount`
  - all items of a list, in order: `toHaveText([...])` on the locator that matches every item
- Any other value, such as one from `page.evaluate`, `boundingBox()`, a request or a store: `await expect.poll(() => read()).toBe(...)`.
- One-time reads to avoid right after an action: `textContent()`, `innerText()`, `getAttribute()`, `inputValue()`, `isChecked()`, `isVisible()`, `count()`, `boundingBox()`, `evaluate()`.
- Default time limit: 5 seconds for assertions and `expect.poll`.
- `expect(async () => { ... }).toPass()` retries a whole block, but its default time limit is 0, not the assertion limit: always pass `{ timeout }`.
- Await every `expect(...)` on a locator, every `expect.poll` and every action. Lint with `@typescript-eslint/no-floating-promises` and run `tsc --noEmit` in CI to catch a missing `await`.
- Wait for the next frame: `await page.evaluate(() => new Promise(requestAnimationFrame))`.

## Checks that something did not happen

- Wait for a response: start the wait before the action, or a fast response is missed and the wait runs out: `const response = page.waitForResponse('<url pattern>'); await button.click(); await response;`. The same goes for `page.waitForRequest`.
- Or count requests with `page.on('request', ...)`, set up before the action, and read the count only after the sign.
- Control the clock: call `page.clock.install()` before the action that starts the timer. Then move it past the delay with `page.clock.runFor(ms)`, which fires every timer on the way. `fastForward(ms)` fires each due timer at most once.

## Find elements

- In this order: `getByRole(role, { name })`, `getByLabel`, `getByPlaceholder`, `getByText`, `getByTestId`. Avoid long CSS or XPath chains.
- Locators are strict: an action or a single-element assertion on a locator that matches several elements throws. Narrow it with `filter({ hasText })`, `filter({ has })` or by chaining from a parent, not with `first()`, `last()` or `nth()`. A list is checked as a whole with `toHaveText([...])` or `toHaveCount`.

## Focus

- Check focus with `await expect(target).toBeFocused()`, then press keys with `page.keyboard.press(...)` or `page.keyboard.type(...)`.
- `locator.press()`, `locator.fill()`, `locator.pressSequentially()` and `locator.focus()` all focus the element first.

## Operating systems

- `ControlOrMeta` presses Cmd on macOS and Ctrl elsewhere. It fits only when the app binds the same key with Cmd on macOS and Ctrl elsewhere, so check the app's bindings. CodeMirror, for example, binds redo to Ctrl+Y on Windows and Linux but to Cmd+Shift+Z on macOS, so a redo test picks its key by system: `process.platform === 'darwin' ? 'Meta+Shift+Z' : 'Control+y'`.
- Write a letter pressed with Shift as a capital, the way a keyboard sends it: `ControlOrMeta+Shift+Z`, not `ControlOrMeta+Shift+z`.
- WebKit on macOS skips buttons, radio buttons and links on Tab, as Safari does by default. First work out what plain Tab does for a user there:
  - It skips a button the user needs and no other key does the same, or the focus ends up in the wrong place: that is a bug in the app. Press plain Tab in the test, and fix the app, for example with `tabindex="0"` on the button, or report the bug. Option+Tab in the test would hide it.
  - Skipping is acceptable, for example because Enter submits and Escape cancels: press Option+Tab there to reach the button, and plain Tab everywhere else, where Option+Tab may do nothing: `const tab = browserName === 'webkit' && process.platform === 'darwin' ? 'Alt+Tab' : 'Tab'`.
- Home and End do not move the cursor in a plain text field in Firefox and WebKit on macOS, and PageUp, PageDown and `ControlOrMeta+Home` in no browser there. Use ArrowLeft and ArrowRight, or go to the start or end of the text with `ControlOrMeta+a` and then ArrowLeft or ArrowRight. An editor that binds these keys itself, such as CodeMirror, is not affected.
- `ControlOrMeta` with ArrowLeft, ArrowRight or Backspace acts up to the start or end of the line on macOS but on one word elsewhere, and with Delete it does nothing on macOS in a plain text field. Press the plain key once per character instead. Only when the test is about moving or deleting by word, press `Alt` with the key on macOS and `Control` elsewhere.
- Arrow keys on a closed `<select>` change its value on Linux but not on macOS, and Enter there submits the form in Chromium and WebKit on macOS but not on Linux. Choose with `selectOption`, and submit with the form's button.
- Control+click opens the context menu in Chromium and WebKit on macOS. For a click with Cmd on macOS and Ctrl elsewhere, use `click({ modifiers: ['ControlOrMeta'] })`.
- Option with a letter types another character on a Mac, such as `Â` for Option+Shift+M, so an app that compares `event.key` misses its shortcut there. Playwright sends the plain letter, so no test shows this: check in the code that the app compares `event.code` or has another key for macOS.
- Run the tests on Linux from macOS or Windows in Playwright's image of the version the project uses, on a copy of the project without `node_modules`, so the packages installed for your system stay as they are: `docker run --rm -v <copy>:/work -w /work mcr.microsoft.com/playwright:v<version>-noble bash -c "npm ci && npx playwright test <file> --repeat-each=10 --retries=0" > <log> 2>&1; tail -5 <log>`.

## Independent tests

- Each test gets a fresh browser context, so cookies and storage do not carry over. Do not keep state in module-level variables between tests.
- Unique names for records: `test.info().testId` alone is the same in every repetition of `--repeat-each`, and repetitions run in parallel. Add `test.info().repeatEachIndex` and `test.info().retry`, or use a random id such as `crypto.randomUUID()` made in the test. `parallelIndex` is reused by later tests on the same worker, so it is not unique on its own.
- Unique files: `test.info().outputPath(...)`, which is separate for every repetition and retry.
- Log in once in a setup project and reuse the saved storage state only if tests do not change the account on the server. If they do, give each worker its own account. Keep the saved state out of git.
- Fixed machine values:
  - Time zone and locale: `use: { timezoneId: 'UTC', locale: 'en-US' }` in the config fixes the browser only. Also put `process.env.TZ = 'UTC'` at the top of `playwright.config`, which loads before the workers start, so dates the test computes in Node match. This works in every shell; a `TZ=UTC` prefix in the command works only in POSIX shells, not in cmd or PowerShell.
  - Date: `page.clock.setFixedTime(...)` or `page.clock.install({ time })`.
  - Random values: replace `Math.random` with `page.addInitScript(...)` when the code uses it.
  - Call the clock and `addInitScript` before `page.goto`, so code that runs while the page loads already sees the fixed values.
- Outside services: `page.route('<url pattern>', route => route.fulfill({ status, json }))`, set before the page makes the request. Use `route.abort()` or an error status to test failure handling.

## One-at-a-time group

- Give the tests their own project in `playwright.config` with `workers: 1` (per-project `workers` needs Playwright 1.52 or newer). On older versions, run that project in its own step with `--project=<name> --workers=1` and leave it out of the main run.
- `test.describe.configure({ mode: 'serial' })` and a global `workers: 1` are not this: the first orders only one file, the second makes the whole suite slow.

## Repeat runs and logs

- Repeat a test with retries off, in every browser project: `npx playwright test <file>:<line> --repeat-each=10 --retries=0 > <log> 2>&1; tail -5 <log>`. The run fails if any single run failed.
- `-g "<name>"` takes a regular expression; escape characters such as `( ) + ? .` in the name, or select the test by `<file>:<line>` instead.
- Reproduce a flaky test, and later prove the fix with the same command and a new `--output` folder, because Playwright empties that folder when a run starts: `npx playwright test <file>:<line> --project=<browser> --repeat-each=20 --retries=0 --trace=on --output <folder outside test-results> > <log> 2>&1; tail -5 <log>`.
- Reproduce under the load of the failed run: the same command without `<file>:<line>` and `--project`, with the run's `--workers=<n>` and the same tests, and a lower `--repeat-each` if 20 full runs take too long.
- Force an order: `page.clock.install()` before the action also holds `requestAnimationFrame` and `requestIdleCallback`. Do the next step, then let them run with `page.clock.runFor(ms)`.
- Hold a request: set up `page.route('<url pattern>', async route => { await released; await route.continue() })` before the action, where `released` is a promise the test resolves after the next step.
- Keep traces of failures in the config: `use: { trace: 'retain-on-failure' }`.

## Do not hide a failure

No `retries` in the config or on the command line to make a test pass, no larger `timeout` to cover a failure, no `force: true`, no `try`/`catch` around `expect`, no `test.skip` or `test.fixme` to get past a failure. A conditional skip with a reason is fine where the behavior does not exist, such as a feature one browser does not support: `test.skip(browserName === 'webkit', '<reason>')`.
