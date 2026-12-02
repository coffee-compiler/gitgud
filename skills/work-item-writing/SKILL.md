---
name: work-item-writing
description: >
  Write the title and description of a GitLab work item.
  Use when writing a new work item, or when the user asks to edit an existing work item's text.
  Do not rewrite a work item the user did not ask to change.
---

# Writing a work item

This skill is how to write a work item's title and description. It also covers the comments described under Comments. Creating the work item in GitLab is the git-workflow skill.

Keep every part as short as it can be without dropping something that matters. Prefer wording that stays true when the implementation changes, unless a specific detail is the requirement. State the goal. Finding the solution is part of doing the work item.

## When to apply the rules for how work items are written

### New work item

Follow the rules for how work items are written for every **new** work item you write.

### Editing an existing work item

Follow these rules only when the user asks to edit its text, or confirms a suggestion to rewrite it. Change the part they asked for.

A required section is missing when the description has no Functional Context and no Technical Context, or it has no Task Description, or it has no Acceptance Criteria. Judge that by the content, not by the heading text. A heading spelled differently, such as `Acceptance criteria`, or `Description` for the task, still counts as that section.

When a required section is still missing, name it and ask whether to rewrite the work item to these rules. Wait for the answer before changing anything they did not ask to change. After they confirm, rewrite the title and the description. Move text that fits no section, such as a decision, a test note, or other context, into a comment (see Comments). Delete nothing unless the user agrees.

While implementing a work item, do not suggest a rewrite, and change its text only when the user asks for it.

Do not invent context. When you cannot write at least one context section from what the user told you and what you can see in the project, ask the user.

## Title

About five words, and never more than ten. Summarize what needs to be done. The detail belongs in the description.

## Description

Write the description in markdown. Use these headings, in this order:

```
## Functional Context
## Technical Context
## Task Description
## Out of Scope
## Acceptance Criteria
```

At least one of Functional Context and Technical Context is required. Leave the other out when it has nothing of its own to say. Task Description is required. Out of Scope is optional: add it when something a reader could expect to be included is not part of the work item, and leave it out otherwise. Acceptance Criteria is required and always last.

### Functional Context and Technical Context

Each section is one to five sentences.

Functional Context says why the work item exists: the feature that is needed, or the bug that occurred. It stays free of technicalities.

Technical Context holds technical facts that do not fit Functional Context, or that are the only reason the work item exists. It is the current state of the project and how the code is written or works. Example: a library is outdated and has a security issue.

These sections state what is true. What needs to be done belongs in Task Description.

### Task Description

Say what needs to be done, as prose or as a todo list, whichever fits.

State the goal from the user's point of view, or from the developer's when the work is technical. Leave out the solution.

Describe the behavior the user or the developer should get. Leave out file names, line numbers, function names, and numbers such as a duration, unless that detail is the requirement.

Bad: In album.ts lines 234-345 there is a function called layoutAlbums. It fades each photo in a photo frame from black over 100ms. Change that to 300ms so it feels smoother.

Good: When a user opens an album, the images appear almost immediately. Make this smoother.

### Out of Scope

One exclusion is plain text of one or two sentences. Several exclusions are a bullet each, one or two sentences per bullet.

### Acceptance Criteria

A checklist, one `- [ ]` item per criterion. Each criterion is at most one or two sentences.

Write each one so a developer and a non-technical customer can both check it. Make it no more technical than Functional Context, and less technical than Technical Context and the Task Description.

Leave out a point that another section already makes. When a sentence in the Task Description is really a check for done, keep it in the Acceptance Criteria and drop it from the Task Description.

## Comments

A comment is only for context that fits none of the sections above. It is not part of the description. That context includes:

- A decision the user made, or that you made with the user, and why, from the state of the project. Call it a decision only after the user confirmed it. Until then, write it as a recommendation.
- A specific test that can show the work item is done.
- Other context that fits no section.

Skip the comment when you have nothing that belongs there. When GitLab is not authorized, give this comment text with the title and description for the user to paste.
