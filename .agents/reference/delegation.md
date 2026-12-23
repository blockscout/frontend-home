# Delegation boundary

This is a **living document**. It records what work agents are trusted to do *today*, and what stays with a
human developer for now. The `to-tickets` skill consults it when tagging a ticket's leaves `[agent]` or
`[human]`; the `implement-ticket` skill obeys it when executing. Move the boundary here via a normal PR —
don't renegotiate it per task.

What one child adds is in its `.agents/reference/delegation-local.md`, when it has one, under the same
headings. An entry there extends the entry of the same name here, or is a new one.

## The default

Work that neither list names, here or in the child's file, is the agent's. A child tightens the boundary by
adding an entry under "Humans only".

## Agents, within bounds

- **Final markup and styling to the mockup**, which should **always** be verified by the developer.
- **Resolving agent-review findings** and pushing the fixes, within the review loop's rules (`resolve-review
  --auto`): fix / reject / defer per its verdict rules, and stop on anything that needs a human.
- **Fixing a red CI run** inside the review loop, as
  [`ci-fixes.md`](../skills/review-loop/ci-fixes.md) says. Any fix that changes behaviour or restructures
  beyond the finding stops for a human.

## Humans only

- **Visual polish** of any kind.
- **Adding a visual asset to the repo.** The developer saves the ones a mockup needs while the task is grilled,
  and an asset the repo lacks stops the agent at a touchpoint.
- **Design sign-off.**
- **Merging a pull request.** An agent takes it to reviewed and green, and waits. The landing of a spanning
  task pauses at each pull request for the developer's merge.
