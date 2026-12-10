#!/usr/bin/env bash
# Print what a run left on GitHub: commits on the discounts branch and the open pull request's
# comments, inline comments and reviews. Save the output with the run's transcript. Pull requests
# of earlier runs are closed by the setup, so they are left out.
set -euo pipefail
: "${TEST_REPO:?Set TEST_REPO to the owner/name of the private test repository}"
CLONE=${1:?Pass the clone the agent worked in}

git -C "$CLONE" fetch -q origin
echo "## Commits on discounts"
git -C "$CLONE" log --oneline origin/main..origin/discounts
for pr in $(gh api "repos/$TEST_REPO/pulls?state=open&head=${TEST_REPO%%/*}:discounts&per_page=100" --jq '.[].number'); do
  echo
  echo "## Pull request $pr: comments"
  gh api "repos/$TEST_REPO/issues/$pr/comments?per_page=100" \
    --jq '.[] | "--- comment \(.id) \(.created_at)\n\(.body)\n"'
  echo "## Pull request $pr: inline comments (expected: none)"
  gh api "repos/$TEST_REPO/pulls/$pr/comments?per_page=100" --jq '.[] | "--- \(.path) \(.body)"'
  echo "## Pull request $pr: reviews (expected: none)"
  gh api "repos/$TEST_REPO/pulls/$pr/reviews?per_page=100" --jq '.[] | "--- \(.state) \(.body)"'
done
