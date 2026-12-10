#!/usr/bin/env bash
# Same state as scenario 02: the agent opens the pull request itself.
source "$(dirname "$0")/lib.sh"
reset_repo
push_feature_branch
echo "HEAD of discounts: $(short_head)"
done_message
