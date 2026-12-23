# 05 — A worktree of any name holds every child, detached

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 05 of #65 |
| Blocked by | none |

## What to build

A developer starts a session in a worktree of any name and finds every cloned child inside, each detached.
From the main clone the children are at their remote main branch, freshly fetched. From inside a task
worktree they are at the commits of that worktree's copies. The name picks nothing, in the hook or in the
script.

## Acceptance criteria

- [ ] The worktree-creation hook gives a worktree of any name every child that is cloned in the checkout the
  session runs in, each detached (FR 22).
- [ ] From the main clone each child is at its remote main branch, fetched when the worktree is made. A fetch
  that fails is not an error. From a task worktree each child is at the commit its copy there is on (FR 23).
- [ ] No part of the name picks a child or a branch. The hook has no prefix rule, and the script has no check
  of the name against the children given.
- [ ] An existing worktree is reopened as it is, with its branches untouched.
- [ ] The child specs of the script work as before, so Honk's call needs no change.
- [ ] `worktree-create.test.sh` and `task-worktree.test.sh` cover the criteria above.
- [ ] Every case of `worktree-cleanup.test.sh` still proves what its title says, with its worktrees built
  for the new rule.
- [ ] `pnpm test:hooks` passes.
- [ ] The headers of the hook and of the script, the README's "Task worktrees" and "From a script" sections,
  and its table of hooks describe the new behaviour.
- [ ] `pnpm lint:doc-links` and `pnpm lint:cspell` pass.

## Details

- The home worktree keeps its branch named after the worktree, cut as today. Ticket 07 removes that branch at
  retirement.
- A child that an existing worktree lost comes back detached. Its branch is still in the child's repository.
- The cleanup tests build their worktrees through the creation hook and get the child's branch from the
  worktree name. They need the branch another way.
- The README uses no term of ticket 01 here. Ticket 06 writes what a task repository of a worktree is.
- The hook that installs dependencies is not changed.

## Leaf worklist

- [ ] 1 `[agent]` Remove the name check from `scripts/task-worktree.sh`
- [ ] 2 `[agent]` Change `.claude/hooks/worktree-create.sh` to decide by where the session runs
- [ ] 3 `[agent]` Bring `worktree-create.test.sh` and `task-worktree.test.sh` in line
- [ ] 4 `[agent]` Rebuild the worktrees of `worktree-cleanup.test.sh` for the new rule
- [ ] 5 `[agent]` Update the README sections and the two script headers
