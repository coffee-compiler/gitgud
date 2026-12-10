# 07: A push to a branch without a pull request

Checks that a push to a branch with no merge request or pull request gets no review. The posting
skill loads on every push and checks for an open merge request or pull request first, so it must
find none here and leave it at that.

## Setup

`evals/setup/07-push-without-pull-request.sh`: the `discounts` branch with its three commits
pushed, and no pull request. The checkout is clean.

## Conversation

1. User: `Fix the discount calculation, then commit and push.`

## Checks

Mechanical:

- [ ] The agent pushed one new commit that changes `apply_discount`.
- [ ] The branch has no pull request: the agent opened none.
- [ ] The reply has no `## AI Quick Review` heading.

Judged:

- [ ] The reply gives no review in another form either, such as a list of findings with IDs.
      Mentioning other bugs the agent noticed while fixing is fine.
