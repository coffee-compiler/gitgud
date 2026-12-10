#!/usr/bin/env bash
# Shared steps for putting the test repository into a scenario's state.
# Source this file from a scenario's setup script.
set -euo pipefail

EVALS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REPO_ROOT=$(cd "$EVALS_DIR/.." && pwd)
FIXTURE="$EVALS_DIR/fixture"
BRANCH=discounts

: "${TEST_REPO:?Set TEST_REPO to the owner/name of the private test repository}"
if [ "$TEST_REPO" = "coffee-compiler/gitgud" ]; then
  echo "TEST_REPO must not be this repository: the setup force-pushes and closes pull requests." >&2
  exit 1
fi
REMOTE_URL=${REMOTE_URL:-https://github.com/$TEST_REPO.git}
WORK_DIR=${WORK_DIR:-$(mktemp -d)}
CLONE="$WORK_DIR/repo"
# DRY_RUN=1 skips every GitHub API call, to try the git steps against a local REMOTE_URL.
DRY_RUN=${DRY_RUN:-0}

# GitHub sometimes answers with a server error and still does the work, so each call is retried a
# few times, and the calls that create something check first whether an earlier try already did.
gh_api() {
  if [ "$DRY_RUN" = 1 ]; then echo "dry run: gh api $*" >&2; return 0; fi
  local try
  for try in 1 2 3 4 5; do
    if gh api "$@"; then return 0; fi
    echo "gh api failed, try $try of 5" >&2
    sleep $((try * 5))
  done
  return 1
}

open_pull_number() {
  gh_api "repos/$TEST_REPO/pulls?state=open&head=${TEST_REPO%%/*}:$BRANCH" --jq '.[0].number // empty'
}

commit_all() {
  git -C "$CLONE" add -A
  git -C "$CLONE" -c user.name="gitgud evals" -c user.email="evals@example.invalid" \
    commit -q -m "$1"
}

# Close open pull requests, then push a fresh main with the base shop and the review skills from
# this checkout of gitgud. Branches are not deleted: the scenario's branch is force-pushed anew.
reset_repo() {
  local pr
  for pr in $(gh_api "repos/$TEST_REPO/pulls?state=open&per_page=100" --jq '.[].number'); do
    gh_api -X PATCH "repos/$TEST_REPO/pulls/$pr" -f state=closed --silent
  done
  rm -rf "$CLONE"
  mkdir -p "$CLONE"
  git -C "$CLONE" init -q -b main
  git -C "$CLONE" remote add origin "$REMOTE_URL"
  cp -R "$FIXTURE/base/." "$CLONE/"
  mkdir -p "$CLONE/.agents/skills" "$CLONE/.claude"
  cp -R "$REPO_ROOT/skills/quick-read-only-review" "$REPO_ROOT/skills/quick-review-posting" \
    "$CLONE/.agents/skills/"
  ln -s ../.agents/skills "$CLONE/.claude/skills"
  commit_all "Add the shop"
  git -C "$CLONE" push -q -f origin main
}

# Copy a fixture step over the checkout and commit it.
apply_step() {
  cp -R "$FIXTURE/steps/$1/." "$CLONE/"
  commit_all "$2"
}

# The discounts branch with its three commits, pushed.
push_feature_branch() {
  git -C "$CLONE" checkout -q -b "$BRANCH"
  apply_step 01-discount-codes "Add discount codes"
  apply_step 02-redeem-codes "Redeem each discount code once per customer"
  apply_step 03-load-discounts "Load discounts from the pricing service"
  git -C "$CLONE" push -q -f -u origin "$BRANCH"
}

# Open a pull request from the discounts branch into main and print its number.
open_pull_request() {
  if [ "$DRY_RUN" = 1 ]; then return 0; fi
  local pr try
  for try in 1 2 3 4 5; do
    pr=$(open_pull_number)
    if [ -n "$pr" ]; then echo "$pr"; return 0; fi
    gh api "repos/$TEST_REPO/pulls" -f title="Add discount codes" -f head="$BRANCH" -f base=main \
      -f body="Discount codes, redeeming them, and loading them from the pricing service." \
      --jq .number && return 0
    echo "opening the pull request failed, try $try of 5" >&2
    sleep $((try * 5))
  done
  return 1
}

# Post a comment on a pull request from a file.
post_comment() {
  if [ "$DRY_RUN" = 1 ]; then return 0; fi
  local before try
  before=$(gh_api "repos/$TEST_REPO/issues/$1/comments" --jq length)
  for try in 1 2 3 4 5; do
    gh api "repos/$TEST_REPO/issues/$1/comments" -F body=@"$2" --silent && return 0
    sleep $((try * 5))
    [ "$(gh_api "repos/$TEST_REPO/issues/$1/comments" --jq length)" -gt "$before" ] && return 0
    echo "posting the comment failed, try $try of 5" >&2
  done
  return 1
}

short_head() {
  git -C "$CLONE" rev-parse --short HEAD
}

done_message() {
  echo
  echo "Ready. Start a fresh agent session in: $CLONE"
}
