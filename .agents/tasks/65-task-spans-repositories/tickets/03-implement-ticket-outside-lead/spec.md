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

- [ ] `implement-ticket` finds the task from either branch form and reads the task folder in the lead
  (FR 10).
- [ ] `implement-ticket` works in the ticket's repository: its local files, both kinds of checks, its rules
  and its part of the delegation boundary (FR 5).
- [ ] For a ticket outside the lead, Step 6 commits the work in the ticket's repository first. It then makes
  a commit in the lead with the progress box and the boxes of the ticket file (FR 4).
- [ ] The skill says how a run sees a work commit that has no lead commit yet. Such a run makes the lead
  commit and nothing else.
- [ ] A confirmed spec deviation of a ticket outside the lead lands in the lead commit.
- [ ] A hand-off at a touchpoint leaves both repositories with nothing committed, staged or stashed.
- [ ] `implement-task` lists the local files of every repository a ticket is in. Each brief names the skill,
  the ticket's repository and the lead (FR 6).
- [ ] `implement-task` verifies a `done` in both repositories for a ticket outside the lead: one new work
  commit, a later lead commit with the box checked, and two clean trees apart from an `inbox.md`.
- [ ] `worker-brief.md` tells a worker where its commands run and where the task folder is.
- [ ] For a ticket in the lead, and for a task in one repository, both skills and the brief read as today:
  one commit, the same stops and the same reports (FR 21).
- [ ] `pnpm lint:doc-links`, `pnpm lint:skill-links` and `pnpm lint:cspell` pass.

## Leaf worklist

- [ ] 1 `[agent]` Change `implement-ticket`: the task lookup, the ticket's repository, and the two commits
- [ ] 2 `[agent]` Change `implement-task`: the local files per repository, the brief, and the verification
  of a `done`
- [ ] 3 `[agent]` Change `worker-brief.md` to the skill, the ticket's repository and the lead
