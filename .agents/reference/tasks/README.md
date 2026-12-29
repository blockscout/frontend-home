# The task workflow

A task goes through a spec-driven workflow: grill, spec, break into tickets, implement, land. Any repository
can use it. The skills and these documents are home's.

Four companion documents carry the detail. Read each before the work it governs:

- [`concepts.md`](concepts.md) — before deciding what a spec, a ticket or a leaf may hold, or whether one may
  still change.
- [`structure.md`](structure.md) — before reading or writing a file of a task folder.
- [`branches.md`](branches.md) — before finding a task from its branches, or cutting them.
- [`project.md`](project.md) — before a step that needs a fact of one repository.

## Why

Issues often arrive thin (a title, a mockup link) — too thin to hand to an agent, and thin enough that a
developer fills the gaps with guesswork. The spec workflow fixes the input: an interview fills the gaps,
unanswerable questions get routed to the people who own the answers, and the resulting spec explicitly says
which steps an agent does and which a developer does by hand.

## Not every task needs a spec

A spec exists to **hand work to a session that wasn't in the room**. A task small enough to grill,
implement, and open as a PR inside one session never leaves the room, so it gets no folder and its
reasoning goes into the PR description instead. The fork is a rough sizing judgment made at the end of
grilling — one session of work or not — no formal breakdown required to make the call.

## Lifecycle

Each step names the skill that runs it.

1. **Grill** — run `grill-the-task` with the issue URL.
2. **Spec** — run `to-spec`.
3. **Break into tickets** — run `to-tickets`.
4. **Answers** — when colleagues reply, read the threads and fold each decision in as
   [the spec is write-once](concepts.md#the-spec-is-write-once) says. A change to the work goes through
   `to-tickets`.
   - **Outer-loop context** — a decision from the outer loop goes through `process-task-inbox`, under
     [the inbox gate](concepts.md#the-inbox-gate).
5. **Implement** — run `implement-ticket <NN>` repeatedly, **one ticket per run**.
   - *Or* — [`implement-task`](../../skills/implement-task/SKILL.md) runs steps 5 and 6 from one orchestrator
     session.
6. **Land** — run [`finalize-task`](../../skills/finalize-task/SKILL.md).

## Supporting files

- [`../delegation.md`](../delegation.md) — read before tagging a leaf `[agent]` or `[human]`, and before a
  step that may be the developer's.
- [`../TEAM.md`](../TEAM.md) — read before picking a task's contacts, or addressing one on Slack.
- [`../../adr/0005-layer-shaped-ticket-leaves.md`](../../adr/0005-layer-shaped-ticket-leaves.md) — read
  before changing how a ticket or its leaves are cut.
- [`../../adr/0006-one-lead-for-a-spanning-task.md`](../../adr/0006-one-lead-for-a-spanning-task.md) — read
  before changing which repository leads a spanning task, or how its branches are named.
