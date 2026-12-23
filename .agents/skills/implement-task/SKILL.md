---
name: implement-task
description: >-
  Run a scoped task to its landed PR from one orchestrator session — a worker sub-agent per ticket,
  then one for the land step; the developer is asked in only at human touchpoints.
argument-hint: "[--no-finalize]"
disable-model-invocation: true
---

# Implement task

Turn this session into the **orchestrator** of a scoped task, on the already-checked-out feature branch. The
orchestrator delegates: one fresh **worker** sub-agent runs `implement-ticket` per ticket, one after another,
and a last worker runs `finalize-task`. The developer is called in only at a **touchpoint**, a point where a
worker needs a person. The ticket model and the files read below are in
[`concepts.md`](../../reference/tasks/concepts.md) and [`structure.md`](../../reference/tasks/structure.md).

## Invocation

```
/implement-task                  every runnable ticket, then finalize-task
/implement-task --no-finalize    every runnable ticket, then stop
```

A re-run resumes the task. The state is `progress.md` and the tickets' leaf boxes, and this session stores
none of its own.

## What the orchestrator does itself

The orchestrator **reads state, spawns, relays and notifies**. Its whole toolset for a run:

- **Read** the task folder's files, the list of a repository's local files, and `git status` and `git log`
  in the lead and in a ticket's repository.
- **Spawn** a worker, and **resume** one with `SendMessage`.
- **Print** a worker's text, and fire `PushNotification`.

Every edit, check, commit, push and fix belongs to a worker. When something needs doing that this list does
not hold, hand it to the ticket's worker or stop the run (step 5).

## Step 1 — Readiness

1. Confirm the Agent tool and `SendMessage` are available. Outside Claude Code they are not: say so, point
   the developer at `implement-ticket <NN>` run by hand, and stop.
2. Find the task from the branch, by "Find the task from a branch" in `structure.md`: the task folder is in
   the lead. Read `progress.md`, `questions.md`, `inbox.md` if present, and each ticket's `Blocked by` and
   `Repository` rows. A ticket is in the repository its `Repository` row names, or in the lead when it has no
   such row.
3. If `inbox.md` has a section whose status is `pending`, tell the developer to run `process-task-inbox`
   and stop. This is the inbox gate `concepts.md` defines, applied before any worker is spawned.
4. List the local files for `implement-ticket` of every repository a ticket is in, and the lead's for
   `finalize-task`, with the command in [`project.md`](../../reference/tasks/project.md). In a spanning task,
   list them for `finalize-task` in every row of the spec's `Task repositories` table. Run the command once
   for each repository and keep the lists apart. For home the list is
   [`project-home.md`](../../reference/tasks/project-home.md). Every brief carries the list of its repository, so
   a worker never takes a file it did not look for as a file that is not there.

**Done when**: the task folder, every ticket's blockers and repository, and the local files of each of those
repositories are known, and no inbox section is pending.

## Step 2 — Pre-flight

Pick the first ticket and spawn its worker (step 3, items 1 and 2). Then end the turn with one message: the progress
list as it stands.

```
- [x] 01 → tickets/01-api-resource/
- [ ] 02 → tickets/02-list-page/          👨‍💻 touchpoint
- [ ] 03 → tickets/03-filters/            ⛔ blocked by Q02
- [ ] 04 → tickets/04-details/            ⛔ not scoped
```

- `👨‍💻 touchpoint` — the ticket's `spec.md` holds an unchecked `[human]` leaf or a `(human)` criterion.
- `⛔ blocked by <ids>` — a `Q<NN>` entry that is not `resolved` in `questions.md`. A `T<NN>`
  entry gets no marker: it clears inside the run, when that ticket commits.
- `⛔ not scoped` — the folder holds a `brief.md` and no `spec.md`.

When no ticket is runnable, the list opens the step 5 report instead.

**Done when**: the turn's last message holds the list and names the running ticket, or it is the step 5
report that the list opens.

## Step 3 — Run the tickets

Repeat until no ticket is runnable. The first pass starts at item 3, with the worker the pre-flight spawned.
Pick and spawn only when no worker is in play.

1. **Pick the ticket.** A ticket is **runnable** when its box is unchecked, it has a `spec.md`, and every
   `Blocked by` entry has cleared: a `T<NN>` entry when that ticket's box is checked in `progress.md`, a
   `Q<NN>` entry when it is `resolved` in `questions.md`. Re-read both files for each pick. A
   runnable ticket with a leaf box already checked is half-done from an earlier run and goes first.
   Otherwise take the lowest `NN`.
