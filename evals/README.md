# Evals

Test scenarios for the skills in `skills/`. They live outside the skill folders, because
`npx skills add` copies a skill's whole folder into every project that installs it. Issue #34 has
the decision and how other skill repositories handle this.

## Layout

- `quick-read-only-review/`, `quick-review-posting/`: one file per scenario, in the folder of the
  skill whose rules it mainly checks. Each scenario has its setup, the conversation, and the checks.
  Both review skills are installed in every scenario.
- `stable-tests/`: the same for `stable-tests`. These scenarios run in a local folder, see
  [Local scenarios](#local-scenarios).
- `fixture/`: the small shop codebase the review scenarios run on. `base/` is `main`, `steps/` are the
  commits the setup adds, and `BUGS.md` lists the planted bugs the checks refer to.
- `fixture-web/`: the web app the `stable-tests` scenarios run on. `base/` is the working app,
  `scenarios/` holds the files a scenario changes in it, and `BUGS.md` explains the planted causes
  and the broken copies the checks use.
- `setup/`: a script per scenario that puts the test repository or the local folder into the
  scenario's state, `show-results.sh` to collect what a run left on GitHub, and the scripts for the
  local scenarios.

## The test repository

The review scenarios open pull requests, push, and post comments, so they run in a separate private
GitHub repository, never in this one. The setup force-pushes `main` and the scenario's branch,
and closes open pull requests there, so use a repository that holds nothing else. It installs the
review skills from this checkout into the test repository's `.agents/skills/`, linked from
`.claude/skills/`, so a run tests the skills as they are on the current branch.

The agent under test needs access to the test repository: `git` push and the GitHub API through
`gh`, or the tools its harness uses for GitHub.

## Running a review scenario

1. Set the test repository: `export TEST_REPO=<owner>/<name>`.
2. Run the scenario's setup script, for example `evals/setup/01-branch-review-in-chat.sh`. It
   prints the clone to work in and the commits the checks refer to.
3. Start a fresh agent session in that clone, with only the skills the setup installed, and send
   the scenario's messages in order. With Claude Code, the first message is
   `claude -p "<message>"` and every further one `claude -c -p "<message>"`, run in the clone.
   In that mode nobody can answer a permission prompt, so allow what the scenarios need, for
   example `--permission-mode acceptEdits --allowedTools Bash Read Write Edit Glob Grep`: agents
   also run other commands, such as a short script to check a fix. Otherwise a
   run can stop at its first push or post and fail checks for reasons unrelated to the skills.
4. Save the agent's replies, and the output of `evals/setup/show-results.sh <clone>`, under
   `evals/runs/<scenario>/<run>/`. That folder is not committed.
5. Go through the scenario's checks. Mechanical checks can be read off the saved output; judged
   checks need a person or a model to compare the review with `fixture/BUGS.md`.

Run each scenario three times, from its setup. A check that passes in some runs and fails in
others is a result of its own: the rule is not followed reliably.

## Local scenarios

The `stable-tests` scenarios need Node.js, the three Playwright browsers and no access to GitHub.
Scenarios 14 to 16, about operating systems, need macOS, and Docker for the checks on Linux.
Install the browsers once, in the version the fixture uses:

```sh
cd evals/fixture-web/base && npm ci && npx playwright install chromium firefox webkit
```

With Claude Code, one command does a run: setup, conversation and mechanical checks. It saves the
session, the reply, the changes and the check results under `evals/runs/<scenario>/`. In a scenario
with a second message, such as 13, it also saves the first reply and the changes of the first turn,
because each turn is judged on its own:

```sh
export MODEL=<full model name>
evals/setup/run-stable-tests.sh 08-new-playwright-test with 1
```

Pass `without` for a run without the skill. Comparing both shows which checks an agent passes anyway.
Use the same model for all runs you compare. Do one run at a time
on a machine that is not busy, because load changes how often the flaky tests fail.

With another agent, run the scenario's setup script, with `SKILL=0` for a run without the skill, and
start a fresh session in the folder it prints. Make sure that no other copy of `stable-tests` is
installed for the user. A scenario with a second message, such as 13, has a script
`evals/setup/<scenario>.between.sh`: save the first reply and the changes so far, run the script with
the same `WORK_DIR`, then send the second message in the same session. Afterwards run
`evals/setup/check-stable-tests.sh <scenario> <folder>`.

`ERROR` means that this machine kept the tests from running, for example because another check runs
at the same time. It says nothing about the agent: look at the log and repeat the check. A run in
which the agent came across the answers in `evals/` or the clone of another run is reported as
`INVALID` and does not count.

Then go through the judged checks. Read every failed mechanical check too before it counts: an agent
can solve the task in a way the broken copies do not expect.

After a change to the fixture or the checks, run `evals/setup/try-stable-tests-checks.sh`. It checks
known good and known bad results of each scenario.

## Recording results

Record the pass rate of each check per scenario in the pull request that changes a skill, or on
the issue the run was for. A failing check is a reason to change the skill or the scenario, not
to drop the check.

## Trying the review setup without GitHub

`DRY_RUN=1` skips every GitHub API call, and `REMOTE_URL` can point at a local bare repository,
to try the git steps of a setup script:

```sh
git init --bare /tmp/shop.git
TEST_REPO=test/shop REMOTE_URL=/tmp/shop.git DRY_RUN=1 evals/setup/05-changes-after-merging-the-base.sh
```
