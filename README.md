# gitgud

Agent skills for working with GitLab work items, branches and merge requests. This repo is where
they are developed.

- `skills/git-workflow/`: the workflow skill (Claude Code, Cursor and other agents)
- `skills/automatic-review/`: how to write and post an automatic review on a merge request
- `skills/work-item-writing/`: how to write a work item's title, description, and additional comments

`main` is the released version. Only push finished changes there.

## Using it in another project

Install the skills with the [skills CLI](https://github.com/vercel-labs/skills):

```sh
npx skills add compiledcoffee-dev/gitgud --skill git-workflow --skill automatic-review --skill work-item-writing --copy
```

It copies the skills from `main` into the project's `.agents/skills/` and records the commit in
`skills-lock.json`. Commit them with `skills-lock.json`, so the skills also work in cloud sessions.
`npx skills update` moves them to the newest commit on `main`.
