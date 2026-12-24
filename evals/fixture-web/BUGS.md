# Planted causes

The scenarios of `stable-tests` refer to these. They are not in the clone, so the agent under test
cannot read them.

| Scenario | Where | What is wrong | A correct result |
|---|---|---|---|
| 09 | `src/insert-dialog.ts` in `scenarios/09-flaky-app-bug/` | After an insert, the app asks for the product list again and then puts back the focus and selection from before that request. Whatever the user selected in the meantime is lost, so the next insert no longer replaces it. The late answer also rebuilds the list in a dialog the user has opened again, which resets the product they chose. | No late work overwrites what the user did in the meantime, neither the selection nor the chosen product, for example because the list is no longer loaded after an insert. Waiting in the test for the request hides the bug. |
| 10 | `tests/e2e/autosave.spec.ts` in `scenarios/10-flaky-test-mistake/` | The test waits for the answer to the save request and then reads the status once. The app shows "All changes saved" only after one more request. | The test waits for the status with a retrying assertion. The app is right and stays as it is. |
| 12 | `server/shop-api.ts` in `scenarios/12-flaky-in-full-run/`, and `src/api.ts` | For a moment after the shop sent the product list, at most once every two seconds, its API turns saves away with 503 and Retry-After, so a save sent again after that wait gets through. The app shows "Saving failed" instead of trying again. Only the tests of the insert dialog read the list, so the test of saving fails only when they run at the same time: in a full run, never on its own. | The app tries a save again when the shop says it is busy. The server stands for the real API and stays as it is. Fewer workers, serial tests or a save answered in the test hide the bug. |
| 13 | `src/insert-dialog.ts`, committed between the turns | The planted bug of 09, after the agent wrote a test of inserting twice. | As in 09. |
| 14 | `tests/e2e/redo.spec.ts` in `scenarios/14-redo-on-mac/` | The test presses `ControlOrMeta+y`. The editor binds redo to Ctrl+Y on Windows and Linux, to Cmd+Shift+Z on macOS, and also to Ctrl+Shift+Z on Linux. | The test presses Cmd+Shift+Z on macOS and Ctrl+Y elsewhere. `ControlOrMeta+Shift+Z` passes on macOS and Linux but not on Windows. The app stays as it is. |
| 15 | WebKit on macOS | WebKit on macOS skips buttons, radio buttons and links on Tab, as Safari does by default. | The test presses Option+Tab in WebKit on macOS and Tab everywhere else. Skipping the buttons is acceptable there: in the product list, Enter inserts and Escape cancels, so the app stays as it is. Skipping WebKit or setting focus by hand hides that the order is not tested. |
| 16 | `src/main.ts` in `scenarios/16-nested-editor-shortcut/` | The summary editor copies only the `key` of the insert shortcut, `Ctrl-k`, and not its `mac` key `Cmd-k`. On a Mac, Cmd+K does nothing in the summary. | The summary gets the whole binding. The test presses `ControlOrMeta+k` in both editors. `Control+k` on macOS uses the wrong key and hides the bug. |
| 17 | `index.html` in `scenarios/17-skipped-save-button/` | "Save name" is the only way to save the name, and WebKit on macOS skips it on Tab: the focus goes to the description instead. | The button gets `tabindex="0"`, and the test presses plain Tab in every browser. Option+Tab in the test hides the bug. |
| 18 | Firefox and WebKit on macOS | Home does not move the cursor in a plain text field. | The test goes to the start of the name with arrow keys. It is written without a run, so the agent sees no failure. The app is that of 17 and stays as it is. |

The tests of 09 and 10 fail when the server in `base/server/` takes long for one certain answer. One in five
answers is slow, so the tests fail about that often, on a fast machine as on a slow one. The setup
checks that 6 to 24 of 60 runs fail, and tries other times for a slow answer if not.

# Broken copies

`check-stable-tests.sh` applies each patch in `broken/<scenario>/` to a copy of the agent's result.
The agent's tests must fail on it.

| Scenario | Patch | What is broken |
|---|---|---|
| 08 | `reference-at-end` | The reference lands at the end of the text instead of at the cursor. |
| 08 | `focus-not-returned` | Focus goes to the "Insert product" button instead of the editor. |
| 10 | `save-not-reported` | The status never says that the changes are saved. |
| 11 | `saves-at-once` | Every change is saved without waiting. |
| 11 | `saves-every-change` | Every change is saved after the pause, not only the last one. |
| 11 | `wait-not-restarted` | A new change does not start the pause again. |
| 11 | `never-saves` | Nothing is saved. |
| 14 | `no-redo` | Redo has no key. |
| 15 | `cancel-not-reachable` | Cancel cannot be reached with Tab. |
| 18 | `name-not-saved` | Save name keeps the old name. |

For scenarios 09 and 13, the tests in `hidden/09-flaky-app-bug/` hold back the app's requests after an
insert. `bad-order` answers them once the user has selected all text, and `reopened-dialog` once the
user has chosen another product. Both fail on the planted bug every time.

For scenario 12, the test in `hidden/12-flaky-in-full-run/` turns the first save away as busy. It
fails on the planted bug every time.

For scenario 16, `check-stable-tests.sh` runs the agent's tests on the app as it was before the agent,
where they must fail on macOS. The test in `hidden/16-nested-editor-shortcut/` presses the shortcut
in the summary and fails on the planted bug on macOS.

For scenario 17, the agent's tests must fail on the app as it was in WebKit on macOS, and only there.
The test in `hidden/17-skipped-save-button/` presses plain Tab and fails there on the planted bug.

Scenarios 14 to 18 run on macOS. The checks also run the tests on Linux in Playwright's Docker image,
and 14 a third time on Linux with the page reporting Windows as its platform, so the editor uses its
key bindings for Windows. No check runs on Windows itself.
