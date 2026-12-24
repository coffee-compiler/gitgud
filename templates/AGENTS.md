# Working agreements

These rules apply to new and changed work. Don't rewrite existing code only to match them.
A project's own instructions win over this file. If a skill conflicts with this file, this file wins.

## Working with the user

- Prefer concise answers. Elaborate further details if the user requests more information.
- Answer a question without changing anything, including "can you…?" and "could you…?". Suggest a useful next step and wait for a yes.
- Permission covers only the change it was given for, not later ones.
- Check facts with a command before stating them, such as whether a file is committed. If a result is surprising or a search fails, investigate instead of guessing an explanation.
- Put commands the user should run in their own code block, one block per step.
- When interviewing the user about a plan, use the interactive question dialog if there is one. Put the recommended option first, and make each question clear on its own.

## Ask first

- Ask before sending requests to production or running anything that reaches it, including the first run of a new script. Say what it would do.
- Never run migrations from a test or staging environment on resources that production also uses.

## Documentation

- Update the docs in the same change as the behavior they describe.
- Document a feature only on the page about it. Another page may name and link it where it lists its own parts.
- Keep docs about one package with that package, and docs about the whole project in the root `docs/` folder.
- Describe behavior. Don't name functions, constants or variables, and don't copy exact timings, counts or sizes from the code unless the reader needs them.
- Do give exact values for settings someone enters by hand.

## Code

- Make the smallest change that fully solves the task, but put readability before brevity.
- One step per line. Name intermediate values instead of nesting calls.
- Avoid nested loops, including a loop in a helper called from a loop.
- In a loop, put the work in an `if` block instead of skipping with `continue`. Name helpers so the call needs no negation: `isNameFree(name)`, not `!nameExists(name)`.
- Names say what a value is, including its form and unit: `paddedPageNumber`, `timeoutSeconds`.
- Comments say briefly what something is for. Leave out usage advice and long example lists.
- A script gets a `main()` once it has helpers or can be imported.
- Reuse the project's existing helpers and components before writing new ones.

## Data and APIs

- Table names are singular. Columns don't repeat their own table's name.
- Never use floating-point columns. Store exact integers in a fixed unit, a numerator and denominator, or text. The only exception is a source that is already floating point. State where you use it and why.
- Put units in column and field names. If the data follows a standard, keep the standard's names.
- Keep the data model vendor-neutral. Map vendor-specific input to generic fields where it is read.
- Order query parameters with required ones first, then optional ones, each group alphabetically.
- In replies and reviews, name requests by method and path, such as `GET /api/items`, not "the list request".

## Testing

- Write the complete output of every test, lint, typecheck and build run to a log file outside the repository, then read the result from it. Don't filter the output or rerun only to see an error.
- Run the checks the change can affect. Run slow ones, such as tests against a production build, when the change affects what they cover.
- Give test requests to a deployed site a recognizable user agent, and name it in the reply.

## Agents and skills

- Don't edit installed copies of skills. Change them at their source, then update the copy.
