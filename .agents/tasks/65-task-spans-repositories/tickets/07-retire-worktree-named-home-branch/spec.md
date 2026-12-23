# 07 — Retire home's worktree-named branch with the worktree

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 07 of #65 |
| Blocked by | T05 |

## What to build

When home is a task repository, its worktree moves from the branch named after the worktree to the task
branch, and the first branch is left behind with nothing on it. Retiring the worktree now removes that branch
too, so no empty home branch outlives its worktree.

## Acceptance criteria

- [x] When a worktree is retired and its home worktree is on another branch, home's branch named after the
  worktree is deleted, provided it holds no commit of its own (FR 26).
- [x] A worktree-named branch that holds a commit of its own stays. Whether the worktree is retired is decided
  as today.
- [x] A worktree whose home is still on the worktree-named branch is retired as today.
- [x] Both paths of the cleanup hook apply the rule: the session-start pass and the removal of one worktree.
- [x] The hook tests cover the three cases above, and `pnpm test:hooks` passes.
- [x] The README's "Cleanup" section and the headers of the scripts that changed describe the rule.
- [x] `pnpm lint:doc-links` and `pnpm lint:cspell` pass.

## Details

The cleanup hook decides and `scripts/task-worktree.sh discard` removes. Where the branch is deleted is the
implementer's choice. A `discard` called by another owner, as Honk does, must not lose a commit by it.

## Leaf worklist

- [x] 1 `[agent]` Delete the worktree-named home branch at retirement, under the condition of FR 26
- [x] 2 `[agent]` Add the three cases to the hook tests
- [x] 3 `[agent]` Update the README's "Cleanup" section and the script headers
