#!/usr/bin/env bash
# The product page with a name field, whose save button Tab skips in WebKit on macOS.
source "$(dirname "$0")/lib-local.sh"
require_macos
create_app 17-skipped-save-button
commit_app
done_message
