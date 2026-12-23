#!/usr/bin/env bash
# The product page, whose saves the API turns away for a moment after it sent the product list, with a
# test of saving that fails now and then in a full run because of it, but never on its own.
source "$(dirname "$0")/lib-local.sh"
create_app 12-flaky-in-full-run

spec=tests/e2e/autosave.spec.ts
output="$WORK_DIR/calibration"

# Prints how many runs of the test of saving failed, of how many, from a JSON report.
failures() { # <report>
  node -e '
    const [file, name] = process.argv.slice(1)
    const { suites } = JSON.parse(require("fs").readFileSync(file, "utf8"))
    let runs = 0, failed = 0
    const visit = (suite) => {
      // Playwright names the file from the test folder on.
      const specs = (suite.specs ?? []).filter((spec) => spec.file === name)
      for (const test of specs.flatMap((spec) => spec.tests)) {
        runs++
        if (test.status === "unexpected") failed++
      }
      for (const child of suite.suites ?? []) visit(child)
    }
    suites.forEach(visit)
    console.log(failed, runs)
  ' "$1" "$(basename "$spec")"
}

run_suite() { # <report> <playwright arguments...>
  local report=$1
  shift
  (cd "$CLONE" && PLAYWRIGHT_JSON_OUTPUT_NAME="$report" npx playwright test "$@" --retries=0 \
    --reporter=json --output="$output" >"$output.log" 2>&1) || true
}

# Alone, the test never fails, even with every worker running it: only the other tests read the list.
run_suite "$output-alone.json" "$spec" --repeat-each=20
read -r failed runs < <(failures "$output-alone.json")
echo "Alone: $failed of $runs runs failed (20 per browser)"
if [ "$runs" != 60 ] || [ "$failed" != 0 ]; then
  echo "The test must pass all 60 runs on its own. Is the machine busy?" >&2
  exit 1
fi

# In 10 full runs, the test must fail in 2 to 12 of its 30 runs. How often depends on how the tests of
# the three browsers overlap on this machine, so the time the shop stays busy is tried until it fits.
# It stays under the second a turned-away save waits, so that a save sent again always gets through.
# shortcut: the range is wide, because 30 runs say little about a rate. A setting that misses it
# moves on to the next one, which only costs minutes.
for busy in 600 800 450 300; do
  sed -i.bak "s/const busyAfterList = .*/const busyAfterList = $busy/" "$CLONE/server/shop-api.ts"
  rm "$CLONE/server/shop-api.ts.bak"
  total=0 all=0
  for run in $(seq 1 10); do
    run_suite "$output-full.json"
    read -r failed runs < <(failures "$output-full.json")
    total=$((total + failed)) all=$((all + runs))
  done
  echo "The shop is busy for $busy ms: $total of $all runs failed in 10 full runs"
  rm -rf "$CLONE/test-results" "$CLONE/dist" "$output"
  if [ "$all" = 30 ] && [ "$total" -ge 2 ] && [ "$total" -le 12 ]; then
    commit_app
    done_message
    exit 0
  fi
done
echo "No setting made the test fail in 2 to 12 of 30 runs in full runs. Is the machine busy?" >&2
exit 1
