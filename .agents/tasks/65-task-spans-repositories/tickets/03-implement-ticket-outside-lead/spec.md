# 03 — Implement a ticket outside the lead

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 03 of #65 |
| Blocked by | T02 |

## What to build

`implement-ticket` runs a ticket in the repository the ticket names, with that repository's local files,
checks and rules, while the task folder stays in the lead. A ticket outside the lead ends with two commits:
the work in its repository, then the boxes in the lead. `implement-task` gives each worker both places and
accepts a ticket only when both repositories show that state.

## Acceptance criteria

- [x] `implement-ticket` finds the task from either branch form and reads the task folder in the lead
  (FR 10).
- [x] `implement-ticket` works in the ticket's repository: its local files, both kinds of checks, its rules
  and its part of the delegation boundary (FR 5).
- [x] For a ticket outside the lead, Step 6 commits the work in the ticket's repository first. It then makes
  a commit in the lead with the progress box and the boxes of the ticket file (FR 4).
- [x] The skill says how a run sees a work commit that has no lead commit yet. Such a run makes the lead
  commit and nothing else.
- [x] A confirmed spec deviation of a ticket outside the lead lands in the lead commit.
- [x] A hand-off at a touchpoint leaves both repositories with nothing committed, staged or stashed.
- [x] `implement-task` lists the local files of every repository a ticket is in. Each brief names the skill,
  the ticket's repository and the lead (FR 6).
- [x] `implement-task` verifies a `done` in both repositories for a ticket outside the lead: one new work
  commit, a later lead commit with the box checked, and two clean trees apart from an `inbox.md`.
- [x] `worker-brief.md` tells a worker where its commands run and where the task folder is.
- [x] For a ticket in the lead, and for a task in one repository, both skills and the brief read as today:
  one commit, the same stops and the same reports (FR 21).
- [x] `pnpm lint:doc-links`, `pnpm lint:skill-links` and `pnpm lint:cspell` pass.

## Details

- The spec does not say what `implement-ticket` does when a task repository is off its branch. This ticket
  makes it a stop in Step 1, for a spanning task only: a commit on another branch, or on a detached child, is
  outside the task.
- A run sees a work commit with no lead commit from the task folder and one `git status`, with no marker in
  the commit: the ticket's boxes are all checked, its box in `progress.md` is not, and the tree of the
  ticket's repository is clean.
- Step 6 of `implement-task` gives the land worker the lead as both roots. Ticket 08 owns the landing of a
  spanning task.

## Leaf worklist

- [x] 1 `[agent]` Change `implement-ticket`: the task lookup, the ticket's repository, and the two commits
- [x] 2 `[agent]` Change `implement-task`: the local files per repository, the brief, and the verification
  of a `done`
- [x] 3 `[agent]` Change `worker-brief.md` to the skill, the ticket's repository and the lead
