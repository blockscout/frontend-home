# Home repo instead of a shared submodule

| | |
| --- | --- |
| Status | Accepted |

## Decision

The skills, rules and developer tools shared by the Blockscout frontend repositories live in this
repository, the **home repo** (https://www.aihero.dev/the-home-repo-pattern): agent sessions start here,
and the project repositories, the children, are cloned inside it and gitignored. This replaces the first
design, a read-only git submodule mounted in each consumer, because the submodule charged every consumer
for keeping it in sync and every skill edit for a pointer bump, and the home repo charges neither. The
price was duplication between home and `frontend` until no session started inside `frontend`
(blockscout/frontend-home#23).

## Alternatives

**A read-only git submodule in each consumer.** The prototype (blockscout/frontend#3883, closed unmerged)
mounted the shared repository at `devkit/` in `frontend` and linked individual skills and rules into the
consumer's agent config. Every check in its results table passed. It was dropped for what passing took:

- **Sync hooks on every git operation.** The pointer followed a switch, merge and rebase only through
  three husky hooks and the `prepare` script. A `git reset --hard` across a pointer change still left the
  submodule modified, and a checkout of an older commit left `devkit/` behind untracked.
- **Three agent hooks for worktrees.** A fresh worktree has an empty submodule, so session start, subagent
  start and entering a worktree mid-session each needed a hook to initialise it, and Cursor needed its own.
- **A pointer bump for every skill edit.** A change was a pull request in the shared repository and then a
  second change in each consumer to move the pointer, with a CI check that the pointer sits on the shared
  main branch.
- **Read-only enforcement.** The shared content had to be protected inside a consumer by an agent deny
  rule and a `pre-commit` check.
- **One exclude line per tool** (`tsc`, ESLint, cspell, Vitest) in every consumer.

## Consequences

- **Child skills reach a home session through committed symlinks**, because a gitignored child's skills
  are not discovered. The links are a second list to keep in step with the child, guarded by a check.
- **A task worktree has a home branch named as the worktree**, which never gets a pull request, beside the
  branches of the task. Claude Code looks for changes in the home worktree only before it retires one, so
  home carries a cleanup hook that refuses the removal while a child's work has not landed.
