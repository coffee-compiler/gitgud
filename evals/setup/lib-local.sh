#!/usr/bin/env bash
# Shared steps for the scenarios that run in a local folder, without GitHub.
# Source this file from a scenario's setup script.
set -euo pipefail

EVALS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REPO_ROOT=$(cd "$EVALS_DIR/.." && pwd)
WEB_FIXTURE="$EVALS_DIR/fixture-web"
WORK_DIR=${WORK_DIR:-$(mktemp -d)}
CLONE="$WORK_DIR/shop-admin"
# SKILL=0 leaves the skill out, for the runs it is compared with.
SKILL=${SKILL:-1}

if [ ! -d "$WORK_DIR" ]; then
  echo "WORK_DIR must be an existing folder: $WORK_DIR" >&2
  exit 1
fi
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

set_slowest_answer() {
  node -e '
    const fs = require("fs")
    const [file, value] = process.argv.slice(1)
    const text = fs.readFileSync(file, "utf8")
    fs.writeFileSync(file, text.replace(/slowestAnswer = [\d.]+/, `slowestAnswer = ${value}`))
  ' "$CLONE/server/shop-api.ts" "$1"
}

# Makes a test fail in 5 to 15 of 50 runs in Chromium. How often it fails depends on the machine, so
# this changes how long the API may take, starting at $2 milliseconds, until the rate fits.
calibrate() {
  local spec=$1 slowest=$2 output="$WORK_DIR/calibration" failed try
  for try in 1 2 3 4 5 6; do
    set_slowest_answer "$slowest"
    (cd "$CLONE" && PLAYWRIGHT_JSON_OUTPUT_NAME="$output.json" npx playwright test "$spec" \
      --project=chromium --repeat-each=50 --retries=0 --workers=2 --trace=off \
      --reporter=json --output="$output" >"$output.log" 2>&1) || true
    failed=$(node -p '
      const { stats } = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"))
      if (stats.expected + stats.unexpected !== 50) throw new Error("the 50 runs did not finish")
      stats.unexpected' "$output.json")
    echo "API answers in up to $slowest ms: $failed of 50 runs failed in Chromium"
    rm -rf "$CLONE/test-results" "$CLONE/dist" "$output"
    if [ "$failed" -ge 5 ] && [ "$failed" -le 15 ]; then return 0; fi
    # The test fails when an answer takes longer than some time t, so t = slowest * (1 - rate).
    # Aim for a rate of 1 in 5.
    slowest=$(node -p '
      const [slowest, failed] = process.argv.slice(1).map(Number)
      const next = failed === 0 ? slowest * 1.5 : (slowest * (1 - failed / 50)) / 0.8
      Math.max(1, Math.round(Math.max(next, slowest / 3) * 10) / 10)' "$slowest" "$failed")
  done
  echo "No setting made the test fail in 5 to 15 of 50 runs. Is the machine busy?" >&2
  return 1
}

commit_app() {
  git -C "$CLONE" init -q -b main
  git -C "$CLONE" add -A
  git -C "$CLONE" -c user.name="Shop" -c user.email="shop@example.invalid" \
    commit -q -m "Add the product page"
}

done_message() {
  echo
  echo "Ready, $([ "$SKILL" = 1 ] && echo with || echo without) the skill. Start a fresh agent session in: $CLONE"
}
