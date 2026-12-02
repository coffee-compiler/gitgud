# gitgud

Agent skills for working with GitLab work items, branches and merge requests. This repo is where
they are developed.

- `skills/git-workflow/`: the workflow skill (Claude Code, Cursor and other agents)
- `skills/work-item-writing/`: how to write a work item's title, description, and comments

`main` is the released version. Only push finished changes there.

## Using it in another project

Install the skill with the [skills CLI](https://github.com/vercel-labs/skills):

```sh
npx skills add compiledcoffee-dev/gitgud --skill git-workflow --copy
```

It copies the skill from `main` into the project's `.agents/skills/` and records the commit in
`skills-lock.json`. Commit both, so the skill also works in cloud sessions. `npx skills update`
moves it to the newest commit on `main`.
