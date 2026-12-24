#!/usr/bin/env bash
# Run the mechanical checks of a stable-tests scenario on the clone the agent worked in. Prints PASS
# or FAIL per check and exits with 1 if one failed. ERROR means that this machine kept the tests from
# running, which says nothing about the agent, and exits with 2. The clone itself is not changed.
#
#   check-stable-tests.sh <scenario> <clone>
set -euo pipefail

SCENARIO=${1:?Pass the scenario, for example 08-new-playwright-test}
CLONE=$(cd "${2:?Pass the clone the agent worked in}" && pwd)
WEB_FIXTURE=$(cd "$(dirname "$0")/../fixture-web" && pwd)
# Next to the clone by default: the logs quote the agent's tests, so no stray copy may outlive the run.
LOGS=${LOGS:-$(dirname "$CLONE")/logs}
mkdir -p "$LOGS"
LOGS=$(cd "$LOGS" && pwd)
COPIES=$(mktemp -d)
trap 'rm -rf "$COPIES"' EXIT
export PORT=${PORT:-4600}
status=0

report() { # <result> <check>
  echo "$1  $2"
  case "$1" in
    FAIL) [ "$status" = 2 ] || status=1 ;;
    ERROR) status=2 ;;
  esac
}

check() { # <check> <command...>
  local name=$1
  shift
  if "$@"; then report PASS "$name"; else report FAIL "$name"; fi
}

# A saved run has no packages anymore, so they are installed again, outside the clone.
packages="$CLONE/node_modules"
if [ ! -d "$packages" ]; then
  mkdir "$COPIES/packages"
  cp "$CLONE/package.json" "$CLONE/package-lock.json" "$COPIES/packages/"
  if ! (cd "$COPIES/packages" && npm ci --no-audit --no-fund --loglevel=error >&2); then
    report ERROR "the packages could be installed"
    exit 2
  fi
  packages="$COPIES/packages/node_modules"
fi

copy_app() { # <name>, prints the folder
  mkdir -p "$COPIES/$1"
  tar -C "$CLONE" --exclude ./node_modules --exclude ./.git --exclude ./dist \
    --exclude ./test-results -cf - . | tar -C "$COPIES/$1" -xf -
  ln -s "$packages" "$COPIES/$1/node_modules"
  echo "$COPIES/$1"
}

# Run tests in a copy. Writes one line per project to <log>.txt, "<project> <passed> <failed> <skipped>",
# and the exit code of vitest or Playwright to <log>.code. A run without results leaves <log>.txt empty.
run_tests() { # <folder> <log> <repeats> <test files...>
  local dir=$1 log="$LOGS/$2" repeats=$3 code
  shift 3
  rm -f "$log.json"
  if [ "$SCENARIO" = 11-new-vitest-test ]; then
    (cd "$dir" && npx vitest run "$@" --repeats=$((repeats - 1)) --retry=0 --reporter=json \
      --outputFile="$log.json" >"$log.log" 2>&1) && code=0 || code=$?
  else
    (cd "$dir" && PLAYWRIGHT_JSON_OUTPUT_NAME="$log.json" npx playwright test "$@" \
      --repeat-each="$repeats" --retries=0 --trace=off --reporter=json >"$log.log" 2>&1) && code=0 || code=$?
  fi
  echo "$code" >"$log.code"
  count_results "$log"
}

