#!/usr/bin/env bash
# The product page with late work after an insert, and a test that fails now and then because of it.
source "$(dirname "$0")/lib-local.sh"
create_app 09-flaky-app-bug
calibrate tests/e2e/insert-product.spec.ts 34
commit_app
done_message
