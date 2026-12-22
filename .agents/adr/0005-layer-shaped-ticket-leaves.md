# Tickets cut vertically, leaves run along layers

| | |
| --- | --- |
| Status | Accepted |

## Decision

A ticket of the task workflow is a vertical slice, and the leaves inside it are layer-shaped: declare the
endpoint, scaffold the page, wire the two, style to the mockup. The usual norm cuts every unit of work
vertically, all the way down. Ours stops one level short, because the two levels answer two questions: a leaf is
what an agent can execute without judgement, and a ticket is what a human can judge.

"The ticket model" in [`concepts.md`](../reference/tasks/concepts.md) defines both levels and the rules that
follow from them.

## Alternatives

**Vertical leaves.** A project skill is layer-shaped by construction: one declares a resource, another scaffolds
a route. A leaf that maps to one skill is executed by opening the skill and reading the inputs `to-tickets`
collected. A vertical leaf spans several skills, so the executor has to compose them. The interesting decisions
move from the ticket, where a human reviewed them, into an unattended run.

**Layer-shaped tickets.** An endpoint reviewed alone cannot be judged against the thing that consumes it, and a
scaffold with no data cannot be verified by looking at the running product. A slice that renders gives the
review one coherent diff, and gives a `(human)` acceptance criterion something to be true about.

## Consequences

- **A leaf's code can be wrong until the slice is finished**, because the review unit is the ticket. Reviewing
  every leaf spent a subagent per axis on every step, and most of what it caught was churn the next leaf
  rewrote.
- **A ticket needs a way to resume** with no commit yet, because a leaf is not a run boundary. The leaf
  checkboxes are that way.
- **Tickets never nest.** Work too big for one ticket becomes more tickets with blocking edges between them, so
  the workflow needs no sub-branch and no sub-PR.
