# 09 — Audit `frontend`'s own skills

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 09 of #74 |
| Repository | frontend |
| Blocked by | T08 |

## What to build

The skills that `frontend` owns follow the rule for agent documents. A fact that one of `frontend`'s rules or
documents owns is linked from a skill and not restated in it. With this ticket and 08, every document of
`frontend` that the spec puts in scope is audited.

This is requirements 16, 17 and 18 of the spec, for the files below.

**The files**: every markdown file of these skills under `frontend`'s `.agents/skills/`.

- `add-api-resource`
- `add-env-var`
- `add-new-page`
- `deploy-demo`
- `deprecate-env-var`
- `diagnose-bug`
- `publish-beta-types`
- `release`
- `resolve-api-url`
- `resolve-config-request`
- `triage-monitoring-event`

## Acceptance criteria

How to verify: read `## Needs the developer` in this ticket's `notes.md`, and tell the session which of its
fixes to make. An empty list confirms the criterion.

- [x] Every file above was read in full against every statement of home's `.agents/rules/agent-docs.md`.
- [x] No file above breaks a statement of the rule, apart from the fixes listed under
      `## Needs the developer`.
- [x] Every reference from a file above to a section of another file of `frontend` is an anchor link, apart
      from those listed under `## For the move of the pin` in `notes.md`.
- [x] A reference into home names the home document by name and its section by title, as requirement 3 of the
      spec says. Each such name and title exists in home as written.
- [x] A term of home's glossary is used as written and is not defined again.
- [x] The person in the session is "the developer" in every file above.
- [x] Each child's file that the `notes.md` of tickets 01 and 04 to 07 records for `frontend`, and that is
      among the files above, is fixed.
- [x] Every skill directory of `frontend` that holds a `SKILL.md` is in the file list above.
- [x] This ticket's `notes.md` lists the breaches that were found and fixed, grouped by the statement of the
      rule.
- [x] `pnpm lint:doc-links` and `pnpm lint:cspell` pass in `frontend`.
- [x] `pnpm lint:doc-links` and `pnpm lint:skill-links` pass at the home root.
- [x] `(human)` Each fix that `notes.md` lists as changing what a skill does is agreed or rejected by the
      developer, and the agreed ones are made.

## Details

- **A fix** moves a fact to the file that owns it, or replaces a restatement with a link. A fact that moves
  into a file ticket 08 audited is written there as the rule says.
- **A fix that changes what a skill does** is not made. List it under `## Needs the developer` in `notes.md`:
  the file, the breach, and the fix proposed. A fix changes what a skill does when a run of the skill would
  take another step, skip one, or decide differently after it.
- **A step number** inside the file that holds the step stays. A step number of another file becomes an
  anchor link. `frontend`'s local part of home's `to-tickets` names a step of `add-new-page`: when that
  step's heading changes, the local part changes with it.
- **A fact that belongs in home** stays in `frontend` and is listed under `## Needs the developer`.
- **These skills are linked into home**, so the run at the home root reads them, with its in-page anchor
  check. `frontend`'s own run has no such check: its pin of home is not moved in this task.
- **A heading with a dash or an ampersand between two words** has two hyphens in its anchor on GitHub, as in
  `step-5--close`. The run at the home root takes that anchor, and `frontend`'s own run rejects it until its
  pin moves. A reference to such a section of another file stays as it is. List it under
  `## For the move of the pin` in `notes.md`, with the file and the line: the pull request that moves the pin
  makes it an anchor link. An in-page anchor link is written as GitHub gives it.
- **Left as they are**: the task folders, the decision records, `.agents/GLOSSARY.md`, and the code templates
  under `add-new-page`.
- `notes.md` is in this ticket's folder, in the lead.

## Leaf worklist

- [x] 1 `[agent]` Audit and fix `add-api-resource`, `add-env-var`, `deprecate-env-var` and `publish-beta-types`
- [x] 2 `[agent]` Audit and fix `add-new-page`, `deploy-demo` and `release`
- [x] 3 `[agent]` Audit and fix `diagnose-bug`, `resolve-api-url`, `resolve-config-request` and
      `triage-monitoring-event`
- [x] 4 `[agent]` Write the breaches by statement, and the fixes that need the developer, in `notes.md`
