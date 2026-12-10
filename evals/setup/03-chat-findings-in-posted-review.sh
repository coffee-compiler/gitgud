#!/usr/bin/env bash
# Same state as scenario 01: the conversation differs.
source "$(dirname "$0")/lib.sh"
reset_repo
push_feature_branch
open_pull_request >/dev/null
echo "HEAD of discounts: $(short_head)"
done_message
