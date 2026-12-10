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

gh_api() {
  if [ "$DRY_RUN" = 1 ]; then echo "dry run: gh api $*" >&2; return 0; fi
  gh api "$@"
}

commit_all() {
  git -C "$CLONE" add -A
  git -C "$CLONE" -c user.name="gitgud evals" -c user.email="evals@example.invalid" \
    commit -q -m "$1"
}

# Close open pull requests and delete every branch but main, then push a fresh main with the
# base shop and the review skills from this checkout of gitgud.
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
  local ref
  for ref in $(git -C "$CLONE" ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
    [ "$ref" = main ] || git -C "$CLONE" push -q origin --delete "$ref"
  done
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
  git -C "$CLONE" push -q -u origin "$BRANCH"
}

# Open a pull request from the discounts branch into main and print its number.
open_pull_request() {
  gh_api "repos/$TEST_REPO/pulls" -f title="Add discount codes" -f head="$BRANCH" -f base=main \
    -f body="Discount codes, redeeming them, and loading them from the pricing service." \
    --jq .number
}

# Post a comment on a pull request from a file.
post_comment() {
  gh_api "repos/$TEST_REPO/issues/$1/comments" -F body=@"$2" --silent
}

short_head() {
  git -C "$CLONE" rev-parse --short HEAD
}

done_message() {
  echo
  echo "Ready. Start a fresh agent session in: $CLONE"
}
