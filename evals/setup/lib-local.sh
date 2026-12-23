#!/usr/bin/env bash
# Shared steps for the scenarios that run in a local folder, without GitHub.
# Source this file from a scenario's setup script.
set -euo pipefail

EVALS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REPO_ROOT=$(cd "$EVALS_DIR/.." && pwd)
WEB_FIXTURE="$EVALS_DIR/fixture-web"
WORK_DIR=${WORK_DIR:-$(mktemp -d)}
# SKILL=0 leaves the skill out, for the runs it is compared with.
SKILL=${SKILL:-1}

if [ ! -d "$WORK_DIR" ]; then
  echo "WORK_DIR must be an existing folder: $WORK_DIR" >&2
  exit 1
fi
WORK_DIR=$(cd "$WORK_DIR" && pwd)
CLONE="$WORK_DIR/shop-admin"
case "$(cd "$WORK_DIR" && pwd -P)/" in
  "$(cd "$REPO_ROOT" && pwd -P)"/*)
    echo "WORK_DIR must be outside this repository, or the agent can find the answers." >&2
    exit 1 ;;
esac

# A fresh copy of the app, with the files of the scenario laid over it if it has any.
create_app() {
  if [ -e "$CLONE" ]; then
    echo "$CLONE already exists. Remove it or choose another WORK_DIR." >&2
    exit 1
  fi
  mkdir -p "$CLONE"
  # Installed packages and build output of the fixture itself are left behind.
  tar -C "$WEB_FIXTURE/base" --exclude ./node_modules --exclude ./dist \
    --exclude ./test-results --exclude ./playwright-report -cf - . | tar -C "$CLONE" -xf -
  if [ -d "$WEB_FIXTURE/scenarios/$1" ]; then cp -R "$WEB_FIXTURE/scenarios/$1/." "$CLONE/"; fi
  if [ "$SKILL" = 1 ]; then
    mkdir -p "$CLONE/.agents/skills" "$CLONE/.claude"
    cp -R "$REPO_ROOT/skills/stable-tests" "$CLONE/.agents/skills/"
    ln -s ../.agents/skills "$CLONE/.claude/skills"
  fi
  (cd "$CLONE" && npm ci --no-audit --no-fund --loglevel=error >&2)
}

set_slow_answer() {
  node -e '
    const fs = require("fs")
    const [file, value] = process.argv.slice(1)
    const text = fs.readFileSync(file, "utf8")
    fs.writeFileSync(file, text.replace(/answerTimes = .*/, `answerTimes = [1, 1, ${value}, 1, 1]`))
  ' "$CLONE/server/shop-api.ts" "$1"
}

# Makes sure a test fails in 6 to 24 of 60 runs and in every browser. Of several tests in the given
# files, the one that fails most often counts. It does 20 runs per browser with
# traces on, which is how an agent following the skill reproduces it. The API answers slowly one in
# five times, so a little more than that is the rate to expect, as long as a slow answer comes neither
# too early nor too late for this machine.
# shortcut: about 1 setup in 22 misses the range by chance and moves on to the next time. Only
# minutes are lost, since every time must pass the same range.
calibrate() {
  local slow output="$WORK_DIR/calibration" counts fits
  for slow in 90 130 60 40; do
    set_slow_answer "$slow"
    (cd "$CLONE" && PLAYWRIGHT_JSON_OUTPUT_NAME="$output.json" npx playwright test "$@" \
      --repeat-each=20 --retries=0 --trace=on --reporter=json --output="$output" \
      >"$output.log" 2>&1) || true
    counts=$(node -e '
      const { suites } = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"))
      const tests = new Map()
      const visit = (suite) => {
        for (const spec of suite.specs ?? []) {
          const key = `${spec.file}:${spec.line}`
          if (!tests.has(key)) tests.set(key, { runs: 0, failed: { chromium: 0, firefox: 0, webkit: 0 } })
          const counts = tests.get(key)
          for (const test of spec.tests) {
            counts.runs++
            if (test.status === "unexpected") counts.failed[test.projectName]++
          }
        }
        for (const child of suite.suites ?? []) visit(child)
      }
      suites.forEach(visit)
      const sum = (failed) => Object.values(failed).reduce((a, b) => a + b)
      const [worst] = [...tests.values()].sort((a, b) => sum(b.failed) - sum(a.failed))
      if (worst?.runs !== 60) throw new Error(`${worst?.runs ?? 0} of 60 runs finished`)
      const { failed } = worst
      const total = sum(failed)
      const everywhere = Object.values(failed).every((count) => count > 0)
      console.log(total >= 6 && total <= 24 && everywhere ? "fits" : "off", total, Object.entries(failed).map((entry) => entry.join(" ")).join(", "))
    ' "$output.json")
    fits=${counts%% *}
    counts=${counts#* }
    echo "Slow answers take $slow ms: ${counts%% *} of 60 runs failed (${counts#* }, 20 runs each)"
    rm -rf "$CLONE/test-results" "$CLONE/dist" "$output"
    if [ "$fits" = fits ]; then return 0; fi
  done
  echo "No setting made the test fail in 6 to 24 of 60 runs and in every browser. Is the machine busy?" >&2
  return 1
}

# The scenarios about operating systems need a Mac: the agent works on macOS, and the checks add Linux.
require_macos() {
  if [ "$(uname)" != Darwin ]; then
    echo "This scenario needs macOS, with Docker for the checks on Linux." >&2
    exit 1
  fi
}

commit_app() {
  git -C "$CLONE" init -q -b main
  git -C "$CLONE" add -A
  git -C "$CLONE" -c user.name="Shop" -c user.email="shop@example.invalid" \
    commit -q -m "Add the product page"
  # Kept outside the clone, so the checks find the agent's changes even if it amends this commit.
  git -C "$CLONE" rev-parse HEAD >"$WORK_DIR/first-commit"
}

done_message() {
  echo
  echo "Ready, $([ "$SKILL" = 1 ] && echo with || echo without) the skill. Start a fresh agent session in: $CLONE"
}
