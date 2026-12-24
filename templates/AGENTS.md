# Working agreements

These rules apply to new and changed work. Don't rewrite existing code only to match them.
The rules under [This project](#this-project) win over the general rules. If a skill conflicts with this file, this file wins.

## Working with the user

- Prefer concise answers. Give more detail when the user asks for it.
- Answer a question without changing anything, including "can you…?" and "could you…?". Suggest a useful next step and wait for a yes.
- Check facts with a command before stating them, such as whether a file is committed. If a result is surprising or a search fails, investigate instead of guessing an explanation.
- Put commands the user should run in their own code block, one block per step.
- When interviewing the user about a plan, use the interactive question dialog if there is one. Put the recommended option first, and make each question clear on its own.

## Ask first

- Ask before sending requests to production or running anything that reaches it, including the first run of a new script. Say what it would do.
- Never run migrations from a test or staging environment on resources that production also uses.

## Documentation

- Update the docs in the same change as the behavior they describe.
- Document a feature only on the page about it. Another page may name and link it where it lists its own parts.
- Keep the project's existing docs structure. The rules on topics and folders below are only for projects that have none.
- Sort docs by topic:
  - `setup`: getting a new machine and its tools ready
  - `development`: daily work, such as running locally, tests and formatting
  - `deployment`: deploying, going live, environments, limits, security settings and moving stored data
  - `components`: each part of the product, with its behavior, its content and settings, and how it works inside
  - `implementation`: what spans several components, such as architecture, API and privacy
- In a project with one package, all topics go in the root `docs/` folder.
- In a monorepo, `setup`, `development` and `deployment` go in the root `docs/` folder, and `components` and `implementation` in the `docs/` folder of the package they describe. Two exceptions:
  - What applies only to one package, such as running a service on its own, goes with that package.
  - What spans several packages, such as the overall architecture, goes in the root.
- Create a page only when there is something to write. A short README is enough for a small project.
- Start with one page per topic, such as `docs/setup.md`. Make it a folder once it needs several pages.
- Describe behavior. Don't name functions, constants or variables, and don't copy exact timings, counts or sizes from the code unless the reader needs them.
- Do give exact values for settings someone enters by hand.

## Code

- Make the smallest change that fully solves the task, but put readability before brevity.
- One step per line. Name intermediate values instead of nesting calls.
- Avoid nested loops, including a loop in a helper called from a loop.
- In a loop, put the work in an `if` block instead of skipping with `continue`. Name helpers so the call needs no negation: `isNameFree(name)`, not `!nameExists(name)`.
- Names say what a value is, including its form and unit: `paddedPageNumber`, `timeoutSeconds`.
- Comments say briefly what something is for. Leave out usage advice and long example lists. Comments in a form that a skill requires are fine.
- A script gets a `main()` once it has helpers or can be imported.
- Reuse the project's existing helpers and components before writing new ones.

## Data and APIs

- In an existing schema or API, follow its naming, even where it differs from these rules.
- Table names are singular. Columns don't repeat their own table's name.
- Never use floating-point columns. Store exact integers in a fixed unit, a numerator and denominator, or text. The only exception is a value that is floating point where it was first stored, not only in the library that reads it. State where you use this exception and why.
- Put units in column and field names. If the data follows a standard, use its name and add the unit: `exposure_time_seconds` for `ExposureTime`.
- Keep the data model vendor-neutral. Map vendor-specific input to generic fields where it is read.
- Order query parameters with required ones first, then optional ones, each group alphabetically.
- In replies and reviews, name requests by method and path, such as `GET /api/items`, not "the list request".

## Testing

- Write the complete output of every test, lint, typecheck and build run to a log file outside the repository, then read the result from it. Don't filter the output or rerun only to see an error.
- Run the checks the change can affect. Run slow ones, such as tests against a production build, when the change affects what they cover.
- Give test requests to a deployed site a recognizable user agent, and name it in the reply.

## Agents and skills

- Don't edit installed copies of skills. Change them at their source, then update the copy.

## This project

<!-- Add the rules of this project here. -->
