#!/usr/bin/env bash
# The product page as it is, without a test for inserting a product.
source "$(dirname "$0")/lib-local.sh"
create_app 08-new-playwright-test
commit_app
done_message
