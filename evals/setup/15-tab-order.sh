#!/usr/bin/env bash
# The product page as it is, without a test of the Tab order in the insert dialog.
source "$(dirname "$0")/lib-local.sh"
require_macos
create_app 15-tab-order
commit_app
done_message
