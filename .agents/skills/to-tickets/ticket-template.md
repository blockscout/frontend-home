# <NN> — <Ticket title>

| | |
| --- | --- |
| Parent spec | the task's `spec.md` → linked as `../../spec.md`, ticket <NN> of #<issue> |
| Repository | <the task repository this ticket is in, named as in the spec's `Task repositories` table> |
| Blocked by | <blockers that must clear first, or "none": `T<NN>` for a ticket, `Q<NN>` for a question> |

<!-- The `Repository` row is ONLY in a spanning task. There every ticket carries it, a ticket in the lead
too. In a task in one repository, delete the row. "The child" in the comments below is the ticket's
repository.

Write `Blocked by` as [Order](../../reference/tasks/concepts.md#order) says. People rows are inherited from the
parent spec; add one here only to override it. Open questions themselves live in the task's `questions.md`;
list here only the ids of the ones that gate this ticket. -->

## What to build

<!-- The end-to-end behaviour this ticket makes work, from the user's perspective — a paragraph, not a
layer-by-layer plan. Keep it within the bounds of
[The ticket model](../../reference/tasks/concepts.md#the-ticket-model). -->

## Acceptance criteria

<!-- What must be true when this ticket is done. For what the criteria gate and which ones earn `(human)`,
read [Acceptance criteria](../../reference/tasks/concepts.md#acceptance-criteria). Drop the "How to
verify" line when nothing is `(human)`. Its command comes from `## Running the app` of the child's
`project-local.md`; without that section, say in words how the developer checks the result. -->

How to verify: `<command that starts the app>`, open <route>

- [ ] <criterion the review can check from the diff>
- [ ] `(human)` <criterion only a person judging the running product can check>
- [ ] `(human)` <component> matches the mockup at every breakpoint <!-- mandatory on a ticket with a style leaf -->

## Details

<!-- OPTIONAL — only what this ticket needs beyond the main spec's Data & API and UI inventory: the
endpoint and API resource it touches, the Figma node for its screen, a deliberate deviation and
its reason. Point at existing code as
[What the spec holds, and what it doesn't](../../reference/tasks/concepts.md#what-the-spec-holds-and-what-it-doesnt)
says. Delete the section when the main spec already carries everything. -->

## Skill inputs

<!-- OPTIONAL — One sub-heading per project skill a leaf below runs. Under it, the questions that skill asks
the developer, each with the answer this run collected for it. -->

### `<skill-name>`

- <question>: <answer>

## Leaf worklist

<!-- The leaves, each tagged and ordered as [Leaves](../../reference/tasks/concepts.md#leaves) says: a new page
is scaffold → style, while a change to an existing component is the style leaf alone. A visual test is a leaf
only where the child's local part of `to-tickets` says so. A leaf names the skill it runs; its answers live in
Skill inputs above, not inline here.

The style leaf links the Figma node (and the mobile node, when the spec has one). The ticket then carries the mandatory `(human)` criterion above.

A leaf is one line at most. A durable decision goes into the sections above. -->

- [ ] 1 `[agent]` <title> — skill: `<skill-name>`
- [ ] 2 `[agent]` <title>
- [ ] 3 `[agent]` Style <component> to mockup — [Figma](<node URL>)
