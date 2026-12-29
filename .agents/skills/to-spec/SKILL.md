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

This skill runs **once** per task:
[the spec is write-once](../../reference/tasks/concepts.md#the-spec-is-write-once). It is for a task that needs
a spec, and [not every task needs one](../../reference/tasks/README.md#not-every-task-needs-a-spec).

## Read first

- [`concepts.md`](../../reference/tasks/concepts.md), above all
  [What the spec holds, and what it doesn't](../../reference/tasks/concepts.md#what-the-spec-holds-and-what-it-doesnt).
- [`structure.md`](../../reference/tasks/structure.md), for [The tree](../../reference/tasks/structure.md#the-tree)
  of a task folder and its [File ownership](../../reference/tasks/structure.md#file-ownership).
- [`project.md`](../../reference/tasks/project.md), and the child's local parts as
  [it says](../../reference/tasks/project.md#read-the-childs-local-parts).

The child of this skill is the lead. In a spanning task too, read the local parts of the lead alone.

## Step 1 — Write the spec and questions

Make the task folder in the lead, named as [The tree](../../reference/tasks/structure.md#the-tree) says. Write
files:

- **`spec.md`** from [`spec-template.md`](spec-template.md), with the header rows and the notes the child's
  `spec-template-local.md` adds.
- **`questions.md`** from [`questions-template.md`](questions-template.md).

Write them in the lead as it is checked out, detached or on another branch. Step 2 cuts the branch after the
gate, and the two untracked files move onto it. The header's `Feature branch` row is the lead's branch
([Task branches](../../reference/tasks/branches.md#task-branches)).

**The header holds only rows with something to say.** Drop a row, and keep the `Demo` row, as the comment
under the template's header says.

**A spanning task gets the `Task repositories` table** of the template. Take the repositories and the order
from the conversation. Where the conversation left the order open, write the order you recommend and say so
at the gate below.

**Show the developer the files and get their confirmation of the content — this is the run's one gate.**

## Step 2 — Branches and draft PR

The content confirmation in Step 1 is the only prompt. Once it's given, run this sequence **without asking
again** — it authorizes the branches, commit, push, and draft PR together:

1. **Branches** — [cut the branches](../../reference/tasks/branches.md#cut-the-branches) of the task. When the
   script refuses, the sequence stops with it.
2. **Commit** — in the lead, commit `spec.md` and `questions.md` as the branch's first commit.
3. **Draft PR** — hand off to the `create-pr` skill, in its
   [draft-placeholder mode](../create-pr/SKILL.md#mode-a--draft-placeholder-spec-time), for the lead's branch →
   `main`. The draft opens this early so that the branch receives the work ticket by ticket where colleagues
   can see it. The other task repositories get no pull request here.

End the run's last message with [the local part line](../../reference/tasks/project.md#the-local-part-line).
