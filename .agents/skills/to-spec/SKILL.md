---
name: to-spec
description: >-
  Turn the current conversation into a task spec and publish it as a draft PR: no interview, just synthesis of what you've already discussed.
disable-model-invocation: true
---

# To spec

Turn the finished conversation into a task's `spec.md` and `questions.md`. **Synthesize what the
conversation already settled; do not interview** — the decisions and the open questions were made in the
session that hands off here. This skill's whole job is writing them down and bootstrapping
the draft PR.

This skill runs **once** per task. The spec is write-once: there is no update or merge mode. What that
means, and why answers never rewrite it, is in `concepts.md`. Not every task gets a spec — see "Not every task
needs a spec" in [`README.md`](../../reference/tasks/README.md).

## Read first

- [`concepts.md`](../../reference/tasks/concepts.md) — what the spec holds and what it doesn't, and write-once.
- [`structure.md`](../../reference/tasks/structure.md) — the task folder and its files.
- [`project.md`](../../reference/tasks/project.md), and the child's local files as it says.

## Step 1 — Write the spec and questions

Derive the task folder from the issue: `.agents/tasks/<issue-number>-<slug>/` in the child. Write files:

- **`spec.md`** from [`spec-template.md`](spec-template.md), with the header rows and the notes the child's
  `spec-template-local.md` adds.
- **`questions.md`** from [`questions-template.md`](questions-template.md).

Keep the spec an **index of decisions**, not a worklog — what to build and why, pointing at detail (its
Slack thread, the code, the PR) rather than copying it.

**The header holds only rows with something to say.** Drop a row the grilling left empty (no designer, no
backend owner, no feature channel) rather than filling it with `—`; `create-pr` and `finalize-task` read an
absent row as "none". The `Demo` row is the exception: in a child whose `project-local.md` has a `## Demo`
section it is always present, written from the grilling's demo answer the way that section says. In a child
without the section there is no such row.

**Show the user the files and get their confirmation of the content — this is the run's one gate.**

## Step 2 — Branch and draft PR

The content confirmation in Step 1 is the only prompt. Once it's given, run this sequence **without asking
again** — it authorizes the branch, commit, push, and draft PR together:

1. **Branch** — `issue-<number>` off `main`. Create/switch if needed and record it in the spec header.
2. **Commit** — commit `spec.md` and `questions.md` as the branch's first commit.
3. **Draft PR** — hand off to the `create-pr` skill (draft-placeholder mode, feature branch → `main`); it
   pushes and opens the draft. The draft opens this early so that the branch receives the work ticket by ticket
   where colleagues can see it.

End the run's last message with the local part line that `project.md` gives.
