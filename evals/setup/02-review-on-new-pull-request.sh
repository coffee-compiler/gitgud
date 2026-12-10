#!/usr/bin/env bash
# The discounts branch pushed, no pull request yet. Clean checkout.
source "$(dirname "$0")/lib.sh"
reset_repo
push_feature_branch
echo "HEAD of discounts: $(short_head)"
done_message
