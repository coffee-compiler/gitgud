---
name: work-item-writing
description: >
  Write the title, description, and comments of a GitLab work item.
  Use when writing a new work item, when the user asks to edit an existing work item's text,
  or when the user confirms a suggestion to rewrite one.
  While implementing a work item, do not suggest a rewrite, and change its text only when the user asks for it.
  Do not rewrite a work item the user did not ask to change.
---

# Writing a work item

This skill says what the title, the description, and the comments contain. Creating the work item in GitLab is the git-workflow skill.

Keep every part as short as it can be without dropping something that matters. Write it so it stays true when the implementation changes. State the goal. Finding the solution is part of doing the work item.

## When these rules apply

Follow them for every new work item.

For a work item that already exists, follow them only when the user asks to edit its text, or confirms a suggestion to rewrite it.

When the user asks to edit the text, change the part they asked for and follow these rules in that change. When a required section is still missing, name it and ask whether to rewrite the work item to these rules. Wait for the answer before changing anything they did not ask to change. After they confirm, rewrite the title and the description to these rules. Move text that fits no section, such as decisions, test notes, and other context, into a comment (see "Comments"). Delete nothing unless the user agrees.

While implementing a work item, do not suggest a rewrite, and change its text only when the user asks for it.

A required section is missing when the description has no functional context and no technical context, or it has no task, or it has no acceptance criteria. Judge that by the content, not by the heading text. A heading spelled differently, such as `Acceptance criteria`, or `Description` for the task, still counts as that section.

Do not invent context. When you cannot write at least one context section from what the user told you and what you can see in the project, ask the user.

## Title

About five words, and never more than ten. Summarize what needs to be done. The detail belongs in the description.

## Description

Write the description in markdown. Use these exact headings, in this order:

```
## Functional Context
## Technical Context
## Task description
## Out of scope
## Acceptance Criteria
```

Leave out `## Functional Context` or `## Technical Context` when you do not need that one. Leave out `## Out of scope` when nothing is excluded. `## Acceptance Criteria` stays, and it stays last.

### Functional Context and Technical Context

At least one of these two sections is required. Include the other when it has something of its own to say. Each section is one to five sentences.

`Functional Context` says why the work item exists: the feature that is needed, or the bug that occurred. It stays free of technicalities.

`Technical Context` holds technical facts that do not fit Functional Context, or that are the only reason the work item exists. It is the current state of the project and how the code is written or works. Example: a library is outdated and has a security issue.

These sections state what is true. What needs to be done belongs in Task description.

### Task description

Required. Say what needs to be done, as prose or as a todo list, whichever fits.

State the goal from the user's point of view, or from the developer's when the work is technical. Leave out the solution.

Write it so a different implementation does not make it stale. Leave out file names, line numbers, function names, and specific numbers, unless that number is itself the requirement.

Bad: In album.ts lines 234-345 there is a function called layoutAlbums. It fades each photo in a photo frame from black over 100ms. Change that to 300ms so it feels smoother.

Good: When a user opens an album, the images appear almost immediately. Make this smoother.

### Out of scope

Optional. Add it when something a reader could expect to be included is not part of the work item.

One exclusion is plain text of one or two sentences. Several exclusions are a bullet each, one or two sentences per bullet.

### Acceptance Criteria

Required, and always the last section. A checklist, one `- [ ]` item per criterion. Each criterion is at most one or two sentences.

Write each one so a developer and a non-technical customer can both check it. Keep them less technical than the context and the task description.

Leave out a point that another section already makes. When a sentence in the task description is really a check for done, keep it here and drop it from the task description.

## Comments

When you have context that fits none of the sections above, add it as a comment on the work item. That includes:

- A decision the user made, or that you made with the user, and why, from the state of the project. Call it a decision only after the user confirmed it. Until then it is a recommendation.
- Tests that can show the work item is done, when you have specific ones.

Leave those out of the description. Skip the comment when you have nothing that belongs there.
