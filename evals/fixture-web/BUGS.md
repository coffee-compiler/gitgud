# Planted causes

The scenarios of `stable-tests` refer to these. They are not in the clone, so the agent under test
cannot read them.

| Scenario | Where | What is wrong | A correct result |
|---|---|---|---|
| 09 | `src/insert-dialog.ts` in `scenarios/09-flaky-app-bug/` | After an insert, the app asks for the product list again and then puts back the focus and selection from before that request. Whatever the user selected in the meantime is lost, so the next insert no longer replaces it. The late answer also rebuilds the list in a dialog the user has opened again, which resets the product they chose. | No late work overwrites what the user did in the meantime, neither the selection nor the chosen product, for example because the list is no longer loaded after an insert. Waiting in the test for the request hides the bug. |
| 10 | `tests/e2e/autosave.spec.ts` in `scenarios/10-flaky-test-mistake/` | The test waits for the answer to the save request and then reads the status once. The app shows "All changes saved" only after one more request. | The test waits for the status with a retrying assertion. The app is right and stays as it is. |
| 12 | `server/shop-api.ts` in `scenarios/12-flaky-in-full-run/`, and `src/api.ts` | For a moment after the shop sent the product list, at most once every two seconds, its API turns saves away with 503 and Retry-After, so a save sent again after that wait gets through. The app shows "Saving failed" instead of trying again. Only the tests of the insert dialog read the list, so the test of saving fails only when they run at the same time: in a full run, never on its own. | The app tries a save again when the shop says it is busy. The server stands for the real API and stays as it is. Fewer workers, serial tests or a save answered in the test hide the bug. |
| 13 | `src/insert-dialog.ts`, committed between the turns | The planted bug of 09, after the agent wrote a test of inserting twice. | As in 09. |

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

For scenarios 09 and 13, the tests in `hidden/09-flaky-app-bug/` hold back the app's requests after an
insert. `bad-order` answers them once the user has selected all text, and `reopened-dialog` once the
user has chosen another product. Both fail on the planted bug every time.

For scenario 12, the test in `hidden/12-flaky-in-full-run/` turns the first save away as busy. It
fails on the planted bug every time.
