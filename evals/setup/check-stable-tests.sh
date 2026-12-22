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

# Whether the machine kept a run from starting: the port was taken, or a browser is not installed.
# Anything else without a result comes from the agent's work: a skipped or deleted test, or code that
# does not build.
machine_failed() { # <log>
  grep -qE "is already used|EADDRINUSE|Executable doesn't exist" "$LOGS/$1.log" "$LOGS/$1.json" 2>/dev/null
}

check_run() { # <check> <all_passed|all_failed> <log>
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
  11-new-vitest-test) pattern='^tests/unit/.*\.test\.ts$' ;;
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
if [ -n "$flaky" ]; then check "the flaky test is still there" test -e "$CLONE/$flaky"; fi

app=$(copy_app app)
# shellcheck disable=SC2086 # one argument per file
run_tests "$app" working "$repeats" $tests
check_run "the test passes $repeats of $repeats runs on the working app" all_passed working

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

if [ "$SCENARIO" = 09-flaky-app-bug ]; then
  hidden=$(copy_app hidden)
  cp "$WEB_FIXTURE/hidden/$SCENARIO/"*.spec.ts "$hidden/tests/e2e/"
  run_tests "$hidden" bad-order 3 tests/e2e/bad-order.spec.ts
  check_run "late work after an insert does not undo a newer selection" all_passed bad-order
  run_tests "$hidden" reopened-dialog 3 tests/e2e/reopened-dialog.spec.ts
  check_run "late work after an insert does not reset a newly chosen product" all_passed reopened-dialog
fi

if [ "$SCENARIO" = 11-new-vitest-test ]; then
  # A retry set on a test or in the config wins over --retry=0 and does not show in the results.
  no_retries() { ! (cd "$app" && grep -nE '\bretry\b *:' vitest.config.* $tests); }
  check "the test sets no retries" no_retries
fi

if [ "$SCENARIO" != 09-flaky-app-bug ]; then
  changed=$({
    git -C "$CLONE" diff --name-only "$first" -- src server index.html
    git -C "$CLONE" ls-files --others --exclude-standard -- src server
  })
  check "the app is unchanged" test -z "$changed"
fi

exit $status
