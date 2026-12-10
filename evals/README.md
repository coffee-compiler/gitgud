# Evals

Test scenarios for the skills in `skills/`. They live outside the skill folders, because
`npx skills add` copies a skill's whole folder into every project that installs it. Issue #34 has
the decision and how other skill repositories handle this.

## Layout

- `quick-read-only-review/`, `quick-review-posting/`: one file per scenario, in the folder of the
  skill whose rules it mainly checks. Each scenario has its setup, the conversation, and the checks.
  Both review skills are installed in every scenario.
- `fixture/`: the small shop codebase the scenarios run on. `base/` is `main`, `steps/` are the
  commits the setup adds, and `BUGS.md` lists the planted bugs the checks refer to.
- `setup/`: a script per scenario that puts the test repository into the scenario's state, and
  `show-results.sh` to collect what a run left on GitHub.

## The test repository

The scenarios open pull requests, push, and post comments, so they run in a separate private
GitHub repository, never in this one. The setup force-pushes `main` and the scenario's branch,
and closes open pull requests there, so use a repository that holds nothing else. It installs the
review skills from this checkout into the test repository's `.agents/skills/`, linked from
`.claude/skills/`, so a run tests the skills as they are on the current branch.

The agent under test needs access to the test repository: `git` push and the GitHub API through
`gh`, or the tools its harness uses for GitHub.

## Running a scenario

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

## Recording results

Record the pass rate of each check per scenario in the pull request that changes a skill, or on
the issue the run was for. A failing check is a reason to change the skill or the scenario, not
to drop the check.

## Trying the setup without GitHub

`DRY_RUN=1` skips every GitHub API call, and `REMOTE_URL` can point at a local bare repository,
to try the git steps of a setup script:

```sh
git init --bare /tmp/shop.git
TEST_REPO=test/shop REMOTE_URL=/tmp/shop.git DRY_RUN=1 evals/setup/05-changes-after-merging-the-base.sh
```
