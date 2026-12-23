#!/usr/bin/env bash
# The product page as it is, without a test for inserting twice. Between the turns,
# 13-own-test-turns-flaky.between.sh makes the test the agent wrote fail now and then.
source "$(dirname "$0")/lib-local.sh"
create_app 13-own-test-turns-flaky
commit_app
done_message
