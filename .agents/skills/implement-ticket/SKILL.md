---
name: implement-ticket
description: >-
  Execute one ticket of a task spec.
disable-model-invocation: true
---

# Implement ticket

Execute a single **ticket** of a task, on the already-checked-out feature branch. It runs **once per
session, for one ticket**: a fresh session picks up the ticket, does it, and either commits it or hands off
at a human touchpoint.

## Invocation

`/implement-ticket <NN>` — the ticket number is **always required**, and the feature branch is assumed
checked out. In a spanning task that is the branch of the lead and of the ticket's repository.

## Read first

- [`concepts.md`](../../reference/tasks/concepts.md) and
  [`structure.md`](../../reference/tasks/structure.md) — the ticket model, and the branch and status conventions
  this skill relies on.
- [`delegation.md`](../../reference/delegation.md) — what is yours to do, with the child's
  `delegation-local.md`.
- [`project.md`](../../reference/tasks/project.md) — how to read a repository's local files. Step 1 says
  which repository's.

**The child is the ticket's repository**, which Step 1 finds. Where a step names the child, its local files,
its rules or its checks, take them from that repository. **The task folder is in the lead**: `spec.md`,
`progress.md`, `questions.md`, `inbox.md` and the ticket file are read and edited there. In a task in one
repository the two are the same repository.

## Step 1 — Load

Find the task from the branch, by "Find the task from a branch" in `structure.md`: the task folder is in the
lead. Read the main `spec.md`, the target ticket's
`tickets/NN-<slug>/spec.md`, `progress.md` and `questions.md`. If ticket `NN` has
only a `brief.md`, it isn't scoped — tell the developer to scope it with a `to-tickets` run, and stop. An
`inbox.md` with a section whose status is `pending` is a stop too: tell the developer to run
`process-task-inbox` first.

**Find the ticket's repository**: the `Repository` row of the ticket's header, or the lead when the header has
no such row. It is the active child until the run ends. Run every command of the work there, and read its
local files as `project.md` says.

In a spanning task, run `git -C <checkout> branch --show-current` in the lead and in the ticket's repository.
Each must be on the branch the spec's `Task repositories` table gives it. A repository on another branch, or
on none, is a stop: report the repository, the branch it is on and the branch the table gives.

**A work commit with no lead commit** is what an earlier run leaves when it ends between the two commits of a
ticket outside the lead (Step 6). Three signs together show it:

- the ticket's box in `progress.md` is unchecked;
- every leaf box and every criteria box in the ticket file is checked;
- `git status` in the ticket's repository is clean.

The work is then the last commit on the branch of the ticket's repository. Make the lead commit of Step 6
and nothing else, and name both commits in the report.

## Step 2 — Check runnable

Read the ticket's `Blocked by` list — the whole runnable test lives there, so check nothing else. Resolve
each entry by kind: a `T<NN>` entry must be checked in `progress.md`; a `Q<NN>` entry must be `resolved` in
`questions.md`. If every entry clears, proceed; otherwise report exactly which blockers are open and stop.

## Step 3 — Execute

Start at the **first unchecked** leaf and work in order, checking each box as it completes — resuming
after a human touchpoint skips the leaves already checked. Stop at the first **unchecked** `[human]` leaf
and hand off (Step 5).

**An `[agent]` leaf that names a skill** is done by that skill: open it and follow it, taking the answers to its
questions from the ticket's **Skill inputs**, under the skill's name.

**A style leaf** (the one linking a Figma node) takes the component to the mockup. Work from the mockup through the Figma MCP: `get_design_context` on the
linked node for structure, values and names, plus `get_screenshot`. Map what you see to the repo's
components and theme tokens yourself. `## Style leaf` of the child's `SKILL-local.md` says where the child keeps
the layout questions it has settled.

An icon or other visual asset the mockup shows and the repo lacks is a human touchpoint. Do not
pick a stand-in: leave the leaf unchecked and hand off at it (Step 5), naming the asset.

Every style leaf covers **all breakpoints**: the mobile node when the ticket links one, otherwise the
desktop layout adapted the way neighbouring views do. An item that is still with the designer is a
`Blocked by Q<NN>` edge on the ticket and nothing else — the leaf leaves no marker in the code for it.

**A cause you write down is a hypothesis** until a fix or a source confirms it. This holds in a note, a
doc, a code comment and your report. Label it as a hypothesis. When you write that something cannot be
done, cite the source that says so.

## Step 4 — Verify

Run both kinds of checks, with the commands from the child's own rules (`project-home.md` for a ticket in home):

- **Code quality** — every check `.agents/rules/code-quality-local.md` defines.
- **Unit tests** — the ones your change affects, as `.agents/rules/tests-unit-local.md` says.

`## Checks` of the child's `SKILL-local.md` adds to both. Run another kind of test only when that section names it.

Then walk the ticket's **acceptance criteria** and confirm each agent-checkable one holds, ticking its box once it
does. A `(human)` criterion is not yours to judge — it is a touchpoint Step 5 stops for.
Then compare what you built with the main `spec.md`. A **spec deviation** is a touchpoint Step 5 stops for too.

