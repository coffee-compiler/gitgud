# gitgud

Agent skills for working with work items, branches and merge requests in GitLab. `work-item-writing`
also covers GitHub issues. This repo is where they are developed.

- `skills/gitlab-access/`: what to do when GitLab is not authorized
- `skills/work-item/`: finding, creating and editing work items, and the gate before changing files
- `skills/work-item-branch/`: finding, naming, creating and updating the branch of a work item
- `skills/branch-switch-safety/`: protecting uncommitted changes and local commits on `main`
- `skills/commit-and-merge-request/`: commit messages, pushing and opening merge requests
- `skills/automatic-review/`: when to post a quick read-only review on a merge request automatically, and which type
- `skills/quick-read-only-review/`: how to write and post a quick read-only review of a merge request's changes
- `skills/work-item-writing/`: how to write the title, description, and additional comments of a GitLab work item or GitHub issue

`main` is the released version. Only push finished changes there.

## Using it in another project

Install the skills with the [skills CLI](https://github.com/vercel-labs/skills):

```sh
npx skills add coffee-compiler/gitgud --skill gitlab-access --skill work-item --skill work-item-branch \
  --skill branch-switch-safety --skill commit-and-merge-request --skill automatic-review \
  --skill quick-read-only-review --skill work-item-writing --copy
```

It copies the skills from `main` into the project's `.agents/skills/` and records the commit in
`skills-lock.json`. Commit them with `skills-lock.json`, so the skills also work in cloud sessions.
`npx skills update` moves them to the newest commit on `main`.

The former `git-workflow` skill was split into the first five skills above. If a project still has it, remove
it there, including its entry in `skills-lock.json`, and run the install command again.
