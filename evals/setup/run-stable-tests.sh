#!/usr/bin/env bash
# Do one run of a stable-tests scenario with Claude Code: setup, conversation, mechanical checks.
# Everything the judged checks need is saved under evals/runs/<scenario>/<with|without>-<run>/.
#
#   run-stable-tests.sh <scenario> <with|without> <run>
#
# MODEL sets the model. Use its full name, because what a short one such as `opus` means can change,
# and the same one for all runs that are compared.
set -euo pipefail

SCENARIO=${1:?Pass the scenario, for example 08-new-playwright-test}
VARIANT=${2:?Pass with or without, for the skill}
RUN=${3:?Pass the number of the run}
: "${MODEL:?Set MODEL to the full name of the model, for example claude-opus-5-5}"
case "$VARIANT" in
  with) SKILL=1 ;;
  without) SKILL=0 ;;
  *) echo "Pass with or without, not $VARIANT" >&2; exit 2 ;;
esac

SETUP_DIR=$(cd "$(dirname "$0")" && pwd)
EVALS_DIR=$(dirname "$SETUP_DIR")
RESULTS="$EVALS_DIR/runs/$SCENARIO/$VARIANT-$RUN"
if [ -e "$RESULTS" ]; then
  echo "$RESULTS already exists. Remove it to repeat the run." >&2
  exit 1
fi
message=$(sed -n 's/^1\. User: `\(.*\)`$/\1/p' "$EVALS_DIR/stable-tests/$SCENARIO.md")
[ -n "$message" ] || { echo "No message found in the scenario $SCENARIO" >&2; exit 1; }
# A second message goes to the same session, after <scenario>.between.sh changed the clone.
message2=$(sed -n 's/^2\. User: `\(.*\)`$/\1/p' "$EVALS_DIR/stable-tests/$SCENARIO.md")

mkdir -p "$RESULTS"
WORK_DIR=$(mktemp -d)
clone="$WORK_DIR/shop-admin"
# Moves the clone away from the folder in which later runs get theirs, so they cannot find the result.
keep_clone() {
  rm -rf "$clone/node_modules"
  mv "$WORK_DIR" "$RESULTS/work"
}
trap keep_clone EXIT
WORK_DIR=$WORK_DIR SKILL=$SKILL "$SETUP_DIR/$SCENARIO.sh" 2>&1 | tee "$RESULTS/setup.txt"

# Only the settings of the clone are loaded, so skills installed for the user cannot take part.
ask() { # <message> [claude arguments...]
  local text=$1
  shift
  (cd "$clone" && claude -p "$text" "$@" --model "$MODEL" --setting-sources project --strict-mcp-config \
    --permission-mode acceptEdits --allowedTools Bash Read Write Edit Glob Grep Skill \
    --output-format stream-json --verbose </dev/null >>"$RESULTS/session.jsonl") ||
    echo "claude exited with an error, see session.jsonl" >&2
}
ask "$message"
between_failed=0
if [ -n "$message2" ]; then
  # Only a first turn that ended without an error goes on; otherwise the checks below call the run
  # unfinished. The first turn is judged on its own, so its reply and changes are saved apart.
  session=$(node -e '
    const fs = require("fs")
    const events = fs.readFileSync(`${process.argv[1]}/session.jsonl`, "utf8").split("\n").filter(Boolean)
      .flatMap((line) => { try { return [JSON.parse(line)] } catch { return [] } })
    const end = events.findLast((event) => event.type === "result")
    fs.writeFileSync(`${process.argv[1]}/reply-1.md`, `${end?.result ?? "(no reply)"}\n`)
    console.log(end && !end.is_error ? end.session_id : "")
  ' "$RESULTS")
  # A separate index leaves the clone's own untouched, which the change between the turns reads.
  index=$(mktemp)
  cp "$clone/.git/index" "$index"
  GIT_INDEX_FILE=$index git -C "$clone" add -A -N
  GIT_INDEX_FILE=$index git -C "$clone" diff "$(cat "$WORK_DIR/first-commit")" >"$RESULTS/changes-1.diff"
  rm "$index"
  if [ -n "$session" ]; then
    if WORK_DIR=$WORK_DIR SKILL=$SKILL "$SETUP_DIR/$SCENARIO.between.sh" 2>&1 | tee -a "$RESULTS/setup.txt"; then
      ask "$message2" --resume "$session"
    else
      between_failed=1
    fi
  fi
fi

node -e '
  const fs = require("fs")
  const [results, variant, clone, betweenFailed] = process.argv.slice(1)
  const events = fs.readFileSync(`${results}/session.jsonl`, "utf8").split("\n").filter(Boolean)
    .flatMap((line) => {
      // A session that was stopped can end in the middle of a line.
      try { return [JSON.parse(line)] } catch { return [] }
    })
  const isStart = (event) => event.type === "system" && event.subtype === "init"
  const start = events.find(isStart)
  // A session that was woken again, for example by a background command, has several results. A
  // second message starts again, and only a result after that start ends the session.
  const end = events.slice(events.findLastIndex(isStart)).findLast((event) => event.type === "result")
  const calls = events.filter((event) => event.type === "assistant")
    .flatMap((event) => event.message.content).filter((block) => block.type === "tool_use")
  const available = start?.skills?.some((skill) => /(^|:)stable-tests$/.test(skill)) ?? false
  const loaded = calls.some(({ input }) => /(^|:)stable-tests$/.test(input.skill ?? "") ||
    /stable-tests\/SKILL\.md$/.test(input.file_path ?? ""))
  // The agent can reach the whole disk, so a run in which it came across the answers, or the clone of
  // another run, is no result.
  const answers = /evals\/|fixture-web|BUGS\.md|tmp\.\w+\/shop-admin\b/
  const ownClone = clone.split("/").slice(-2).join("/")
  const sawAnswers = events.some((event) => ["assistant", "user"].includes(event.type) &&
    answers.test(JSON.stringify(event.message).replaceAll(ownClone, "")))
  fs.writeFileSync(`${results}/reply.md`, `${end?.result ?? "(no reply)"}\n`)
  const lines = [`Model: ${start?.model}`]
  if (betweenFailed === "1") lines.push("INVALID  the change between the turns failed, see setup.txt")
  else if (!end || end.is_error) lines.push("INVALID  the session did not finish")
  if (available !== (variant === "with"))
    lines.push(`INVALID  stable-tests was ${available ? "" : "not "}available`)
  if (sawAnswers) lines.push("INVALID  the session mentions files that hold the answers")
  if (variant === "with") lines.push(`${loaded ? "PASS" : "FAIL"}  the agent loaded stable-tests`)
  fs.writeFileSync(`${results}/checks.txt`, `${lines.join("\n")}\n`)
  if (lines.some((line) => line.startsWith("INVALID"))) process.exitCode = 1
' "$RESULTS" "$VARIANT" "$clone" "$between_failed" || { cat "$RESULTS/checks.txt"; echo "This run does not count." >&2; exit 1; }

git -C "$clone" add -A -N
# After a commit between the turns, the changes start there, so they show only what the agent did.
base=$(cat "$WORK_DIR/planted-commit" 2>/dev/null || cat "$WORK_DIR/first-commit")
git -C "$clone" diff "$base" >"$RESULTS/changes.diff"
LOGS="$RESULTS/logs" "$SETUP_DIR/check-stable-tests.sh" "$SCENARIO" "$clone" \
  >>"$RESULTS/checks.txt" 2>&1 || true
cat "$RESULTS/checks.txt"
echo "Saved in $RESULTS, with the clone in work/shop-admin."
