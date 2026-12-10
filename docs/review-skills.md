# Review skills: goals and decisions

What `quick-read-only-review` and `quick-review-posting` are meant to achieve, and why their rules
are the way they are. Read this before changing either skill, so a change keeps to these goals or
changes them on purpose.

## Goals

- **Find errors early.** A quick review gives feedback right after code changes, so errors are
  fixed before more work builds on them. This is why every push to a merge request or pull request
  gets a review, even when several pushes come in a row.
- **Read only.** A quick review reads the code and changes nothing: it runs nothing, tests nothing,
  and never commits or pushes. What reading cannot settle is listed as a potential finding, with the
  testing it needs.
- **Findings can be followed.** Every finding keeps its ID across reviews of the branch, and IDs
  only count up. Each later review says what became of earlier findings, until each is closed:
  fixed, left unchanged on purpose, or not an issue.
- **Readers can trust what a review says.** Each review says which code it read: up to which
  commit, which commits for a CHANGES review, and whether uncommitted changes were included. A
  draft is checked against the code before it is given, and a finding that turns out wrong is left
  out.
- **Simple rules.** The skills are read by different agents and models. A rule that needs a long
  explanation is a sign that the behavior should be simpler. Each rule has one place.

## Two skills

`quick-read-only-review` says how a review is done and formatted. `quick-review-posting` says when
a review is posted on a merge request or pull request. They are split so posting stays optional:
installing `quick-review-posting` is the choice to get reviews posted without asking. Rules about
posting live only in `quick-review-posting`, and neither skill names the other, so the review
skill works on its own.

## Decisions

- **Each review is given in one place.** A review in the chat reads the code as it is in the
  checkout. A posted review reads only the pushed commits, so readers of the merge request or pull
  request see a review of the code they can see. Findings from chat reviews reach a posted review
  once: as a finding if the pushed code still has the issue, as fixed under Previous findings
  with a short description if the issue was in pushed code and is fixed now, or by ID only in a
  `Fixed locally:` line if it was fixed before its code was pushed. An issue that never reached the
  repository is not described, because readers could not find it in the code. Findings about code
  that is not pushed yet wait until it is.
- **Only quick reviews count.** Earlier reviews are quick reviews, recognized by their AI Quick
  Review heading. Reviews of other kinds, from people or other tools, do not give IDs or previous
  findings.
- **A CHANGES review covers only the branch's own changes.** Changes that came from the base
  through a merge or rebase are left out, and a push that only merges or rebases gets no review. A
  posted CHANGES review starts from the last posted review, so no pushed commit goes unreviewed on
  the merge request or pull request.
- **A re-review follows the last quick review of the session.** "Re review" gives a quick review
  only when this session's last review of the branch was one, and in the same place: in the chat,
  or posted. After a review of another kind, or with no review in the session, it is left to the
  agent.
- **On the default branch, only this session's changes are reviewed.** The agent cannot tell which
  other commits or uncommitted changes on the default branch belong to the request, so it asks
  instead of guessing.

## Known limits

These are accepted, not open problems:

- After a long conversation is summarized, the agent may no longer know that a quick review was
  given, and a re-review becomes a review of another kind. A fallback was decided against, because
  a lost review and no review look the same to the agent.
- Findings about code that is never pushed leave gaps in the IDs on the merge request or pull
  request. So does a chat finding that a later chat review states as not an issue before anything
  is posted, because it is neither still in the pushed code nor fixed.
- Two sessions reviewing the same branch in the chat can give the same ID to different findings.
- Whether a finding is the same as an earlier one is up to the agent's judgement.
- A review can only name commits as the point it reviewed up to, so uncommitted changes it read
  are read again by the next review once they are committed.

## History

The decisions behind the current rules are recorded on issue #32 and pull request #33. Testing the
skills with repeatable scenarios is planned in issue #34.
