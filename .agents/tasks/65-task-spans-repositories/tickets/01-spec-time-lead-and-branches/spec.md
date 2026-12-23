# 01 — A spanning task at spec time: vocabulary, lead and branches

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 01 of #65 |
| Blocked by | none |

## What to build

A developer can spec a spanning task. The task documents define the four terms and say where the task folder
and the branches are. The spec of a spanning task lists its task repositories in one table. `to-spec` leaves
every task repository on its branch, and the lead's draft pull request names the branches in the others. A
decision record says why a spanning task has one lead and why its branches are named as they are.

## Acceptance criteria

- [ ] The vocabulary of `concepts.md` defines **spanning task**, **lead**, **task repository** and **land
  order**, each with the meaning the spec gives it.
- [ ] `structure.md` says that the task folder is in the lead, and gives both branch forms (FR 8).
- [ ] `structure.md` holds the branch procedure, and no other file repeats it (FR 9). It cuts each branch from
  the repository's remote main branch, and stops when a branch that already exists is not based on it.
- [ ] `structure.md` says how a task is found from either branch form, and that a branch outside the lead
  leads to the task folder in the lead (FR 10).
- [ ] The tasks `README.md` has no section "One repository per task". No task document or template says that
  a pull request in another repository is made outside the tickets.
- [ ] `project.md` and `project-home.md` hold when home is the lead and when home is another task repository.
- [ ] The spec template has the table of FR 2, marked as present only in a spanning task.
- [ ] `to-spec` cuts the branch in every task repository by the procedure and writes the table. For a task in
  one repository it writes the same files and makes the same branch as today (FR 21).
- [ ] The placeholder body of `create-pr` Mode A lists the branches in the other task repositories, when the
  spec has the table (FR 11).
- [ ] A new record in `.agents/adr/` follows `rules/adr.md` and explains the one lead and the branch names
  (FR 27). `.agents/AGENTS.md` lists it.
- [ ] `pnpm lint:doc-links`, `pnpm lint:skill-links` and `pnpm lint:cspell` pass.

## Details

- The procedure serves a session in the main clone and a session in a task worktree. In a worktree, a task
  repository that is missing is added with the worktree script, which already adds a child to an existing
  worktree.
- The why for the record. One lead gives the task one folder and one progress list. `issue-<n>` in another
  repository would name an issue of that repository, and `create-pr` would close the wrong one.
- The other skills that find a task from a branch change in their own tickets: `to-tickets` and
  `process-task-inbox` in 02, `implement-ticket` and `implement-task` in 03, `review-changes` in 06.

## Leaf worklist

- [ ] 1 `[agent]` Add the four terms to `concepts.md`
- [ ] 2 `[agent]` Write the lead, the branch forms, the branch procedure and the task lookup into
  `structure.md`, and bring the tasks `README.md`, `project.md` and `project-home.md` in line
- [ ] 3 `[agent]` Add the task repositories table to the spec template, and drop the line on pull requests
  made outside the tickets
- [ ] 4 `[agent]` Change Step 2 of `to-spec` to the procedure and the table
- [ ] 5 `[agent]` List the other branches in the placeholder body of `create-pr` Mode A
- [ ] 6 `[agent]` Write the decision record and list it in `.agents/AGENTS.md`