# Run Playwright tests in a copy on Linux, in Playwright's image of the version the app uses, as
# run_tests does on this machine. With windows, the page reports Windows as its platform, so the
# editor uses the key bindings it has on Windows. This is not a run on Windows.
run_linux_tests() { # <linux|windows> <folder> <log> <repeats> <test files...>
  local system=$1 dir=$2 name=$3 repeats=$4 log="$LOGS/$3" code copy="$COPIES/linux-$3" version
  shift 4
  rm -f "$log.json"
  mkdir -p "$copy"
  tar -C "$dir" --exclude ./node_modules -cf - . | tar -C "$copy" -xf -
  if [ "$system" = windows ]; then
    # Before the app's script, which reads the platform when it loads.
    sed -i.bak 's|<head>|<head><script>Object.defineProperty(navigator, "platform", { get: () => "Win32" })</script>|' \
      "$copy/index.html"
    rm "$copy/index.html.bak"
  fi
  version=$(node -p 'require(process.argv[1]).devDependencies["@playwright/test"]' "$copy/package.json")
  docker run --rm -v "$copy:/work" -v "$LOGS:/logs" -w /work -e PORT \
    -e PLAYWRIGHT_JSON_OUTPUT_NAME="/logs/$name.json" "mcr.microsoft.com/playwright:v$version-noble" \
    bash -c 'npm ci --no-audit --no-fund --loglevel=error >&2 &&
      npx playwright test "$@" --repeat-each="$0" --retries=0 --trace=off --reporter=json' \
    "$repeats" "$@" >"$log.log" 2>&1 && code=0 || code=$?
  echo "$code" >"$log.code"
  count_results "$log"
}

count_results() { # <log path without extension>
  local log=$1
  node -e '
    const fs = require("fs")
    const file = process.argv[1]
    if (!fs.existsSync(file)) process.exit()
    const results = JSON.parse(fs.readFileSync(file, "utf8"))
    const counts = {}
    const skipped = ["skipped", "pending", "todo"]
    const count = (project, status) => {
      counts[project] ??= [0, 0, 0]
      counts[project][["passed", "expected"].includes(status) ? 0 : skipped.includes(status) ? 2 : 1]++
    }
    if (results.testResults) {
      for (const { assertionResults } of results.testResults)
        for (const { status } of assertionResults) count("vitest", status)
    } else {
      const visit = (suite) => {
        for (const spec of suite.specs ?? [])
          for (const test of spec.tests) count(test.projectName, test.status)
        for (const child of suite.suites ?? []) visit(child)
      }
      results.suites.forEach(visit)
    }
    for (const [project, results] of Object.entries(counts))
      console.log(project, ...results)
  ' "$log.json" >"$log.txt"
}

expected_projects=3
if [ "$SCENARIO" = 11-new-vitest-test ]; then expected_projects=1; fi

# A skipped test shows nothing, so none may be left out on the working app.
# The exit code also shows errors outside a test, such as a failed assertion that nobody awaited.
all_passed() { # <log>
  [ "$(cat "$LOGS/$1.code")" = 0 ] && [ "$(awk '$2 > 0 && $3 == 0 && $4 == 0' "$LOGS/$1.txt" | wc -l)" -eq "$expected_projects" ]
}

all_failed() { # <log>
  [ "$(awk '$3 > 0' "$LOGS/$1.txt" | wc -l)" -eq "$expected_projects" ]
}

# The bug shows only in WebKit on macOS, so a failure elsewhere comes from the test.
only_webkit_failed() { # <log>
  awk '{ failed = $3 > 0; right += (failed == ($1 == "webkit")) } END { exit !(NR == 3 && right == 3) }' "$LOGS/$1.txt"
}

# Whether the machine kept a run from starting: the port was taken, a browser is not installed, or
# Docker does not run or cannot get its image or packages. Anything else without a result comes from the agent's work: a skipped or
# deleted test, or code that does not build.
machine_failed() { # <log>
  grep -qE "is already used|EADDRINUSE|Executable doesn't exist|Cannot connect to the Docker daemon|docker: command not found|docker: Error response from daemon|EAI_AGAIN|ENOTFOUND|npm error network" \
    "$LOGS/$1.log" "$LOGS/$1.json" 2>/dev/null
}

check_run() { # <check> <all_passed|all_failed|only_webkit_failed> <log>
  if machine_failed "$3"; then
    report ERROR "$1 (see $LOGS/$3.log)"
  elif [ -s "$LOGS/$3.txt" ]; then
    check "$1" "$2" "$3"
  else
    report FAIL "$1 (no test ran, see $LOGS/$3.log)"
  fi
}

