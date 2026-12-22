#!/usr/bin/env bash
# The product page as it is, with a test that reads the save status too early now and then.
source "$(dirname "$0")/lib-local.sh"
create_app 10-flaky-test-mistake
calibrate tests/e2e/autosave.spec.ts 11
commit_app
done_message
