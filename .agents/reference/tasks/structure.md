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
not a position. The task's branches are named in [`branches.md`](branches.md).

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
checked is what `finalize-task` acts on.
