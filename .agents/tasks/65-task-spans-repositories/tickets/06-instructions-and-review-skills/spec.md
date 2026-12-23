# 06 — Instructions and review skills read the task repositories off the branches

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 06 of #65 |
| Blocked by | T01, T05 |

## What to build

An agent in a worktree that holds every child knows which repositories the task is in: the children on a
branch. Home's instructions give the active child from that, and say when to cut a branch in a detached
child. The review skills find the child the same way, find the spec of a pull request outside the lead, and
may read the other task repositories' diffs.

## Acceptance criteria

- [x] `.agents/AGENTS.md` says that the task repositories of a worktree are the children on a branch, and no
  longer infers the child from the one child inside (FR 24).
- [x] The active child stays one: the ticket's repository during a ticket, the lead outside one.
- [x] `.agents/AGENTS.md` says that for work with no issue a branch named after the worktree is cut before
  the first change in a detached child, from the commit the child is at (FR 25).
- [x] The instructions say that `<lead repository name>-issue-<n>` is a branch name and never a worktree name.
- [x] `review-changes` deduces the child from the children on a branch, where it read the one child directory
  present. Several children on a branch do not settle it, and the next probe or the question decides.
  `--child` stays an input (FR 24).
- [x] `review-changes` finds the task from either branch form, and reads the spec in the lead for a pull
  request outside it (FR 19).
- [x] `review-changes` may read the diffs of the other task repositories to judge a requirement, and raises
  findings only on its own pull request (FR 19).
- [x] `review-loop` and `resolve-review` say nothing that contradicts the two criteria above.
- [x] The onboarding check of `add-child` does not rely on the worktree name to get the child.
- [x] For a task in one repository, a review finds the same child, the same spec and the same diff as today
  (FR 21).
- [x] `pnpm lint:doc-links`, `pnpm lint:skill-links` and `pnpm lint:cspell` pass.

## Details

`.claude/CLAUDE.md` is a link to `.agents/AGENTS.md`. Read `.agents/README.md` before the edit, as the
instructions ask.

## Leaf worklist

- [x] 1 `[agent]` Rewrite "Work in the active child" in `.agents/AGENTS.md`
- [x] 2 `[agent]` Change the child probes of `review-changes`
- [x] 3 `[agent]` Change the spec lookup of `review-changes`, add the other repositories' diffs, and bring
  `review-loop` and `resolve-review` in line
- [x] 4 `[agent]` Fix the onboarding check of `add-child`
