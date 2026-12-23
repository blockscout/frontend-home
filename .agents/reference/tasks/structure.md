# Task layout

Where every file of a task lives, who writes it, and how mutable it is. Follow the naming convention and any
file's location is derivable. What the files *mean* is in [`concepts.md`](concepts.md).

## The tree

One folder per specced task, under `.agents/tasks/` of the task's lead. A spanning task has this one folder
too: no other task repository holds a file of it. `to-spec` creates the directory with the first task:

```
.agents/tasks/<issue>-<slug>/
  spec.md                       task spec — the durable statement of intent
  progress.md                   one checkbox per ticket
  questions.md                  open questions, each with a stable id (Q01)
  inbox.md                      optional — decisions from outside any session, one section per source
  review.md                     optional — an md-mode review of the whole branch
  tickets/
    NN-<slug>/
      spec.md                   the ticket (once scoped)
      brief.md                  OR this, for a deferred ticket (no spec.md)
      research.md               optional — research / prototype notes
      notes.md                  optional — implementation findings, PR evidence
      review.md                 optional — an md-mode review of this ticket's uncommitted work
```

**Naming is mechanical.** The task folder is `<issue>-<slug>/` — the bare GitHub issue number, then a
kebab-case slug. Each ticket folder is `tickets/NN-<slug>/`, where `NN` is a zero-padded identity number,
not a position.

## Branches

A task has one branch in each task repository, named after the issue:

| Repository | Branch | Example |
| --- | --- | --- |
| The lead | `issue-<number>` | `issue-3219` |
| Any other task repository | `<lead>-issue-<number>` | `frontend-issue-3219` |

`<lead>` is the lead's repository name: the child's name in home's `children.txt`, or `frontend-home` for home.

### Find the task from a branch

The match is mechanical, so a skill infers the task from the branch with no arguments. Read home's own branch,
then the branch of each child that is on one: `git -C <child> branch --show-current`. A branch of either form
names the task. When the branches name several tasks, the request says which one:

| Branch | The lead | The task folder |
| --- | --- | --- |
| `issue-<number>` | the repository the branch is in | its `.agents/tasks/<number>-*/` |
| `<lead>-issue-<number>` | home when `<lead>` is `frontend-home`, otherwise the child `<lead>` | the lead's `.agents/tasks/<number>-*/` |

The lead is the copy in the checkout the session runs in: its root for home, `<root>/<child>` for a child. A
lead with no such folder means the task has no spec.

Home is the lead when its own branch is `issue-<number>` and its `.agents/tasks/` has that task's folder,
whatever branches the children inside are on. The branch finds the task and nothing else.

### Cut the branches

`to-spec` cuts the branch of every task repository. For a task with no spec, `grill-the-task` cuts them before
the first edit. `to-tickets` cuts the branch of a repository it adds to the spec. Run these steps in each task
repository, with `<branch>` from the first table:

1. **Find the checkout**: the root for home, `<root>/<child>` for a child. When a task worktree lacks the
   child, add it from the worktree's root. `<worktree>` is the name of the worktree's directory:

   ```bash
   ./scripts/task-worktree.sh create <worktree> --fetch <child>:<branch>
   ```

   The child is then on the branch: the one it already had, or a new one cut from its remote main branch.
2. **Fetch**: `git -C <checkout> fetch origin`.
3. **Name the remote main branch**: `git -C <checkout> symbolic-ref --short refs/remotes/origin/HEAD`.
4. **Check a branch that already exists**, in the repository or only on its remote.
   `git -C <checkout> branch --all --list <branch> origin/<branch>` prints each one that does. It must hold no
   commit that the remote main branch lacks, because the task has made none yet:

   ```bash
   git -C <checkout> rev-list --count <remote main>..<branch>   # origin/<branch> when only the remote has it
   ```

   When the count is `0`, run `git -C <checkout> switch <branch>`. Otherwise stop. Report the repository, the
   branch, its commits from `git log --oneline <remote main>..<branch>`, and the repositories already on
   their branch. The developer decides what the branch is.
5. **Cut a branch that does not exist**: `git -C <checkout> switch --no-track -c <branch> <remote main>`.

The steps are done when every task repository is on its branch.

## File ownership

| File | Mutability | Holds | Written / mutated by |
| --- | --- | --- | --- |
| `spec.md` | **immutable** once created | Context & goal, Functional Requirements (the whole-task review contract), Data & API, UI inventory, Out of scope. Header is static identity. In a spanning task, the table of its task repositories: each one's branch and its place in the land order. | `to-spec` creates it. Edited in place only for a rare genuine requirement change: by hand, by `process-task-inbox`, by `implement-ticket` once the developer confirms a spec deviation, or by `to-tickets` once the developer confirms a task repository the table lacks. |
| `progress.md` | mutable | One checkbox per ticket: `- [ ] NN → tickets/NN-<slug>/`. No titles, edges, or content. | `to-tickets` creates it and appends a line per ticket; `process-task-inbox` appends a line per brief; `implement-ticket` checks the box. |
| `questions.md` | mutable | Every open question, each with a stable id (`Q01`): owner, Slack permalink, status, answer. | `to-spec` creates it; answers folded in later by a plain edit, or by `process-task-inbox` from an inbox section, which also adds a question an inbox decision raises. |
| `inbox.md` | mutable | One section per outer-loop source (a meeting, a thread, a document): its link, a `pending` / `folded` status, and the decisions with deep links into the source. Shape: [`inbox-section-template.md`](../../skills/process-task-inbox/inbox-section-template.md). | The skill that read the source appends a section, uncommitted. `process-task-inbox` folds a section into the other files and flips it to `folded`. |
| `tickets/NN-<slug>/spec.md` | mutable until fully implemented, then **frozen** | What to build, Acceptance criteria (with `(human)` tags), Skill inputs (grouped by skill), Leaf worklist. Header: `Blocked by` (`T<NN>` ticket + `Q<NN>` question blockers). In a spanning task, `Repository`: the task repository the ticket is in. | `to-tickets` creates it; `process-task-inbox` edits it while unfrozen; `implement-ticket` checks its leaf boxes as it works them, and its criteria boxes: an agent-checkable one once verified, a `(human)` one once the developer confirms it. |
| `tickets/NN-<slug>/brief.md` | informal | Deferred-ticket marker. Goal, known context, the blocking unknowns and who owns each. | `to-tickets` when it can't scope the ticket; `process-task-inbox` for new work an inbox decision brings; or dropped in by the developer. |
| `tickets/NN-<slug>/{research,notes}.md` | optional | Research / prototype notes; implementation findings kept as PR evidence. | session / developer. |
| `review.md` (task or ticket level) | mutable | An `md`-mode review: one thread per finding — claim, fix, status, replies. `review-<tag>.md` where several reviewers ran at once. | `review-changes` in `md` mode writes it; `resolve-review` appends the replies. Pruned at land like the rest. |

## Status is derived, never stored

There is no task-level status field. Task state is read off `progress.md`: **any box checked → in progress;
all boxes checked → done**.

`progress.md` is the machine-readable spine: a checked box means the ticket **landed** (its commit exists in
the ticket's repository), which is what `Blocked by` edges read to release dependents, and the last box
checked is what `finalize-task` acts on. The box of a ticket outside the lead is checked by a second commit,
in the lead: "The ticket model" in [`concepts.md`](concepts.md).
