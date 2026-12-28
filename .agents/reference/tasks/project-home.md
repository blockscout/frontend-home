# Project facts — home itself

Home's own facts for a task with home among its task repositories, in place of a child's local files. Home has
no `-local.md` file: from the home root, a file missing in a child would resolve to it.

- **The repository is home**, at the home root or the task worktree's root. Every command for the work in
  home runs there.
- **Home is the lead for an issue of its own**, and another task repository for an issue of a child.
- **A child is part of the task only as a task repository.** Every other child inside the worktree is another
  repository, and its files are not part of the task.

Home has no app, no demo and no mockups, so none of the sections of [`project.md`](project.md) applies. It has
no `SKILL-local.md` either: no leaf skill, no visual test, and no check beyond the two sections below.

## Code quality

```bash
pnpm lint:tsc
pnpm lint:cspell
pnpm lint:children      # the ignore files list every child
pnpm lint:doc-links     # needs every child cloned
pnpm lint:skill-links   # the same
```

After a change under `tools/`, run the complexity and mutation gates too: `tools/CONTEXT.md` has the commands.

## Unit tests

```bash
pnpm test <path>    # the specs of tools/; no path runs every spec
pnpm test:hooks     # after a change to scripts/ or .claude/hooks/
pnpm test:bump      # after a change to tools/home-bump/
```
