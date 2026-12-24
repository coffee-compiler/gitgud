#!/usr/bin/env bash
# The app of 17, for a test that moves the cursor in the name field.
source "$(dirname "$0")/lib-local.sh"
require_macos
create_app 17-skipped-save-button
commit_app
done_message
