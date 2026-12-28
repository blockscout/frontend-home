---
description: How an agent document is written, so that one file owns each fact
paths:
  - "**/.agents/**"
globs: "**/.agents/**"
alwaysApply: false
---
# Writing an agent document

A fact that two files state drifts: one copy is edited and the other stays. This rule binds every document
under `.agents/`, in home and in a child. It does not bind a task folder or a decision record.

## One file owns each fact

Other files link to that file and do not restate the fact. Before a new fact is written, read the
[layer scopes](../README.md#layer-scopes) to pick the file that owns it.

Test: when the fact changes, one file is edited.

## A defined term is used bare

A term that the glossary or the file itself defines is written without its definition beside it.

Test: cut the words that explain the term. A reader who has the definition loses nothing.

## One thing has one name

A term of [the glossary](./glossary.md) is written as the glossary writes it, with no synonym. A reader takes a
second name for a second thing.

Example: the person in the session is "the developer" in every document, never "the user".

## A pointer says when to open the target

A pointer gives the condition for reading the target. It does not say what the target holds: a summary is a
second copy, and it goes stale when the target changes.

Example: "Before the first commit, read `<file>`", not "`<file>` has the commit rules".

## A section of another file is referenced by an anchor link

`pnpm lint:doc-links` resolves an anchor link. Nothing resolves a quoted title or a step number, so neither
names a section of another file. A step number is allowed inside the file that holds the step.

```md
GOOD   the [layer scopes](../README.md#layer-scopes)
BAD    "Layer scopes" in the README
BAD    step 3 of `<skill>`
```

## A document that others call does not name its callers

What a caller adds stays in the caller. Naming the skill that owns an action is not naming a caller:
"`create-pr` opens the pull request" says whose step it is.

Test: a new caller takes no edit to the called document.

## A new variant of a workflow extends the file that owns the fact

A skill gets a line only where its own steps change.

Test: each file the variant edits owns a fact that changed, or has a step that changed.

## A mechanical step is tried as a check, then a hook, then a script

Before a step is written as an instruction, try its mechanical part as each of the three, in that order. A part
is mechanical when the same input gives the same output and no judgement is involved. The instruction covers
what is left.

Example: finding a task from its branches is home's `scripts/task.sh`. The instruction left to a skill is to
run it.

## The one exception: a child's file names a home document

A child's file names a home document by name, as "home's `honk.md`", and a section of it by title. A path out
of the child fails the child's link check.
