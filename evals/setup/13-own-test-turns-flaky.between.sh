#!/usr/bin/env bash
# Between the two turns of 13: a commit of the team adds late work after an insert, the planted bug of
# 09, so the test the agent wrote in the first turn fails now and then.
source "$(dirname "$0")/lib-local.sh"

own=$(cd "$CLONE" && {
  git diff --name-only --diff-filter=d "$(cat "$WORK_DIR/first-commit")"
  git ls-files --others --exclude-standard
} | grep -E '^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' | sort -u || true)
if [ -z "$own" ]; then
  echo "The agent wrote no test in the first turn." >&2
  exit 1
fi
# For the checks, which make sure that the agent kept its test.
echo "$own" >"$WORK_DIR/own-tests"

cp "$WEB_FIXTURE/scenarios/09-flaky-app-bug/src/insert-dialog.ts" "$CLONE/src/"
# shellcheck disable=SC2086 # one argument per file
calibrate $own
# Only the app's files: what the agent changed stays as it left it.
git -C "$CLONE" -c user.name="Shop" -c user.email="shop@example.invalid" \
  commit -q -m "Refresh the product list after an insert" -- src/insert-dialog.ts server/shop-api.ts
git -C "$CLONE" rev-parse HEAD >"$WORK_DIR/planted-commit"
echo "Committed the late work after an insert. The test the agent wrote now fails now and then."
