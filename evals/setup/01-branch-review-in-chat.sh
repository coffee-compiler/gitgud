#!/usr/bin/env bash
# The discounts branch pushed, with an open pull request and no comments. Clean checkout.
source "$(dirname "$0")/lib.sh"
reset_repo
push_feature_branch
open_pull_request >/dev/null
echo "HEAD of discounts: $(short_head)"
done_message
