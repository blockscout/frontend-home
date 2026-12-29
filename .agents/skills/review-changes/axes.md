# The review axes

One brief per axis. You are one axis: read **your** section and ignore the others. What the reviewer gave
you with this brief is established fact, the check results included, so do not re-run them. The change is in
the child, and [The child](SKILL.md#the-child) binds you as it binds the reviewer.

Read [`glossary.md`](../../rules/glossary.md) first, when its text is not in your context.

Whenever you read a file of this skill, read its
[local part](../../README.md#local-parts-of-a-skill-in-a-child) too when the reviewer's list has it. With
none listed, the child adds nothing.

## What every axis returns

Findings in this shape, and nothing else. No preamble, no summary.

```
severity: blocker | major | nit
needs-human: yes | no
location: <path>:<line>
claim: <what is wrong — quote the code>
fix: <one or two lines>
```

Report every in-bounds finding you have, ranked most severe first; the count is uncapped. Each finding is
capped at **120 words** of prose — quoted code does not count. Severity here is your own read; the
reviewer recalibrates across axes.

## Spec axis

Read the spec (path given) and the diff. Its **Functional Requirements** are the contract: take each one in
turn and report whether the diff actually satisfies it, quoting the requirement behind each finding. Then
report what the requirements don't cover: behaviour in the diff the spec never asked for, and requirements
that look implemented but are implemented wrongly. Anything the spec's **Out of scope** section names is
not a finding.

The spec can be outside the child. In a spanning task the
reviewer also lists the other task repositories, each with the command that prints its diff. A
requirement can be met there, in part or in whole:

- Before you report a requirement as missing or wrong, read the diff of each listed repository.
- Raise a finding only on the child's diff. Every `location` is a path in the child.
- Leave a defect in another repository's diff to that repository's own review.

## Standards axis

Read the rules whose `paths` match a touched file, the child's `.agents/rules/*.md` and home's in
[`../../rules/`](../../rules/), every `CONTEXT.md` for directories the diff touches, the documents the
reviewer gave you, and **one** smell baseline with its local part, picked by what the diff touches:

| The diff touches | Baseline |
| --- | --- |
| code | [`smells.md`](smells.md) |
| the instruction surface — `.agents/**`, `AGENTS.md`, any `CONTEXT.md`, `.cursor/**`, `.github/*instructions*` | [`prose-smells.md`](prose-smells.md) |
| both | both, each applied only to the files it governs |

Task specs under `.agents/tasks/**` are not the instruction surface — the Spec axis reads those as the
source of truth rather than reviewing them as instructions.

Report: places the diff breaks a documented rule — **cite the rule file and the rule** — and smells from the
baseline, each named and quoted. A documented rule can be a hard breach; a smell is always a judgement call.
Skip anything the checks already cover.

## Correctness axis

Read the touched files **in full**, plus the files the change depends on — a hunk-only read produces exactly
the shallow findings that make developers stop trusting review. Report: 
- logic errors; 
- mishandled loading / empty / error / pagination paths; 
- places where the types claim something the runtime does not; 
- tests that assert the framework or the mock rather than real behaviour (per home's
[What a good test is](../../rules/tests-unit.md#what-a-good-test-is)).

## Out of bounds

The [Out of bounds](SKILL.md#out-of-bounds) list binds every axis, and so does `## Not a finding` in
the child's `SKILL-local.md` when the reviewer's list has that file. Read the list before you report,
and that section when the file is listed: a finding either names is dropped whichever axis raised it. With
no `SKILL-local.md` listed there is nothing more to read, and the child adds no entry.
