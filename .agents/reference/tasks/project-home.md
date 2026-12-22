# Project facts — home itself

Home's own facts for a task on home, in place of a child's local files. Home has no `-local.md` file: from the
home root, a file missing in a child would resolve to it.

- **The repository is home**, at the home root or the task worktree's root. Every command runs there.
- **The task branch is home's own** `issue-<number>`, and the task folder is in home's `.agents/tasks/`.
- **Every child inside the worktree is another repository.** Its files are not part of the task.

Home has no app, no demo and no mockups, so none of the sections of [`project.md`](project.md) applies.

## Code quality

```bash
pnpm lint:tsc
pnpm lint:cspell
pnpm lint:children      # the ignore files list every child
pnpm lint:doc-links     # needs every child cloned
pnpm lint:skill-links   # the same
```

The complexity and mutation gates run on `tools/`: `tools/CONTEXT.md` has the commands.

## Unit tests

```bash
pnpm test <path>    # the specs of tools/; no path runs every spec
pnpm test:hooks     # after a change to scripts/ or .claude/hooks/
pnpm test:bump      # after a change to tools/home-bump/
```
