# 08 — Audit `frontend`'s instructions, README, rules, reference documents and local parts

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 08 of #74 |
| Repository | frontend |
| Blocked by | T05, T06, T07 |

## What to build

The documents of `frontend` that hold its own facts, and the files it adds to home's rules, skills and
reference documents, follow the rule for agent documents. Home's documents are settled by now, so each home
document and each section title that a file of `frontend` names is checked against home as it is on the task
branch.

This is requirements 16, 17 and 18 of the spec, for the files below.

**The files**, all in `frontend`:

- `.agents/AGENTS.md`
- `.agents/README.md`
- every file under `.agents/rules/`
- every file under `.agents/reference/`
- every local part of a home skill: the `*-local.md` files under `.agents/skills/`

## Acceptance criteria

How to verify: read `## Needs the developer` in this ticket's `notes.md`, and tell the session which of its
fixes to make. An empty list confirms the criterion.

- [ ] Every file above was read in full against every statement of home's `.agents/rules/agent-docs.md`.
- [ ] No file above breaks a statement of the rule, apart from the fixes listed under
      `## Needs the developer`.
- [ ] Every reference from a file above to a section of another file of `frontend` is an anchor link, apart
      from those listed under `## For the move of the pin` in `notes.md`.
- [ ] A reference into home names the home document by name and its section by title, as requirement 3 of the
      spec says. Each such name and title exists in home as written.
- [ ] A term of home's glossary is used as written and is not defined again.
- [ ] The person in the session is "the developer" in every file above.
- [ ] Each child's file that the `notes.md` of tickets 04 to 07 records for `frontend`, and that is among the
      files above, is fixed.
- [ ] This ticket's `notes.md` lists the breaches that were found and fixed, grouped by the statement of the
      rule.
- [ ] `pnpm lint:doc-links` and `pnpm lint:cspell` pass in `frontend`.
- [ ] `pnpm lint:doc-links` passes at the home root.
- [ ] `(human)` Each fix that `notes.md` lists as changing what a skill does is agreed or rejected by the
      developer, and the agreed ones are made.

## Details

- **A fix** moves a fact to the file that owns it, or replaces a restatement with a link. A local rule and a
  local part hold only what `frontend` adds: a line that restates the home file it adds to is removed.
- **A fix that changes what a skill does** is not made. List it under `## Needs the developer` in `notes.md`:
  the file, the breach, and the fix proposed. A fix changes what a skill does when a run of the skill would
  take another step, skip one, or decide differently after it.
- **A fact that belongs in home** stays in `frontend` and is listed under `## Needs the developer`. Home's
  tickets are done, and moving it is a change to home.
- **`frontend`'s own link check** has no in-page anchor check: its pin of home is not moved in this task. The
  run at the home root does not read these files. Check each in-page anchor link written here by hand
  against the headings of its file, and write its anchor as GitHub gives it.
- **A heading with a dash or an ampersand between two words** has two hyphens in its anchor on GitHub, as in
  `step-5--close`. `frontend`'s own link check rejects that anchor until its pin moves. A reference to such a
  section of another file stays as it is. List it under `## For the move of the pin` in `notes.md`, with the
  file and the line: the pull request that moves the pin makes it an anchor link.
- **Left as they are**: the task folders, the decision records, `.agents/GLOSSARY.md`, the code templates,
  and `frontend`'s own skills, which are ticket 09.
- `notes.md` is in this ticket's folder, in the lead.

## Leaf worklist

- [ ] 1 `[agent]` Audit and fix `AGENTS.md` and the README
- [ ] 2 `[agent]` Audit and fix the rules
- [ ] 3 `[agent]` Audit and fix the reference documents and the local parts
- [ ] 4 `[agent]` Write the breaches by statement, and the fixes that need the developer, in `notes.md`
