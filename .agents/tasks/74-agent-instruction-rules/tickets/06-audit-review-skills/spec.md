# 06 — Audit home's review skills

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 06 of #74 |
| Repository | frontend-home |
| Blocked by | T04, T10 |

## What to build

The skills that review a change and take it to a pull request follow the rule for agent documents. These
skills call each other, so the audit looks hardest at two statements: a document that others call does not
name its callers, and what a caller adds stays in the caller.

This is requirements 12, 15, 17 and 18 of the spec, for the files below.

**The files**: every markdown file of these skills under `.agents/skills/`.

- `review-changes`
- `review-loop`
- `resolve-review`
- `create-pr`

## Acceptance criteria

How to verify: read `## Needs the developer` in this ticket's `notes.md`, and tell the session which of its
fixes to make. An empty list confirms the criterion.

- [ ] Every file above was read in full against every statement of `.agents/rules/agent-docs.md`.
- [ ] No file above breaks a statement of the rule, apart from the fixes listed under
      `## Needs the developer`.
- [ ] Every reference from a file above to a section of another file is an anchor link.
- [ ] No file above defines a glossary term again.
- [ ] The person in the session is "the developer" in every file above.
- [ ] A term that more than one file of home's instruction set uses, and that the glossary lacked, has an
      entry there.
- [ ] This ticket's `notes.md` lists the breaches that were found and fixed, grouped by the statement of the
      rule.
- [ ] `pnpm lint:doc-links` and `pnpm lint:cspell` pass in home.
- [ ] `(human)` Each fix that `notes.md` lists as changing what a skill does is agreed or rejected by the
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
- **`prose-smells.md` and the Standards axis** were changed by ticket 03. Audit them like the rest, and keep
  what requirements 4 and 6 of the spec ask of them.
- **A heading that is renamed or moved** takes a search of home and of every child for its title. A link in
  home is fixed here. A child's file that names the title is recorded in `notes.md`, and is fixed in the
  child's own ticket when the child is `frontend`.
- **Left as they are**: the linked skills of a child, the decision records, the task folders, and
  `run-reviewer.sh`.

## Leaf worklist

- [ ] 1 `[agent]` Audit and fix `review-changes`
- [ ] 2 `[agent]` Audit and fix `review-loop`
- [ ] 3 `[agent]` Audit and fix `resolve-review` and `create-pr`
- [ ] 4 `[agent]` Write the breaches by statement, and the fixes that need the developer, in `notes.md`
