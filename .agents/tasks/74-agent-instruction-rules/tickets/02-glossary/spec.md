# 02 — Home's glossary

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 02 of #74 |
| Repository | frontend-home |
| Blocked by | none |

## What to build

Home gets a glossary that loads in every session started in home. Each term that more than one file of home's
instruction set uses has one definition there, and no other document defines it again. A developer or an agent
who meets "lead" or "local part" in a skill already has its meaning, and a change to a meaning is an edit to
one line.

This is requirements 7 to 11 of the spec, and its decisions under "The rule and the glossary".

## Acceptance criteria

- [ ] `.agents/rules/glossary.md` exists. Its frontmatter has no `paths` and no `globs`, and
      `alwaysApply: true`.
- [ ] `.cursor/rules/glossary.mdc` links to it.
- [ ] `.agents/AGENTS.md` names the glossary in one line.
- [ ] The glossary holds every term requirement 9 lists. Each entry is one sentence, with a link to the
      section that holds the rules for the term.
- [ ] The entries are grouped under headings. The terms of the task workflow are one group, and its heading
      and the wording of its entries tie each term to a task.
- [ ] The glossary has no entry for "user".
- [ ] `.agents/reference/tasks/concepts.md` has no vocabulary section. Each rule that one of its entries
      carried is in that document, under the model it belongs to.
- [ ] Nothing in home's instruction set links to or names the removed section.
- [ ] `.agents/AGENTS.md`, `.agents/README.md` and the documents under `.agents/reference/` define no glossary
      term again. The rules for a term stay where they are.
- [ ] `.agents/skills/to-spec/spec-template.md` says who the user is in a task on a tool or an agent setup.
- [ ] `pnpm lint:doc-links` and `pnpm lint:cspell` pass in home.

## Details

- The glossary is a rule file so that it loads at launch, as "The rules contract" of `.agents/README.md`
  says. It is not the file `update-glossary` edits, and that skill is left as it is.
- The whole glossary is about 500 tokens. An entry that needs a second sentence carries a rule, and the rule
  belongs in the linked section.
- An entry of the vocabulary section that carries a rule is split: the sentence that says what the term is
  goes to the glossary, and the rule stays in `concepts.md`.
- A term that more than one file uses and requirement 9 does not list gets an entry too, when this ticket
  meets it. The audit tickets add the ones they find later.
- A definition of a glossary term inside a skill is left for the audit tickets, 05 to 07.
- Replacing "the user" with "the developer" across the documents is left for the audit tickets too.

## Leaf worklist

- [ ] 1 `[agent]` Write the glossary, its Cursor link and the line in `AGENTS.md`
- [ ] 2 `[agent]` Remove the vocabulary section of `concepts.md` and keep each rule under its model
- [ ] 3 `[agent]` Remove the second definitions from `AGENTS.md`, the README and the reference documents
- [ ] 4 `[agent]` Say who the user is in the spec template
