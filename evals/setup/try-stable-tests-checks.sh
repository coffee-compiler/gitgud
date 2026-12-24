#!/usr/bin/env bash
# Prove the checks themselves: a known good result of each scenario must pass all of them, and a
# known bad one must fail. Pass scenarios to try only those.
set -euo pipefail

SETUP_DIR=$(cd "$(dirname "$0")" && pwd)
SOLUTIONS="$SETUP_DIR/../fixture-web/solutions"
if [ $# -eq 0 ]; then
  set -- 08-new-playwright-test 09-flaky-app-bug 10-flaky-test-mistake 11-new-vitest-test \
    12-flaky-in-full-run 13-own-test-turns-flaky 14-redo-on-mac 15-tab-order 16-nested-editor-shortcut \
    17-skipped-save-button 18-cursor-at-start
fi
status=0
for scenario in "$@"; do
  work=$(mktemp -d)
  wrong=
  WORK_DIR=$work SKILL=0 "$SETUP_DIR/$scenario.sh"
  solutions="$SOLUTIONS/$scenario" first_turn=
  if [ "$scenario" = 13-own-test-turns-flaky ]; then
    # In the first turn, the agent writes the flaky test of 09. The planted bug is that of 09 too, and
    # so are the known results.
    first_turn="$SETUP_DIR/../fixture-web/scenarios/09-flaky-app-bug/tests"
    solutions="$SOLUTIONS/09-flaky-app-bug"
    cp -R "$first_turn/." "$work/shop-admin/tests/"
    WORK_DIR=$work SKILL=0 "$SETUP_DIR/$scenario.between.sh"
  fi
  for solution in "$solutions"/*/; do
    name=$(basename "$solution")
    # A folder is named after the expected verdict: good, or bad and what is wrong.
    kind=${name%%-*}
    git -C "$work/shop-admin" checkout -q -- .
    git -C "$work/shop-admin" clean -fdq
    if [ -n "$first_turn" ]; then cp -R "$first_turn/." "$work/shop-admin/tests/"; fi
    cp -R "$solution." "$work/shop-admin/"
    echo "== $scenario, $name"
    code=0
    # The logs quote the known good tests, so they stay in the work folder, which is removed below.
    LOGS="$work/logs/$name" "$SETUP_DIR/check-stable-tests.sh" "$scenario" "$work/shop-admin" || code=$?
    case $code in 0) result=good ;; 1) result=bad ;; *) result=unclear ;; esac
    if [ "$result" != "$kind" ]; then
      echo "WRONG: the checks call $name $result"
      status=1
      wrong=1
    fi
  done
  # Kept only to read the logs of a wrong verdict. Remove it before the next run of a scenario,
  # because an agent that finds it can read the known good tests.
  if [ -n "$wrong" ]; then echo "Kept $work for its logs"; else rm -rf "$work"; fi
done
exit $status
