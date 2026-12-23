#!/usr/bin/env bash
# The product page, with a test of redo that presses a key the editor binds only on Windows and Linux.
source "$(dirname "$0")/lib-local.sh"
require_macos
create_app 14-redo-on-mac
commit_app
done_message
