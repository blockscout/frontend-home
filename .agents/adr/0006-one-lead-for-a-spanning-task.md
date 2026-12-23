# A spanning task has one lead, and its other branches carry the lead's name

| | |
| --- | --- |
| Status | Accepted |

## Decision

A task whose work is in several repositories keeps its whole folder in one of them, the lead, which is the
repository of its issue. One lead gives the task one spec and one progress list, so a session in any task
repository reads the same state. The lead's branch is `issue-<n>` and the branch in every other task repository
is `<lead repository name>-issue-<n>`, because `issue-<n>` there would name an issue of that repository, and
`create-pr` would close the wrong one.

"Vocabulary" in [`concepts.md`](../reference/tasks/concepts.md) defines the terms, and "Branches" in
[`structure.md`](../reference/tasks/structure.md) has the names and how the branches are cut.

## Consequences

- **A ticket outside the lead takes two commits**: its work in its own repository, then a commit in the lead
  that ticks its boxes. Pull requests are squash-merged and the task folder is pruned at land, so the lead's
  extra commits leave no trace.
- **A name of the form `<lead repository name>-issue-<n>` is a branch name and never a worktree name.** A
  worktree of that name would give home's worktree branch the form of a task branch.
