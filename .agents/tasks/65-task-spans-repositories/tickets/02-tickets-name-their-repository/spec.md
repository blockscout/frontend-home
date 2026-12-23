# 02 — Tickets name their repository

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 02 of #65 |
| Blocked by | T01 |

## What to build

`to-tickets` breaks a spanning task into tickets that are each in one repository. A ticket names its
repository, and a ticket that names none is in the lead. The ticket model says what "done" means for a ticket
outside the lead. Work in a repository the spec does not list reaches the spec as a confirmed deviation.

## Acceptance criteria

- [ ] The ticket template has a repository row, marked as present only in a spanning task. A ticket without
  the row is in the lead (FR 3).
- [ ] "The ticket model" in `concepts.md` says that a ticket is in one repository and is one commit there, and
  that a ticket outside the lead is done when the two commits of FR 4 exist.
- [ ] What `structure.md` and the progress template say a checked box means holds for a ticket outside the
  lead.
- [ ] `to-tickets` finds the task from either branch form, by the lookup in `structure.md`.
- [ ] `to-tickets` gives each ticket its repository. The delegation boundary, the leaf skills, the visual-test
  rule and the **How to verify** command of a ticket come from the local files of that ticket's repository.
- [ ] When `to-tickets` finds work in a repository the spec does not list, it asks the developer, then adds
  the repository to the spec's table and cuts its branch by the procedure in `structure.md` (FR 7).
- [ ] The local part line of a spanning run says which repository each local file was read in.
- [ ] `process-task-inbox` finds the task from either branch form.
- [ ] For a task in one repository, `to-tickets` writes the same files and stops at the same points as today
  (FR 21).
- [ ] `pnpm lint:doc-links`, `pnpm lint:skill-links` and `pnpm lint:cspell` pass.

## Details

FR 7 does not say who cuts the branch of a repository that `to-tickets` adds. This ticket gives it to
`to-tickets`, because `implement-ticket` starts on a branch that is already checked out.

## Leaf worklist

- [ ] 1 `[agent]` Bring "The ticket model" in `concepts.md` and the file ownership in `structure.md` in line
- [ ] 2 `[agent]` Add the repository row to the ticket template
- [ ] 3 `[agent]` Change `to-tickets`: the task lookup, a repository per ticket, the local files of that
  repository, and the unlisted repository
- [ ] 4 `[agent]` Change the task lookup of `process-task-inbox`
