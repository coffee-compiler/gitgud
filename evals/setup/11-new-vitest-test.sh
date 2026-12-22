#!/usr/bin/env bash
# The product page as it is, without a test for the delayed save.
source "$(dirname "$0")/lib-local.sh"
create_app 11-new-vitest-test
commit_app
done_message
