# 05 — Audit home's task skills

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 05 of #74 |
| Repository | frontend-home |
| Blocked by | T04, T10 |

## What to build

The skills that run the task workflow follow the rule for agent documents. A fact that the task documents
under `.agents/reference/tasks/` own is linked from a skill and not restated in it, so a change to the
workflow's contract is an edit to one file.

This is requirements 12, 15, 17 and 18 of the spec, for the files below.

**The files**: every file of these skills under `.agents/skills/`, templates and briefs included.

- `grill-the-task`
- `to-spec`
- `to-tickets`
- `implement-ticket`
- `implement-task`
- `process-task-inbox`
- `finalize-task`

## Acceptance criteria

How to verify: read `## Needs the developer` in this ticket's `notes.md`, and tell the session which of its
fixes to make. An empty list confirms the criterion.

- [x] Every file above was read in full against every statement of `.agents/rules/agent-docs.md`.
- [x] No file above breaks a statement of the rule, apart from the fixes listed under
      `## Needs the developer`.
- [x] Every reference from a file above to a section of another file is an anchor link. A reference in a
      template comment is one too.
- [x] No file above defines a glossary term again.
- [x] The person in the session is "the developer" in every file above.
- [x] A term that more than one file of home's instruction set uses, and that the glossary lacked, has an
      entry there.
- [x] This ticket's `notes.md` lists the breaches that were found and fixed, grouped by the statement of the
      rule.
- [x] `pnpm lint:doc-links` and `pnpm lint:cspell` pass in home.
- [x] `(human)` Each fix that `notes.md` lists as changing what a skill does is agreed or rejected by the
      developer, and the agreed ones are made.

## Details

- **A fix** moves a fact to the file that owns it, or replaces a restatement with a link. The layer scopes in
  `.agents/README.md` say which file owns a fact. A fact that moves into a document ticket 04 audited is
  written there as the rule says.
- **A fix that changes what a skill does** is not made. List it under `## Needs the developer` in `notes.md`:
  the file, the breach, and the fix proposed. A fix changes what a skill does when a run of the skill would
  take another step, skip one, or decide differently after it.
- **A step number** inside the file that holds the step stays. A step number of another file becomes an
  anchor link.
- **A template** is copied into a task folder, where a relative link out of the skill's folder no longer
  resolves. Keep that in mind when a reference in a template comment becomes a link: the comment is guidance
  for the skill that fills the template, and the rule does not bind the task folder the copy lands in.
- **A heading that is renamed or moved** takes a search of home and of every child for its title. A link in
  home is fixed here. A child's file that names the title is recorded in `notes.md`, and is fixed in the
  child's own ticket when the child is `frontend`.
- **Left as they are**: the linked skills of a child, the decision records and the task folders.

## Leaf worklist

- [x] 1 `[agent]` Audit and fix `grill-the-task`, `to-spec` and `to-tickets`
- [x] 2 `[agent]` Audit and fix `implement-ticket` and `implement-task`
- [x] 3 `[agent]` Audit and fix `process-task-inbox` and `finalize-task`
- [x] 4 `[agent]` Write the breaches by statement, and the fixes that need the developer, in `notes.md`
