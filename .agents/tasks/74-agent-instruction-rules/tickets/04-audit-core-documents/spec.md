# 04 — Audit home's instructions, README, rules and reference documents

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 04 of #74 |
| Repository | frontend-home |
| Blocked by | T01, T03 |

## What to build

The documents of home that hold the shared facts follow the rule for agent documents. The skills link to
these documents, so they are audited first: after this ticket each fact here has its one home, and a section
that a skill will link to has its final heading.

This is requirements 12, 15, 17 and 18 of the spec, for the files below.

**The files**

- `.agents/AGENTS.md`
- `.agents/README.md`
- every file under `.agents/rules/`
- every file under `.agents/reference/`

## Acceptance criteria

How to verify: read `## Needs the developer` in this ticket's `notes.md`, and tell the session which of its
fixes to make. An empty list confirms the criterion.

- [x] Every file above was read in full against every statement of `.agents/rules/agent-docs.md`.
- [x] No file above breaks a statement of the rule, apart from the fixes listed under
      `## Needs the developer`.
- [x] Every reference from a file above to a section of another file is an anchor link.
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
  `.agents/README.md` say which file owns a fact.
- **A fix that changes what a skill does** is not made. List it under `## Needs the developer` in `notes.md`:
  the file, the breach, and the fix proposed. A fix changes what a skill does when a run of the skill would
  take another step, skip one, or decide differently after it.
- **A heading that is renamed or moved** takes a search of home and of every child for its title. A link in
  home is fixed here. A child's file that names the title is recorded in `notes.md`, and is fixed in the
  child's own ticket when the child is `frontend`.
- **Left as they are**: the decision records, the task folders, the skills, and the files the spec's "Out of
  scope" names.
- A fact that moves out of a skill into one of these files belongs to the ticket that audits the skill.

## Leaf worklist

- [x] 1 `[agent]` Audit and fix `AGENTS.md` and the README
- [x] 2 `[agent]` Audit and fix the rules
- [x] 3 `[agent]` Audit and fix the reference documents
- [x] 4 `[agent]` Write the breaches by statement, and the fixes that need the developer, in `notes.md`
