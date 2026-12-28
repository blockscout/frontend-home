---
name: to-tickets
description: >-
  Break a task spec into a set of tracer-bullet tickets, each declaring its blocking edges.
disable-model-invocation: true
---

# To tickets

Break a spec into a set of tickets: tracer-bullet vertical slices, each declaring the tickets that block it.
Its input is the **spec** and **open questions**.

## Read first

- [`concepts.md`](../../reference/tasks/concepts.md) — the ticket model. This skill carries the steps only.
- [`structure.md`](../../reference/tasks/structure.md) — the layout and the file ownership.
- [`delegation.md`](../../reference/delegation.md) — who gets a leaf, with the child's `delegation-local.md`.
- [`project.md`](../../reference/tasks/project.md) — how to read a repository's local files. Step 1 says in
  which repositories.

**The child of a ticket is the ticket's repository.** Where a step names a file or a section of the child,
take it from the repository of the ticket in hand. In a task in one repository that is always the lead.

**Feasibility is the forcing function.** Every gap you hit here — a requirement the spec never pinned, an
executor question the spec can't answer — is a gap that spec should have closed. Ask the developer to fill it
and note it, rather than guessing.

## Step 1 — Load

[Find the task](../../reference/tasks/branches.md#find-the-task). An issue number given in place of a branch
is an issue of the active child, or of home when there is none. That repository is the lead: pass
`--task <lead>#<number>`, with `<lead>` as that document writes it, `frontend-home` for home. Read the task
folder's `spec.md` and `questions.md`. An `inbox.md` with a section whose status is `pending` is a stop: tell
the developer to run `process-task-inbox` first, and end.

Read the local files of every task repository, as `project.md` says, and keep them apart by repository.

## Step 2 — Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. In a
spanning task, explore every task repository. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect CONTEXT.md in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

## Step 3 — Draft slices

Break the work into tracer bullet tickets.
- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests) — a vertical slice. `## Visual tests` of the child's `SKILL-local.md` says when a visual test belongs in one.
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first
- In a spanning task, each slice is in one task repository. Work that crosses repositories is one slice per
  repository, joined by `Blocked by` edges. The land order is no edge: it orders the pull requests, and an edge
  is for work a ticket builds on.

**A repository the spec does not list.** When a slice needs a change in a repository that is not a task
repository, home or a child, draft the slice in that repository. Step 4 asks the developer about it.

Give each ticket its `Blocked by` edges — the blockers that must clear before it can start, each prefixed by
kind: `T<NN>` for a ticket that must complete first, `Q<NN>` for an open question that must be answered
first. A ticket with no blockers can start immediately.

**Defer what can't be scoped.** A ticket blocked on a prototype, a spike, or an answer nobody has yet gets a `brief.md` and no `spec.md`; a later `to-tickets` run scopes it — writing its `spec.md`, or a fresh `brief.md` if it still can't be scoped.

## Step 4 — Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:
- Title: short descriptive name
- Repository: in a spanning task, the task repository the ticket is in
- Blocked by: which other tickets (if any) must complete first
- What it delivers: the end-to-end behaviour this ticket makes work

Ask the user:
- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on the tickets and questions that genuinely gate it?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

**Ask about each repository the spec does not list**, in the same quiz. Name the repository, the tickets that
are in it, and the place in the land order you recommend. Adding it is a spec deviation, and the developer
rules on it:

- **Confirmed** → add the repository's row to the spec's `Task repositories` table, at the confirmed place in
  the land order. A spec with no table gets the section from
  [`spec-template.md`](../to-spec/spec-template.md), with the lead's row too. Then
  [cut the branches](../../reference/tasks/branches.md#cut-the-branches) again, which cuts the new row's, and
  read the repository's local files. When the script refuses, the run stops with it.
- **Rejected** → the spec stands. Redraft the breakdown without the tickets in that repository, and quiz
  again.

## Step 5 — Front-load the executor inputs

`## Leaf skills` of the child's `SKILL-local.md` lists the project skills a leaf can run. Without it no leaf of
the child's tickets runs one, and this step is done for them. For every `[agent]` leaf that runs a project skill, **open that skill and run its
user-facing interview now**, against the spec — from the skill's current text, not from memory of its questions.
Record the answers in the ticket's **Skill inputs** section, grouped by skill. Where the spec answers a question, take the answer from it and move on;
where it has a genuine gap, ask the developer. What the developer can't settle is not theirs to guess:
record it as a `Q<NN>` to the owning contact in `questions.md` and a `Blocked by Q<NN>` edge on the
ticket. This is what lets the later `implement-ticket` run go uninterrupted.

## Step 6 — Write the files

Per approved ticket, write `tickets/NN-<slug>/spec.md` from [`ticket-template.md`](ticket-template.md) — What
to build, Acceptance criteria (tagging `(human)` per the ticket model), the Skill inputs from Step 5, the
Leaf worklist with each leaf tagged `[agent]` / `[human]` per `delegation.md`, and the header's
`Blocked by` edges (`T<NN>` / `Q<NN>`). In a spanning task the header names the ticket's repository in its
`Repository` row, in every ticket. The **How to verify** line takes its command from `## Running the app` of
the child's `project-local.md`. UI leaves follow the rule in "Leaves" in `concepts.md`: every linked Figma node gets one
`[agent]` style leaf, after the scaffold leaf when there is one; it links its Figma node, and the ticket carries
the criterion
`(human) <component> matches the mockup at every breakpoint`. A ticket that can't be scoped gets a
`brief.md` instead — its goal, the known context, and the blocking unknowns with their owners.

Create (or append to) `progress.md` from [`progress-template.md`](progress-template.md) — one checkbox line
per ticket. When scoping a deferred ticket, **append** its siblings and retarget the `Blocked by` edges that
pointed at the deferred one; never renumber, never nest.

## Step 7 — Commit

Commit what this run wrote in the task folder, in the lead and on its task branch: the ticket files and
`progress.md`, `questions.md` when Step 5 added a question, and `spec.md` when Step 4 added a repository to it.
The approval of the breakdown in Step 4 covers this commit, so do not ask again. A plain subject, the repo's
`Co-Authored-By` trailer, and no `#issue` reference.

**Done when**: the lead's tree is clean, apart from an `inbox.md`.

End the run's last message with the local part line that `project.md` gives.
