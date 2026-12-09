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
- Any other value, such as one from `page.evaluate`, `boundingBox()`, a request or a store: `await expect.poll(() => read()).toBe(...)`.
- One-time reads to avoid right after an action: `textContent()`, `innerText()`, `getAttribute()`, `inputValue()`, `isChecked()`, `isVisible()`, `count()`, `boundingBox()`, `evaluate()`.
- Default time limit: 5 seconds for assertions and `expect.poll`.
- `expect(async () => { ... }).toPass()` retries a whole block, but its default time limit is 0, not the assertion limit: always pass `{ timeout }`.
- Await every `expect(...)` on a locator, every `expect.poll` and every action. Lint with `@typescript-eslint/no-floating-promises` and run `tsc --noEmit` in CI to catch a missing `await`.
- Wait for the next frame: `await page.evaluate(() => new Promise(requestAnimationFrame))`.

## Checks that something did not happen

- Wait for a response: `page.waitForResponse(...)`, or count requests with `page.on('request', ...)` and read the count only after the sign.
- Control the clock: call `page.clock.install()` before the action that starts the timer. Then move it past the delay with `page.clock.runFor(ms)`, which fires every timer on the way. `fastForward(ms)` fires each due timer at most once.

## Find elements

- In this order: `getByRole(role, { name })`, `getByLabel`, `getByPlaceholder`, `getByText`, `getByTestId`. Avoid long CSS or XPath chains.
- Locators are strict: an action on a locator that matches several elements throws. Narrow it with `filter({ hasText })`, `filter({ has })` or by chaining from a parent, not with `first()`, `last()` or `nth()`.

## Focus

- Check focus with `await expect(target).toBeFocused()`, then press keys with `page.keyboard.press(...)` or `page.keyboard.type(...)`.
- `locator.press()`, `locator.fill()`, `locator.pressSequentially()` and `locator.focus()` all focus the element first.

## Independent tests

- Each test gets a fresh browser context, so cookies and storage do not carry over. Do not keep state in module-level variables between tests.
- Unique names for records and files: `test.info().testId`, `test.info().parallelIndex`, `test.info().outputPath(...)`.
- Log in once in a setup project and reuse the saved storage state only if tests do not change the account on the server. If they do, give each worker its own account. Keep the saved state out of git.
- Fixed machine values: `use: { timezoneId: 'UTC', locale: 'en-US' }` in the config; `page.clock.setFixedTime(...)` or `page.clock.install({ time })` for the date; replace `Math.random` with `page.addInitScript(...)` when the code uses it.
- Outside services: `page.route('<url pattern>', route => route.fulfill({ status, json }))`, set before the page makes the request. Use `route.abort()` or an error status to test failure handling.

## One-at-a-time group

- Give the tests their own project in `playwright.config` with `workers: 1` (per-project `workers` needs Playwright 1.52 or newer). On older versions, run that project in its own step with `--project=<name> --workers=1` and leave it out of the main run.
- `test.describe.configure({ mode: 'serial' })` and a global `workers: 1` are not this: the first orders only one file, the second makes the whole suite slow.

## Repeat runs and logs

- Repeat a test with retries off, in every browser project: `npx playwright test <file>:<line> --repeat-each=10 --retries=0 > <log> 2>&1; tail -5 <log>`. The run fails if any single run failed.
- `-g "<name>"` takes a regular expression; escape characters such as `( ) + ? .` in the name, or select the test by `<file>:<line>` instead.
- Reproduce a flaky test: add `--project=<browser> --repeat-each=20 --trace=on --output <folder outside test-results>`.
- Keep traces of failures in the config: `use: { trace: 'retain-on-failure' }`.

## Do not hide a failure

No `retries` in the config or on the command line to make a test pass, no larger `timeout` to cover a failure, no `force: true`, no `try`/`catch` around `expect`, no `test.skip` or `test.fixme`.
