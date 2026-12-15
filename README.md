# gitgud

Agent skills for day-to-day development work: tracking work items, branches and commits,
reviewing changes, and writing stable tests. This repo is where they are developed.

## Skills

### Work items and branches

| Skill | What it is for | Works with | State |
|---|---|---|---|
| [`work-item`](skills/work-item/SKILL.md) | Finding, creating and editing work items, and the gate before changing files | GitLab | Beta |
| [`work-item-branch`](skills/work-item-branch/SKILL.md) | Finding, naming, creating and updating the branch of a work item | GitLab | Beta |
| [`commit-and-merge-request`](skills/commit-and-merge-request/SKILL.md) | Commit messages, pushing and opening merge requests | GitLab | Beta |
| [`gitlab-access`](skills/gitlab-access/SKILL.md) | What to do when GitLab is not authorized | GitLab | Beta |
| [`branch-switch-safety`](skills/branch-switch-safety/SKILL.md) | Protecting uncommitted changes and local commits on `main` when branches change | Any git repository | Beta |
| [`run-issue`](skills/run-issue/SKILL.md) | Plan one issue interactively, post a review per commit, and review and merge the PR or MR | GitLab, GitHub | Beta |
| [`run-queues`](skills/run-queues/SKILL.md) | Plan ordered issue queues interactively, run independent issues in parallel, and review and merge each PR or MR | GitLab, GitHub | Beta |

### Writing

| Skill | What it is for | Works with | State |
|---|---|---|---|
| [`work-item-writing`](skills/work-item-writing/SKILL.md) | Writing the title, description and comments of a work item or issue | GitLab, GitHub | Stable |

### Reviews

| Skill | What it is for | Works with | State |
|---|---|---|---|
| [`quick-read-only-review`](skills/quick-read-only-review/SKILL.md) | How a quick read-only review of code changes is done and formatted | Any git repository | Beta |
| [`quick-review-posting`](skills/quick-review-posting/SKILL.md) | Posting a quick read-only review when an agent creates or pushes to a merge request or pull request, for re-reviews after a posted review, and on request | GitLab, GitHub | Beta |

### Testing

| Skill | What it is for | Works with | State |
|---|---|---|---|
| [`stable-tests`](skills/stable-tests/SKILL.md) | Writing tests that do not flake, and fixing those that do | Playwright, vitest | Beta |

### States

- **Stable**: in use for a while, no known gaps.
- **Beta**: usable, but recently added and not well tested yet.

States are updated in the same change that changes a skill's maturity.

## Using it in another project

### Prerequisites

- **GitLab workflow**: a git repository pushed to GitLab, and a GitLab MCP server connected to the
  agent with access to that project. `branch-switch-safety` and `work-item-writing` work without
  GitLab.
- **Reviews**: a git repository. To post reviews on merge requests or pull requests, the agent needs
  access to GitLab or GitHub.
- **Testing**: a project that uses Playwright or vitest.

### Installing

Install the skills with the [skills CLI](https://github.com/vercel-labs/skills), which needs
Node.js for `npx`, or copy the skill folders by hand into the project's `.agents/skills/`. Pick
the groups that fit the project, or combine their `--skill` options into one command.

GitLab workflow (work items, branches, commits and merge requests):

```sh
npx skills add coffee-compiler/gitgud --skill work-item --skill work-item-branch \
  --skill commit-and-merge-request --skill gitlab-access --skill branch-switch-safety \
  --skill work-item-writing --copy
```

`work-item-writing` also works on its own, for example for GitHub issues.

Reviews:

```sh
npx skills add coffee-compiler/gitgud --skill quick-read-only-review --skill quick-review-posting --copy
```

Both issue workflows require a separately installed Ponytail review skill and access to edit
issues, push branches, and merge pull or merge requests.

For a single issue, use `$run-issue 101` with your issue number. This workflow also
posts a Quick review after every commit.

```sh
npx skills add coffee-compiler/gitgud --skill run-issue --skill work-item-writing \
  --skill quick-read-only-review --skill quick-review-posting --copy
```

For ordered queues, use `$run-queues` followed by one ordered list per queue.

```sh
npx skills add coffee-compiler/gitgud --skill run-queues --skill work-item-writing --skill quick-read-only-review --copy
```

Testing:

```sh
npx skills add coffee-compiler/gitgud --skill stable-tests --copy
```

The CLI copies the skills from `main` into the project's `.agents/skills/` and records the commit
in `skills-lock.json`. Commit them with `skills-lock.json`, so the skills also work in cloud
sessions. `npx skills update` moves them to the newest commit on `main`.

`.agents/skills/` keeps the skills in one place that is not tied to a single agent. An agent that
loads skills from another folder, such as Claude Code from `.claude/skills/`, can use them through
a symlink. If the project has no `.claude/skills/` folder yet, link the whole folder:

```sh
mkdir -p .claude && ln -s ../.agents/skills .claude/skills
```

If `.claude/skills/` already exists, link each skill on its own instead, for example:

```sh
ln -s ../../.agents/skills/stable-tests .claude/skills/stable-tests
```

## License

[MIT](LICENSE)
