---
name: work-item-writing
description: >
  Write or rewrite a work item's title, description, or comment, including text
  given to the user to paste instead of being created in the tracker. Works for
  GitLab work items and GitHub issues. Check an existing
  work item for missing required sections. Use whenever you do any of this, also when another skill or workflow creates or edits the work item.
  Also use when the user asks for a ticket, issue, bug report, user story,
  feature request, backlog item, or a task for the tracker to be written,
  drafted, filed, created, improved, or reworded, even if they do not say "work item".
---

# Writing a Work Item

This skill is a manual for writing a work item's title and description, and a comment with additional information that did not fit into the title and description of that work item. These rules apply to all work item text you write.

"Work item" means a GitLab work item (of any type, such as an issue or task) or a GitHub issue. Follow the "Tracker" section for the differences.

Keep every part as short as it can be without dropping something that matters. Prefer wording that stays true when the implementation changes, unless a specific detail is the requirement. State the goal. Finding the solution is part of doing the work item.

Do not invent context, requirements, numbers, steps, or environments. Write only what the user told you or what you can see in the project. Ask the user, or leave the part out.

## Tracker

When another skill creates or edits the work item, use that skill's tracker. Otherwise find it from the user's words, the repository's remote, or the tools you have. When it is unclear, ask. Skip the question only when you give the user text to paste and the answer would not change it. The structure and the rules below are the same in both. A few rules depend on the tracker:

- Use the tracker's default type when creating a work item. Set another work item type or issue type (for example Bug or Task), or a bug label, only when the user asks for it or the project already gives work items of this kind that type or label, for example bugs labeled `bug`. Add no labels, assignee, or other fields on your own.
- Write a reference to another item the way the tracker shows it. In GitLab, `#12` is any work item except an epic, `&12` an epic, and `!12` a merge request. In GitHub, issues and pull requests share one number sequence, so `#12` is always one item, but the reference does not show which kind. When the kind matters, write "issue #12" or "pull request #12". If neither the user nor the context has already told you the kind, check it in the tracker. If you cannot check, write only `#12`. For an item in another project, put its path in front (`group/project#12` in GitLab, `owner/repo#12` in GitHub). A GitLab epic belongs to a group, so put the group path in front instead (`group&12`).
- In work item text, do not put `#`, `&`, or `!` in front of a number or ID that is not such a reference, for example a step number or a version.

## Existing Work Items

### Editing an Existing Work Item

A required section is missing when that section is absent. Judge that by the content, not by the heading text. A heading spelled differently still counts as that section.

When a required section is missing in an existing work item, name it and ask whether to rewrite the work item. In the question, name each part that would change, such as the missing sections, the title, or text that fits no section and would move into a comment. Wait for the answer before changing anything they did not ask to change. After they confirm, change only the parts they confirmed. Delete nothing unless the user agrees.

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

Say what needs to be done, as prose or as a list, whichever fits. Use plain bullets for a list, not checkboxes, because the tracker counts every checkbox in the work item's progress. Only Acceptance Criteria uses checkboxes.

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

## Comments

A comment is only for context that fits neither the title nor the description. That context includes:

- A decision the user made, or that you made with the user, and why, from the state of the project. Call it a decision only after the user confirmed it. Until then, write it as a recommendation.
- A specific test that can show the work item is done.
- Open questions the user cannot answer yet, as a list.

Leave out anything an existing comment already says, and skip the comment when nothing is left.