When the ticket's **How to verify** line names a command that starts the app and a route, open that route on the
dev server through the Playwright MCP, at a desktop and a mobile width, and look at what you built. Save a
screenshot with a relative path under `.playwright-mcp/`, such as `.playwright-mcp/<route>-mobile.png`: the
Playwright MCP refuses a path outside the workspace, the scratchpad included. A defect you can see
is yours to fix before the hand-off; what to probe follows from the leaf. The `(human)` criteria stay the
developer's — this pass is your own check, not their sign-off. When the check is over, stop the dev server
if this run started it. A server that was already running is the developer's and stays up.

## Step 5 — Close

Key the close to whether the ticket has any **human touchpoint** — a `[human]` leaf, a `(human)`
acceptance criterion, a spec deviation, or an asset the repo lacks (Step 3).

A **spec deviation** is work that goes beyond or against the main `spec.md`: its Functional Requirements,
Data & API or UI inventory. The developer rules on every one, so it is a touchpoint even on a ticket that
has no other. The ticket's own `spec.md` is yours to edit until it freezes, and a change there is never a
deviation.

- **No open touchpoint** — no unchecked `[human]` leaf, no asset still to add, no `(human)` criterion the developer has not
  yet confirmed, and no spec deviation the developer has not ruled on → commit (Step 6). Done. A ticket
  with no touchpoint at all lands here on its first run; a ticket whose touchpoints are all `[human]`
  leaves lands here once the last one is checked.
- **An open touchpoint** → stop and hand off. Stop at the first **unchecked** `[human]` leaf or at a style
  leaf waiting on an asset; or, when neither remains but an unconfirmed `(human)` criterion or an unruled spec deviation
  does, after implementing the leaves and **before** committing. Leave the work in the working tree and stop — nothing is
  committed, staged or stashed. For a ticket outside the lead that holds in both repositories: the work
  stays in the tree of the ticket's repository, and the checked boxes in the tree of the lead.

  A bug the developer reports during a hand-off is fixed in the working tree, on top of their own edits,
  which stay as they are. Then Step 4 runs again and the close is keyed again from the top of this step.

  Say what the developer does next, keyed to where the run stopped:

  - **At a `[human]` leaf** → **verify** in the running app and **fix** by hand; then check the leaf's
    box and ask the session to continue — it resumes from the next unchecked leaf (Step 3), never by
    re-invoking the skill.
  - **At a missing asset** → add it to the repo (`## Visual assets` of `project-local.md` says where) and ask the
    session to continue — it resumes the style leaf (Step 3).
  - **At the `(human)` criteria** → **verify** and **fix** by hand; on a ticket with a style leaf (one
    linking a Figma node), verify against the linked node at every breakpoint. Then confirm the criteria
    and ask the session to commit (Step 6).
  - **With a spec deviation**, at any of the stops above or as the only touchpoint → **rule** on the
    proposed amendment. For each deviation the hand-off quotes the `spec.md` line as it stands and as you
    would write it, or the new line and where it goes.
    - **Confirmed** → edit `spec.md` with the confirmed wording. The edit lands in the ticket's commit. For
      a ticket outside the lead, it lands in the lead commit (Step 6).
    - **Rejected** → the spec stands. Rework the code to it the way a reported bug is fixed (above),
      keeping the developer's edits. When Step 4 has already run, run it again.

    A ruling closes its deviation, not the ticket. After the last ruling, key the close again from the
    top of this step:

    - An unchecked leaf remains → resume Step 3.
    - Every leaf is checked and another touchpoint is still open → hand off again.
    - No touchpoint is open → commit (Step 6).

  When Step 4 stopped the dev server, say so and give the developer the command and the route to open, from the
  ticket's **How to verify** line. When the ticket has no such line, take the command from `## Running the app` of
  `project-local.md`.

  The stopping turn ends at its bullet, followed by the local part line that `project.md` gives.

## Step 6 — Commit

Tick the box of each `(human)` criterion the developer confirmed.

**A ticket in the lead takes one commit.** Check the ticket's box in `progress.md`, then **commit** the entire body of work — the box tick folded
into the commit so the worktree is clean after, except an `inbox.md` written mid-run, which stays
uncommitted for `process-task-inbox`. A plain descriptive subject, the repo's `Co-Authored-By`
trailer, and **no** `#issue` reference (the PR's `Resolves #N` already links it; a commit that names the
issue spams its timeline).

**A ticket outside the lead takes two commits**, in this order. Each has a subject, a trailer and no issue
reference as above, with the trailer of its own repository.

1. **The work commit**, in the ticket's repository: everything the ticket changed there. Its tree is clean
   after.
2. **The lead commit**, in the lead. Check the ticket's box in `progress.md`, then commit the task folder's
   changes: that box, the boxes of the ticket file, a confirmed spec deviation and the ticket's notes. Its
   subject names the ticket. The lead's tree is clean after, except an `inbox.md`.

The box in `progress.md` says that the work commit exists. Check it only after that commit.

End the run's last message with the local part line that `project.md` gives.
