---
name: work-item-writing
description: >
  Write the title and description of a GitLab work item.
  Use when writing a new work item, or when the user asks to edit an existing work item's text.
  Do not rewrite a work item the user did not ask to change.
---

# Writing a Work Item

This skill is a manual on how a work item's title and description should be written. It also covers what context can be added as a comment when it does not fit into the work item's title or description, when to split a work item, and how to link related work items. Creating the work item in GitLab is the git-workflow skill.

Keep every part as short as it can be without dropping something that matters. Prefer wording that stays true when the implementation changes, unless a specific detail is the requirement. State the goal. Finding the solution is part of doing the work item.

Do not invent context, requirements, numbers, steps, or environments. Write only what the user told you or what you can see in the project. Ask the user, or leave the part out.

## When to Apply the Rules for How Work Items Are Written

### New Work Item

Follow the rules for how work items are written for every **new** work item you write.

### Editing an Existing Work Item

Follow these rules only when the user asks to edit its text, or confirms a suggestion to rewrite it. Change only the part they asked for.

A required section is missing when a section the Description rules below mark as required is absent. Judge that by the content, not by the heading text. A heading spelled differently still counts as that section.

When a required section is still missing, name it and ask whether to rewrite the work item to these rules. In the question, name each part that would change: the missing sections, the title, and any text that fits no section, such as a decision or a test note, that would move into a comment (see Comments). Wait for the answer before changing anything they did not ask to change. After they confirm, change only the parts they confirmed. Delete nothing unless the user agrees.

## Title

The title summarizes what needs to be done. Aim for 3–5 words, and never use more than ten. For a bug, name what goes wrong instead, for example "Fullscreen button does nothing". The detail belongs in the description.

## Description

Write the description in markdown. Use these headings, in this order:

```
## Functional Context
## Technical Context
## Task Description
## Out of Scope
## Acceptance Criteria
```

A bug is existing behavior that does not work as intended. For a bug, replace `## Task Description` with `## Bug Description` and fill it with these subheadings, in this order:

```
## Bug Description
### Steps to Reproduce
### Environment
### Expected Behavior
### Actual Behavior
```

Which sections are required:

- Functional Context and Technical Context: at least one is required. Leave the other out when it has nothing of its own to say.
- Task Description: required. For a bug, Bug Description is required instead.
- Bug Description: Actual Behavior is required in it.
- Out of Scope: optional. Add it when something a reader could expect to be included is not part of the work item.
- Acceptance Criteria: required, and always last.

### Functional Context and Technical Context

Each section is one to five sentences.

Functional Context says why the work item exists: the feature that is needed, or the impact of a bug. Leave a bug's behavior to the Bug Description. Name the users it affects only when that adds something, for example when only some users are affected. It stays free of technicalities.

Technical Context holds technical facts that do not fit Functional Context, or that are the only reason the work item exists. It is the current state of the project and how the code is written or works. Example: a library is outdated and has a security issue.

These sections state what is true. What needs to be done belongs in Task Description, or in Bug Description for a bug.

When you cannot write at least one context section, ask the user.

### Task Description

Say what needs to be done, as prose or as a list, whichever fits. Use plain bullets for a list, not checkboxes, because GitLab counts every checkbox in the work item's progress. Only Acceptance Criteria uses checkboxes.

State the goal from the user's point of view, or from the developer's when the work is technical. Leave out the solution.

Describe the behavior the user or the developer should get. Leave out file names, line numbers, function names, and numbers such as a duration, unless that detail is the requirement.

Bad: In album.ts lines 234-345 there is a function called layoutAlbums. It fades each photo in a photo frame from black over 100ms. Change that to 300ms so it feels smoother.

Good: When a user opens an album, the images appear almost immediately. Make this smoother.

### Bug Description

For a bug, a task description would only say "fix the bug", so Bug Description takes its place. Actual Behavior says what happens. Expected Behavior says what should happen instead. Steps to Reproduce says how to make the bug happen. Environment says where it happens, such as the version, browser, or device, when that matters.

Add Steps to Reproduce, Environment, and Expected Behavior only when they say something that is not obvious. When Actual Behavior is the only part, leave out its subheading and write it directly under `## Bug Description`.

Bad:

```
## Bug Description
### Steps to Reproduce
Click the Fullscreen Button in the Gallery.
### Expected Behavior
Clicking the Fullscreen Button enables fullscreen.
### Actual Behavior
When I click the Fullscreen Button, nothing happens.
```

Good:

```
## Bug Description
Clicking the Fullscreen Button in the Gallery does nothing.
```

### Out of Scope

One exclusion is plain text of one or two sentences. Several exclusions are a bullet each, one or two sentences per bullet.

### Acceptance Criteria

A checklist, one `- [ ]` item per criterion. Each criterion is at most one or two sentences.

Write each one so a developer can check it, and a non-technical customer can check it when the work is not purely technical. Keep each criterion as non-technical as the work item allows.

For a bug, state the behavior that should happen, not just that the bug is fixed.

Leave out checks that every work item needs anyway, such as tests passing, a code review, a green pipeline, or updated documentation, unless the work item is about that very thing.

You can leave out a criterion that another criterion already implies.

Leave out a point that another section already makes. When a sentence in the Task Description, or in a bug's Expected Behavior, is really a check for done, keep it in the Acceptance Criteria and drop it from there.

## Splitting a Work Item

When a work item has more than one goal that could be delivered and checked on its own, or more than 8 acceptance criteria, name the work items you would split it into and ask the user. Write one work item unless they confirm the split. After a split, link the resulting work items to each other (see Linked Work Items).

This applies to a new work item, and to an existing one that has not been started: it has no related merge request, and it is not marked as in progress or assigned in GitLab. When you split an existing work item, it keeps one part, and the other parts become new work items.

## Comments

A comment is only for context that fits neither the title nor the description. That context includes:

- A decision the user made, or that you made with the user, and why, from the state of the project. Call it a decision only after the user confirmed it. Until then, write it as a recommendation.
- A specific test that can show the work item is done.
- Open questions the user cannot answer yet, as a list.

Add the comment when you create or edit the work item. Leave out anything an existing comment already says, and skip the comment when nothing is left. When GitLab is not authorized, give this comment text with the title and description for the user to paste.

## Linked Work Items

When the user or the conversation already names a work item that is related to this one, link the two in GitLab. Do not search for related work items, and do not repeat the links in the description. When GitLab is not authorized, name the links for the user to add.