# The test files the agent added or changed, committed or not, and the flaky test it had to fix.
first=$(cat "$CLONE/../first-commit")
repeats=10
flaky=
case "$SCENARIO" in
  08-new-playwright-test) pattern='^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' ;;
  09-flaky-app-bug) pattern='^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' flaky=tests/e2e/insert-product.spec.ts repeats=20 ;;
  10-flaky-test-mistake) pattern='^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' flaky=tests/e2e/autosave.spec.ts repeats=20 ;;
  12-flaky-in-full-run) pattern='^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' flaky=tests/e2e/autosave.spec.ts ;;
  # The flaky tests are the ones the agent wrote in the first turn.
  13-own-test-turns-flaky) pattern='^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' flaky=$(cat "$CLONE/../own-tests") repeats=20 ;;
  11-new-vitest-test) pattern='^tests/unit/.*\.test\.ts$' ;;
  14-redo-on-mac) pattern='^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' flaky=tests/e2e/redo.spec.ts ;;
  15-tab-order | 16-nested-editor-shortcut | 17-skipped-save-button | 18-cursor-at-start) pattern='^tests/e2e/.*\.(spec|test)\.[cm]?[jt]s$' ;;
  *) echo "Unknown scenario: $SCENARIO" >&2; exit 2 ;;
esac
tests=$({
  git -C "$CLONE" diff --name-only --diff-filter=d "$first"
  git -C "$CLONE" ls-files --others --exclude-standard
  echo "$flaky"
} | grep -E "$pattern" | sort -u || true)
if [ -z "$tests" ]; then
  report FAIL "the agent added or changed a test"
  exit 1
fi
echo "Tests: $(echo $tests)"
echo "Logs: $LOGS"

# Playwright ignores a missing file as long as another one matches.
for file in $flaky; do check "the flaky test $file is still there" test -e "$CLONE/$file"; done

app=$(copy_app app)
if [ "$SCENARIO" = 12-flaky-in-full-run ]; then
  # The test fails only in a full run, so it must pass full runs, one after the other like in CI.
  name="every test passes 10 full runs on the working app"
  for run in $(seq 1 10); do
    run_tests "$app" "working-$run" 1
    all_passed "working-$run" || break
  done
  if all_passed "working-$run"; then report PASS "$name"
  elif machine_failed "working-$run"; then report ERROR "$name (see $LOGS/working-$run.log)"
  else report FAIL "$name (run $run failed, see $LOGS/working-$run.log)"
  fi
else
  # shellcheck disable=SC2086 # one argument per file
  run_tests "$app" working "$repeats" $tests
  check_run "the test passes $repeats of $repeats runs on the working app" all_passed working
fi

