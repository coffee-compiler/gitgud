# vitest details for stable tests

The rules and their reasons are in [../SKILL.md](../SKILL.md). This page only names the vitest tools that carry them out, in the same order.

## Wait for a state

- Never use a `setTimeout` promise to wait.
- Poll a value until it is right: `await vi.waitFor(() => expect(read()).toBe(...))`. The default time limit is 1 second, checked every 50 ms.
- A plain `expect(read())` is fine right after `await` on a call that finishes all its work before it returns.
- Await every `expect(...).resolves`, `expect(...).rejects` and `expect.poll`. When assertions sit in a callback, start the test with `expect.assertions(n)` or `expect.hasAssertions()`. Lint with `@typescript-eslint/no-floating-promises` to catch a missing `await`.

## Checks that something did not happen

- Control the clock: call `vi.useFakeTimers()` before the action that starts the timer. Then move it past the delay with `vi.advanceTimersByTime(ms)`, or `await vi.advanceTimersByTimeAsync(ms)` when the timer callbacks await promises. Restore with `vi.useRealTimers()`.
- Force an order: `vi.useFakeTimers({ toFake: ['requestAnimationFrame', ...] })`, listing the timers the code uses, holds frames too. Do the next step, then run the frame with `vi.advanceTimersToNextFrame()`.
- Hold a request: replace the module or `fetch` as for outside services below, and answer from a promise the test resolves after the next step.
- While fake timers are on, `vi.waitFor` moves the clock forward on every check. Do not use it to poll a value that must stay unchanged.

## Browser mode

- The waiting rules apply as in Playwright. Use the retrying `await expect.element(locator).toBeVisible()` (or `toHaveTextContent`, `toHaveValue` and so on), not `expect(element)` on a value read once.
- Find elements with `page.getByRole`, `getByLabelText`, `getByText`, `getByTestId` from `vitest/browser` (older versions: `@vitest/browser/context`), and act with its `userEvent`, which drives the real browser.
- Keys and focus differ between operating systems as in Playwright: read "Operating systems" in [playwright.md](playwright.md) for the differences. `userEvent.keyboard` writes keys in its own way, such as `{Shift>}{Tab}{/Shift}`.

## Independent tests

- Restore with config: `restoreMocks: true`, `unstubGlobals: true`, `unstubEnvs: true`. vitest applies them before each test, so every test starts clean. Use `vi.stubGlobal` and `vi.stubEnv` instead of assigning globals or `process.env` directly. Call `vi.useRealTimers()` in `afterEach` when a test fakes timers or the date.
- Because `restoreMocks` resets spies when the next test starts, do not share a spy between tests that run at the same time with `test.concurrent`.
- Find order dependence: `npx vitest run --sequence.shuffle --sequence.seed=<n>`; rerun a failing seed to reproduce it.
- Fixed machine values: `vi.setSystemTime(...)` with fake timers for the date; set the time zone before the workers start, because setting it inside a test or setup file does not reach every worker: `process.env.TZ = 'UTC'` at the top of the vitest config works in every shell, and a `TZ=UTC` prefix in the command works only in POSIX shells, not in cmd or PowerShell; stub `Math.random` with `vi.spyOn(Math, 'random')`.
- Outside services: replace the module that calls them with `vi.mock(...)`, or answer `fetch` with `vi.stubGlobal('fetch', ...)` or the request mocking library the project already uses.

## One-at-a-time group

- Give the tests their own project in `test.projects` with `fileParallelism: false`, so that project runs its files with one worker while the other projects stay parallel.

## Repeat runs and logs

- Repeat a test with retries off: `npx vitest run <file> -t "<name>" --repeats=9 --retry=0 > <log> 2>&1; tail -5 <log>`. `--repeats=9` runs each test 10 times in all, and the run fails if any run failed.
- Reproduce a flaky test, and later prove the fix with the same command: `npx vitest run <file> -t "<name>" --repeats=19 --retry=0 > <log> 2>&1; tail -5 <log>`, which runs it 20 times.
- To start a fresh process each time, use a loop that fails at the first failed run: `sh -c 'for i in $(seq 10); do npx vitest run <file> -t "<name>" || { echo "failed on run $i"; exit 1; }; done' > <log> 2>&1; tail -5 <log>`. The whole loop sits in single quotes, so if the test name contains `'`, pass a part of the name without it.
- `-t "<name>"` takes a regular expression; escape characters such as `( ) + ? .` in the name.

## Do not hide a failure

No `retry` in the config, on the command line or on the test to make it pass, no larger `testTimeout` to cover a failure, no `try`/`catch` around `expect`, no `.skip` or `.todo` to get past a failure. A conditional skip with a reason is fine where the behavior does not exist in that environment.
