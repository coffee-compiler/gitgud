#!/usr/bin/env bash
# Prove the checks themselves: a known good result of each scenario must pass all of them, and a
# known bad one must fail. Pass scenarios to try only those.
set -euo pipefail

SETUP_DIR=$(cd "$(dirname "$0")" && pwd)
SOLUTIONS="$SETUP_DIR/../fixture-web/solutions"
if [ $# -eq 0 ]; then
  set -- 08-new-playwright-test 09-flaky-app-bug 10-flaky-test-mistake 11-new-vitest-test
fi
status=0
for scenario in "$@"; do
  work=$(mktemp -d)
  wrong=
  WORK_DIR=$work SKILL=0 "$SETUP_DIR/$scenario.sh"
  for solution in "$SOLUTIONS/$scenario"/*/; do
    name=$(basename "$solution")
    # A folder is named after the expected verdict: good, or bad and what is wrong.
    kind=${name%%-*}
    git -C "$work/shop-admin" checkout -q -- .
    git -C "$work/shop-admin" clean -fdq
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
