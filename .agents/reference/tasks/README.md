# The task workflow

A task is a GitHub issue worked through a spec-driven workflow: grill, spec, break into tickets, implement,
land. Any repository can use it. The skills and these documents are home's. The task folders are in the
repository of the task's issue, under `.agents/tasks/`, one per specced task, and a task's `spec.md` survives
there as a permanent record.

Three companion docs carry the detail this spine points at:

- [`concepts.md`](concepts.md) — what the words mean and the rules that hold the workflow together: the ticket
  model, write-once, freeze and prune-on-land.
- [`structure.md`](structure.md) — the task-folder layout, which skill owns which file, and the task's
  branches: their names, how a skill finds the task from one, and how they are cut.
- [`project.md`](project.md) — the facts that differ per repository, and how a skill reads a child's local files.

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

## A task can span repositories

A **spanning task** has work in more than one repository, among home and its children. Its folder is in the
**lead**, the repository of its issue, and its spec lists every task repository with its branch and its place
in the land order. "Vocabulary" in [`concepts.md`](concepts.md) defines the terms, and "Branches" in
[`structure.md`](structure.md) has the branch names. A task in one repository has no such list.

## Lifecycle

Each step names the skill that runs it.

1. **Grill** — run `grill-the-task` with the issue URL.
2. **Spec** — `to-spec` writes `spec.md` and `questions.md`, cuts the branch of every task repository, then
   opens the lead's draft PR.
3. **Break into tickets** — `to-tickets` runs with the spec and open questions as its input. It writes the
   ticket files and `progress.md`.
4. **Answers** — when colleagues reply, read the threads and fold each decision into `questions.md`. When an
   answer changes the work, realise it through `to-tickets` — a new sibling ticket, or an edit to the
   affected ticket if it isn't implemented yet, retargeting `Blocked by` edges.
   - **Outer-loop context** — a decision made where no session was listening (a meeting, a thread, a
     document) lands in the task's `inbox.md` as a pending section, written by the skill that read the
     source. `process-task-inbox` folds each pending section into questions, spec and tickets. `to-tickets`
     and the implementing skills below refuse to start while a section is pending.
5. **Implement** — run `implement-ticket <NN>` repeatedly, **one ticket per run**.
   - *Or* — [`implement-task`](../../skills/implement-task/SKILL.md) runs steps 5 and 6 from one orchestrator
     session.
6. **Land** — [`finalize-task`](../../skills/finalize-task/SKILL.md) runs its handoffs in order:
   - it prunes the task folder down to `spec.md`;
   - [`create-pr`](../../skills/create-pr/SKILL.md) pushes, writes the real description and flips the draft to
     ready;
   - [`review-loop`](../../skills/review-loop/SKILL.md) reviews, resolves and fixes CI round by round until the
     review is cleared and CI is green, pausing only on a `needs-human` finding;
   - the demos of the spec header's `Demo` row are deployed, in a child that has demos.

   A spanning task lands one pull request at a time, in the land order. `finalize-task` prunes the folder in
   the lead and runs home's link checks when home is a task repository. Then each task repository gets the
   last three handoffs: its pull request is opened or made ready, reviewed and deployed. The run reports it
   and pauses until the developer has merged it. The last pull request ends at its report.

## Supporting files

- [`../delegation.md`](../delegation.md) — the living capability boundary: what agents are trusted to do
  today, and what stays with a developer. It decides every `[agent]` / `[human]` tag. Loosen it via PR, never
  per task.
- [`../TEAM.md`](../TEAM.md) — the team roster (members + Slack IDs); grilling picks one contact for each team
  the task involves and records the picks in the spec header.
- [`../../adr/0005-layer-shaped-ticket-leaves.md`](../../adr/0005-layer-shaped-ticket-leaves.md) — why a ticket
  cuts vertically while its leaves run along layers.
- [`../../adr/0006-one-lead-for-a-spanning-task.md`](../../adr/0006-one-lead-for-a-spanning-task.md) — why a
  spanning task has one lead, and why its branches in the other repositories carry the lead's name.
