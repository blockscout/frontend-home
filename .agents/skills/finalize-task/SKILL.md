---
name: finalize-task
description: >-
  Land a finished task — prune the working files (keep spec.md), flip the draft PR to ready, run
  the review loop, deploy the spec's demos, report.
disable-model-invocation: true
---

# Finalize task

Land a task whose every `progress.md` box is checked. Five steps, in order, each a handoff: prune the
disposable working files, finalize the PR, run the review loop, deploy the demos, report. For why only `spec.md`
survives, read [Disposability and pruning](../../reference/tasks/concepts.md#disposability-and-pruning). The
developer returns to a PR that is reviewed, green and deployed, with the review history on its threads.

## Read first

- [Find the task](../../reference/tasks/branches.md#find-the-task): its folder and its task repositories.
- [`project.md`](../../reference/tasks/project.md), and the child's local parts as
  [it says](../../reference/tasks/project.md#read-the-childs-local-parts). Step 4 takes `## Demo` from
  `project-local.md`.

## A spanning task lands in order

A spanning task runs the prune step here, in the lead. Then it follows
[`land-in-order.md`](land-in-order.md) for the rest.

A task in one repository runs the five steps below as they are.

## Step 1 — Prune

Confirm the task is done: every box in `progress.md` is checked. If any is unchecked, stop and report which
ticket is unfinished — there is nothing to land yet. An `inbox.md` with a section whose status is `pending`
is a stop as well: context the task never absorbed cannot land. Tell the developer to run
`process-task-inbox`.

Then delete the disposable files, keeping only `spec.md` in the task folder: every other entry of
[The tree](../../reference/tasks/structure.md#the-tree), a `review-<tag>.md` included.

Commit the deletions on the task's branch as the task's final commit, written as
[A commit on a task branch](../../reference/tasks/branches.md#a-commit-on-a-task-branch) says.

**Done when**: the task folder holds `spec.md` alone and the prune commit exists.

## Step 2 — Finalize the PR

Hand off to the `create-pr` skill in its
[finalize-draft mode](../create-pr/SKILL.md#mode-b--finalize-a-draft-into-ready-for-review). Making the draft
ready starts the Checks workflow.

**Done when**: the PR is ready for review and `HEAD` equals its `headRefOid`.

## Step 3 — Review loop

Hand off to the `review-loop` skill on the PR, with no reviewer or model
override unless the developer gave one for this run. The loop pauses only on a `needs-human` finding — that
pause is the loop's, not this skill's: answer it as the loop says and let the loop continue.

The loop ends one of two ways, and the way decides step 4:

- **Cleared and green** — the review outcome is `cleared` and the Checks run for the pushed `HEAD` is
  green. Continue to step 4.
- **Stopped short** — a bound hit, a reviewer failure after its retry, a timeout. Skip step 4: a demo of
  unreviewed code is what the loop exists to avoid. Carry the loop's report into step 5.

**Done when**: the loop has reported, and the PR is in the consistent pushed state its report confirms.

## Step 4 — Deploy the demos

Only after a loop that ended cleared and green, and only in a child whose `project-local.md` has a `## Demo`
section. Read the `Demo` row from `spec.md` and deploy its entries the way that section says. `none` deploys
nothing. In a child without the section, go on to step 5.

**Done when**: every entry has a successful run and a URL, or there is nothing to deploy, or the report names
each entry that did not deploy and its failed run.

## Step 5 — Report

Fire a `PushNotification` with the PR url and one line: the loop outcome (cleared and green, or why it
stopped) and the number of demos deployed.

Then report in the terminal, as clickable Markdown links where there is a url:

- The PR.
- The review outcome and the number of rounds, from the loop's report.
- The CI status: the Checks run for the final `HEAD` and its conclusion.
- The demo URLs, one per deployed entry, or that none deployed and why (`none`, no demos in this child, or the
  loop stopped short).
- Anything left open: `deferred` nits and `answered` human threads on the PR, a loop stop and its reason.
- [The local part line](../../reference/tasks/project.md#the-local-part-line), last.

**Done when**: the notification is sent and the report is printed.