2. **Spawn one fresh `general-purpose` worker**, in this tree, with this brief: read
   [`worker-brief.md`](worker-brief.md) at its absolute path and follow it, running
   [`implement-ticket`](../implement-ticket/SKILL.md) for ticket `<NN>`. The brief gives, each as an absolute
   path:
   - the **skill's `SKILL.md`**, which is in home;
   - the **root of the ticket's repository**, where the code and its branch are (`git rev-parse
     --show-toplevel` in that repository's directory). The worker runs every command of the work from there;
   - the **lead's root**, where the task folder is. For a ticket in the lead it is the same path as the one
     above, and the brief still gives both;
   - the **local files of the ticket's repository** for that skill from step 1, or that the repository has
     none. For a ticket in home, say that it is one and give `project-home.md`.

   One worker at a time: a ticket's uncommitted work fills the tree until its commit.
3. **Wait** for the worker and read the `STATUS:` line that opens its report.

   | Status | Then |
   | --- | --- |
   | `done` | Verify (below), print one line with the ticket and its commit subject, and pick the next ticket. |
   | `touchpoint` | Relay (step 4), then read the next report from this table. |
   | `not-runnable`, `failed` | Stop the run (step 5). |

**Verify a `done`** with reads only. Any mismatch stops the run (step 5).

- **A ticket in the lead**: the ticket's box is checked in `progress.md`, `git log` shows one new commit, and
  `git status` is clean apart from an `inbox.md`.
- **A ticket outside the lead**, in both repositories:
  - `git log` in the ticket's repository shows one new commit, the work commit. The line printed for the
    ticket gives its subject.
  - `git log` in the lead shows one new commit, made after the work commit. In it the ticket's box in
    `progress.md` is checked.
  - `git status` is clean in both, apart from an `inbox.md` in the lead.

  A worker that found the work commit already made says so in its report, and makes the lead commit alone.
  The ticket's repository then shows no new commit, and the work commit the report names is the last one on
  its branch.

**Done when**: every box in `progress.md` is checked, or no unchecked ticket is runnable.

- Every box checked → step 6.
- Unchecked tickets left, none runnable → stop the run (step 5), naming each ticket and its open blocker.

## Step 4 — Relay a touchpoint

1. Print the worker's report **verbatim**, minus its `STATUS:` line.
2. Fire a `PushNotification`: the ticket, or the pull request of a land pause, and what the developer is
   asked to do, in one line.
3. End the turn and wait.
4. Send the developer's reply **verbatim** to the **same** worker with `SendMessage`. The worker holds the
   ticket's context, so a hand-fix report and a bug to fix both go to it unread.

A ticket keeps one worker until it commits, across any number of these rounds.

Two replies are addressed to the orchestrator, and it acts on them instead of relaying:

- **"abort"** → stop the run (step 5).
- **"stop after this ticket"** → a flag the orchestrator keeps. Send the worker nothing: it is still
  waiting for its hand-off answer, so ask the developer for that answer and end the turn. Relay the answer,
  and every later reply on this ticket, verbatim as above. When the ticket reports `done`, verify it and
  stop the run (step 5) instead of picking the next ticket.

## Step 5 — Stop the run

A stop leaves the tree exactly as it is: the uncommitted work, the developer's fixes in it and the checked
leaf boxes are what the next run resumes from.

1. Send the worker in play, the ticket's or the land step's, one message: stop every background process it
   started, change nothing else, and report what is still running.
2. Stop a worker only when it is still running and that message cannot reach it. A worker that could not
   be messaged is named in the report instead.
3. Print the reason for the stop, the worker's report verbatim when it gave one, and the state: the open
   ticket, its checked leaf boxes, and whether the working tree holds uncommitted work. For a ticket outside
   the lead, say it of both trees, and name a work commit that has no lead commit yet.
4. Fire a `PushNotification` with the reason in one line, unless the developer asked for the stop.

**Done when**: the report is printed and no worker is running.

## Step 6 — Land

Skip this step under `--no-finalize`, and report that every ticket is committed.

Spawn one fresh `general-purpose` worker with the same [`worker-brief.md`](worker-brief.md), running
[`finalize-task`](../finalize-task/SKILL.md). Give it the skill's `SKILL.md`, the lead's root as both roots, and
the lead's local files for that skill. In a spanning task, give it also the root of every other task
repository and that repository's local files for the skill. It needs no
confirmation: running this skill is the developer's go-ahead for every push, ready PR and demo deploy of the
landing. Merging stays the developer's.

Read its report as in step 3. A `touchpoint` here is one of two, and step 4 relays both the same way:

- **A `needs-human` block** from the review loop.
- **The pause after a pull request of a spanning task**, which
  [`land-in-order.md`](../finalize-task/land-in-order.md) defines. The developer merges the pull request or
  asks for a fix. Send the reply verbatim: the worker confirms the merge on GitHub and decides whether the
  next pull request starts.

One worker holds the whole landing, across every pause. On `done`, print the worker's report verbatim and
fire the `PushNotification` the report step of `finalize-task` describes: the worker has no notification of
its own. On `failed`, stop the run (step 5).

**Done when**: the land report is printed and the notification is sent.

## The local part line

Each worker's report ends with its local part line. Print one line for the whole run at the end of its last
message, whether the run landed or stopped: the local files the workers read, and everything they skipped.
When the workers read in several repositories, name each repository before its files, as `project.md` shows.
