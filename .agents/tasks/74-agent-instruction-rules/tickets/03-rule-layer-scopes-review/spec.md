# 03 — The rule for agent documents, the layer scopes and the review

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 03 of #74 |
| Repository | frontend-home |
| Blocked by | T02 |

## What to build

A developer or an agent who opens a file under `.agents/`, in home or in a child, gets the rule that says how
an agent document is written. The README of home's agent configuration says what each layer of the instruction
set holds and what it must not hold. A review reports a breach of the rule as a breach and cites it.

This is requirements 1 to 6 of the spec.

## Acceptance criteria

- [x] `.agents/rules/agent-docs.md` exists. Its `paths` and `globs` match a file under a `.agents` folder at
      any depth, so a file of home and a file of a child both match.
- [x] `.cursor/rules/agent-docs.mdc` links to it.
- [x] The rule says that it does not bind a task folder or a decision record.
- [x] The rule states each of the eight statements of requirement 2, and the one exception of requirement 3.
- [x] The rule follows its own statements.
- [x] `.agents/README.md` has the layer scopes: for each of the seven layers of requirement 5, what it holds
      and what it must not hold.
- [x] `.agents/skills/review-changes/prose-smells.md` says that a defect the rule covers is reported as the
      breach, with no smell label.
- [x] `prose-smells.md` keeps its test for picking a file and links to the layer scopes. It has no table of
      where a fact goes.
- [x] The nine smells of `prose-smells.md` are otherwise unchanged.
- [x] The Standards axis of `.agents/skills/review-changes/axes.md` has the reviewer read the rule for a diff
      under `.agents/`, report a breach of it and cite it.
- [x] `pnpm lint:doc-links` and `pnpm lint:cspell` pass in home.

## Details

- The rule links the glossary of ticket 02 where it says that a glossary term is used as written.
- The rule is always in context while a document is edited. Keep it to the statements, each with the one
  example or test a reader needs to apply it.
- After the rule is written, read one file under `.agents/` of home and one under `frontend/.agents/`. When
  the rule's text does not arrive with the read, record what was tried in this ticket's `notes.md` and say so
  in the report.
- The axis already reads home's rules that match the touched files, and already cites a broken rule. Edit
  `axes.md` only where that does not yet cover this rule.
- `prose-smells.md` says that a child's local file adds rows to the table this ticket removes. That sentence
  goes with the table. `frontend` has no such local file.
- A consequence under "Picking the file" that the layer scopes now state is not said twice.

## Leaf worklist

- [x] 1 `[agent]` Write the rule and its Cursor link
- [x] 2 `[agent]` Write the layer scopes in the README
- [x] 3 `[agent]` Point the prose smell baseline and the Standards axis at the rule and the layer scopes
