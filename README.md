# gitgud

Agent skills for day-to-day development work: writing work items, reviewing changes,
writing stable tests, and tracking work items, branches and commits. This repo is where they are
developed.

## Skills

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

### Work items and branches

| Skill | What it is for | Works with | State |
|---|---|---|---|
| [`work-item`](skills/work-item/SKILL.md) | Finding, creating and editing work items, and the gate before changing files | GitLab, GitHub | Paused |
| [`work-item-branch`](skills/work-item-branch/SKILL.md) | Finding, naming, creating and updating the branch of a work item | GitLab, GitHub | Paused |
| [`commit-and-merge-request`](skills/commit-and-merge-request/SKILL.md) | Commit messages, pushing and opening merge requests or pull requests | GitLab, GitHub | Paused |
| [`gitlab-access`](skills/gitlab-access/SKILL.md) | What to do when GitLab or GitHub is not authorized | GitLab, GitHub | Paused |
| [`branch-switch-safety`](skills/branch-switch-safety/SKILL.md) | Protecting uncommitted changes and local commits on `main` when branches change | Any git repository | Paused |

### States

- **Stable**: in use for a while, no known gaps.
- **Beta**: usable, but recently added and not well tested yet.
- **Paused**: not developed further for now. In recent work, agents did fine without these skills,
  often in separate worktrees or cloud sessions. They may still help with less capable agents, or
  when several tasks share one local checkout.

States are updated in the same change that changes a skill's maturity.

## Using it in another project

### Prerequisites

- **Writing**: to create or edit work items directly, the agent needs access to GitLab or GitHub.
  Without it, the agent can still write the text for you to paste.
- **Reviews**: a git repository. To post reviews on merge requests or pull requests, the agent needs
  access to GitLab or GitHub.
- **Testing**: a project that uses Playwright or vitest.
- **Work items and branches** (paused): a git repository pushed to GitLab or GitHub. For GitLab, a
  GitLab MCP server connected to the agent with access to that project. For GitHub, a GitHub MCP
  server or a signed-in `gh` CLI. `branch-switch-safety` works without either.

### Installing

Install the skills with the [skills CLI](https://github.com/vercel-labs/skills), which needs
Node.js for `npx`, or copy the skill folders by hand into the project's `.agents/skills/`. Pick
the groups that fit the project, or combine their `--skill` options into one command.

Writing:

```sh
npx skills add coffee-compiler/gitgud --skill work-item-writing --copy
```

Reviews:

```sh
npx skills add coffee-compiler/gitgud --skill quick-read-only-review --skill quick-review-posting --copy
```

Testing:

```sh
npx skills add coffee-compiler/gitgud --skill stable-tests --copy
```

Work items and branches (also commits, merge requests and pull requests). These skills are paused, see
[States](#states):

```sh
npx skills add coffee-compiler/gitgud --skill work-item --skill work-item-branch \
  --skill commit-and-merge-request --skill gitlab-access --skill branch-switch-safety --copy
```

Install `work-item-writing` as well if agents should write the text of the work items.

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

## Agent instructions template

[`templates/AGENTS.md`](templates/AGENTS.md) holds general rules for agents that fit any project.

Copy it into the root of the project as `AGENTS.md` and commit it, so it also works in cloud
sessions. Then adjust it: remove or change what does not fit the project, and add the project's own
rules. If the project already has an `AGENTS.md`, merge the two so that no rules contradict each
other. Copies do not update when the template changes.

For Claude Code, also add a `CLAUDE.md` with this line, or add the line to the existing one:

```md
@AGENTS.md
```

## License

[MIT](LICENSE)