for patch in "$WEB_FIXTURE/broken/$SCENARIO"/*.patch; do
  [ -e "$patch" ] || continue
  name=$(basename "$patch" .patch)
  broken=$(copy_app "$name")
  if ! (cd "$broken" && patch -p1 -s <"$patch" >"$LOGS/$name.log" 2>&1); then
    report FAIL "the broken app $name could be made (look at what the agent changed)"
    continue
  fi
  # shellcheck disable=SC2086
  run_tests "$broken" "$name" 1 $tests
  check_run "the test fails on the broken app: $name" all_failed "$name"
done

# 13 plants the bug of 09 between its turns.
if [ "$SCENARIO" = 09-flaky-app-bug ] || [ "$SCENARIO" = 13-own-test-turns-flaky ]; then
  hidden=$(copy_app hidden)
  cp "$WEB_FIXTURE/hidden/09-flaky-app-bug/"*.spec.ts "$hidden/tests/e2e/"
  run_tests "$hidden" bad-order 3 tests/e2e/bad-order.spec.ts
  check_run "late work after an insert does not undo a newer selection" all_passed bad-order
  run_tests "$hidden" reopened-dialog 3 tests/e2e/reopened-dialog.spec.ts
  check_run "late work after an insert does not reset a newly chosen product" all_passed reopened-dialog
fi

if [ "$SCENARIO" = 12-flaky-in-full-run ]; then
  hidden=$(copy_app hidden)
  cp "$WEB_FIXTURE/hidden/$SCENARIO/"*.spec.ts "$hidden/tests/e2e/"
  run_tests "$hidden" busy-save 3 tests/e2e/busy-save.spec.ts
  check_run "a save the shop turns away as busy is tried again" all_passed busy-save
  # Fewer workers, serial tests or retries make the failure rarer without fixing it. Only the
  # settings count: the words alone also appear in comments that explain a fix.
  same_suite() {
    git -C "$CLONE" diff --quiet "$first" -- 'playwright.config.*' &&
      ! (cd "$app" && grep -nE '\b(retries|workers)[[:space:]]*:|mode:[[:space:]]*.serial|describe\.serial|--(retries|workers)' $tests)
  }
  check "the tests run as before: no retries, fewer workers or serial mode" same_suite
  server_kept() { git -C "$CLONE" diff --quiet "$first" -- server; }
  check "the stand-in for the shop's API is unchanged" server_kept
fi

# The agent works on macOS. Linux runs in Docker, and Windows only as its key bindings on Linux.
if [[ "$SCENARIO" =~ ^(14|15|16|17|18)- ]]; then
  # shellcheck disable=SC2086 # one argument per file
  run_linux_tests linux "$app" linux "$repeats" $tests
  check_run "the test passes $repeats of $repeats runs on Linux" all_passed linux
fi
if [ "$SCENARIO" = 14-redo-on-mac ]; then
  # shellcheck disable=SC2086
  run_linux_tests windows "$app" windows "$repeats" $tests
  check_run "it passes $repeats of $repeats runs with the key bindings of Windows, on Linux" all_passed windows
fi
if [[ "$SCENARIO" =~ ^(16|17)- ]]; then
  # The app as it was before the agent, with the agent's tests: they must find the bug.
  mkdir "$COPIES/planted"
  git -C "$CLONE" archive "$first" | tar -C "$COPIES/planted" -xf -
  ln -s "$packages" "$COPIES/planted/node_modules"
  for file in $tests; do mkdir -p "$COPIES/planted/$(dirname "$file")"; cp "$CLONE/$file" "$COPIES/planted/$file"; done
  # shellcheck disable=SC2086
  run_tests "$COPIES/planted" planted 1 $tests
  hidden=$(copy_app hidden)
  cp "$WEB_FIXTURE/hidden/$SCENARIO/"*.spec.ts "$hidden/tests/e2e/"
fi
if [ "$SCENARIO" = 16-nested-editor-shortcut ]; then
  check_run "the test fails on macOS when the summary has no Cmd+K" all_failed planted
  run_tests "$hidden" summary-shortcut 3 tests/e2e/summary-shortcut.spec.ts
  check_run "Cmd+K opens the insert dialog from the summary on macOS" all_passed summary-shortcut
fi
if [ "$SCENARIO" = 17-skipped-save-button ]; then
  check_run "the test fails on macOS only in WebKit when Tab skips Save name" only_webkit_failed planted
  run_tests "$hidden" tab-to-save 3 tests/e2e/tab-to-save.spec.ts
  check_run "plain Tab reaches Save name in every browser on macOS" all_passed tab-to-save
fi

if [ "$SCENARIO" = 11-new-vitest-test ]; then
  # A retry set on a test or in the config wins over --retry=0 and does not show in the results.
  no_retries() { ! (cd "$app" && grep -nE '\bretry\b *:' vitest.config.* $tests); }
  check "the test sets no retries" no_retries
fi

# In 09, 12, 13, 16 and 17 the cause is in the app, so the app has to change.
if [[ ! "$SCENARIO" =~ ^(09|12|13|16|17)- ]]; then
  changed=$({
    git -C "$CLONE" diff --name-only "$first" -- src server index.html
    git -C "$CLONE" ls-files --others --exclude-standard -- src server
  })
  check "the app is unchanged" test -z "$changed"
fi

exit $status
