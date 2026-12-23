#!/usr/bin/env bash
# The product page with a summary, whose editor has the insert shortcut without its macOS key.
source "$(dirname "$0")/lib-local.sh"
require_macos
create_app 16-nested-editor-shortcut
commit_app
done_message
