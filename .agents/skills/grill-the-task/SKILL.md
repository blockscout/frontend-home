---
name: grill-the-task
description: >-
  Grill a task (GitHub issue) into implementable work.
disable-model-invocation: true
---

# Grill the task

Task issues arrive thin — a title and a couple of links. This skill closes the gap: research
everything researchable, then grill the developer about everything that is a *decision*, tracking what they
can't answer as open questions for the responsible people. Input is a GitHub issue URL.

## Read first

The issue URL names the task's lead. The lead is the active child of this run, whichever other repositories the
task changes. A lead that is home gives no active child. When the URL's repository is neither home's nor in
home's `children.txt`, ask which child the task is for. Then read:

- [`project.md`](../../reference/tasks/project.md), and the child's local parts as
  [it says](../../reference/tasks/project.md#read-the-childs-local-parts). The steps below name the section they
  take from one.
- [`TEAM.md`](../../reference/TEAM.md) — for the contacts of Step 2 and the destinations of Step 3.
- [The ticket model](../../reference/tasks/concepts.md#the-ticket-model) and
  [`delegation.md`](../../reference/delegation.md) — for what the interview does not need to ask.

## Step 1 — Research

Always investigate the question against **primary sources** — official docs, source code, specs, first-party APIs —
not a secondary write-up of them. **Never ask the developer something that can be looked up** — but do ask,
immediately, when something **blocks the research itself**: a UI task has no mockup link, it's unclear which
instance an endpoint is deployed on (staging or production?), a linked doc is inaccessible, a named resource
can't be found in the codebase. Ask to unblock the lookup rather than guessing or silently skipping a source.
Gather, in roughly this order, each only where the task has it:

1. **The issue** — `gh issue view <n> --repo <owner>/<repo> --json
   number,title,body,author,labels,state,assignees,comments,url` (needs `gh`; follow the
   `check-github-cli` skill if unsure). Read every linked resource that is accessible: other issues, docs
   pages, Notion pages (via the Notion MCP tools, if connected).
2. **The codebase** — what already exists: similar features to mirror, the modules the task can build on,
   terms from the child's `.agents/GLOSSARY.md`.
3. **The API** — for every endpoint the issue names, fetch a real sample response. Note
   pagination/sorting/filtering params and whether the API is production-deployed or staging-only.
4. **Figma mockups** — enumerate the Figma links the task carries: one node link per screen and per
   state, hidden layers ignored. Record the links for the spec's UI inventory. List the icons and other
   visual assets the mockups show that the repo lacks, and ask the developer to save them into the repo, in the
   place `## Visual assets` of `project-local.md` gives.

`## Research` of the child's `SKILL-local.md` adds to these entries and to the cross-checks below.

Then run the mechanical cross-checks that apply; every mismatch becomes an open question for the backend owner or
PM:

- **Mockup ↔ API sufficiency** — for each element/column a mockup displays, confirm the sample API response
  actually contains that data (e.g. the mockup shows a `receiver` column but the list item model has no
  receiver hash → open question).
- **Field propagation** — when the task adds a new field to an existing model, enumerate **every** UI surface
  that displays that piece of information and verify each backing resource carries the new field — including
  proxy paths, where one service passes on another's data.

Research is complete when every linked source is read or flagged inaccessible, every named endpoint has a
real sample response, and each cross-check that applies has run with every mismatch recorded as an open question.

## Step 2 — The interview

**Invoke the `grilling` skill** and run the interview under its discipline. Skip anything the research already answered.

**Start by picking the task's contacts**: for each team in `TEAM.md` the task involves, ask which member
owns this task, recommending the member marked ✓ in that team's Default column — and record that ✓ member
whenever the developer has no task-specific pick. These go into the spec header, and Step 3 routes each open
question to the contact that owns it. Don't ask what can be inferred: when the issue's author maps to a
roster member of the relevant team (match the GitHub handle in `TEAM.md`), record them as that
team's contact without asking — the PM slot in particular is usually just the task's author. When the
developer doesn't know an answer, don't press — record the question with the owning contact and move on. A
task can involve no other team, as a change to tooling often does. It then has no contacts, and an open question
is the developer's own.

Cover these domains, each only where the task actually reaches it — a one-line bug fix touches almost none
of them, and marching through all of them regardless is how a five-minute task turns into a twenty-minute one:

1. **Goal & users** — what problem, for whom.
2. **Data & API** — anything Step 1 left open: readiness of staging-only endpoints, missing params, and
   **which upcoming backend release ships the required API changes** — usually a question for the backend
   owner.
3. **UI inventory** — routes, navigation entry points (where do users find this?), cross-links to existing
   entity pages. Behavioral states and mobile behavior are standard — don't ask; the project skills'
   own inputs are `to-tickets`' to collect.

`## Interview domains` of the child's `SKILL-local.md` adds the child's own domains, and adds to these.

**The demo question** is asked on every task in a child whose `project-local.md` has a `## Demo` section, the
way that section says. In a child without one, ask nothing about a demo.

Testing is **not** an interview domain — the capability boundary in `delegation.md` settles it. Neither is human
verification: which acceptance criteria are `(human)` follows the test in
[Acceptance criteria](../../reference/tasks/concepts.md#acceptance-criteria). Only ask when one sits genuinely
on the line.

The interview is complete when every domain the task reaches is covered or explicitly skipped as
research-answered, the contacts are settled, and every unanswered question has an owner.

## Step 3 — Send open questions

Route every question the session couldn't answer to the person who owns it.

1. Group them by owner.
2. Pick each group's destination. Ask whether the task has a **dedicated Slack channel** only when the task
   is large enough to warrant a spec — big features often get one, and it changes the routing; otherwise
   assume there is none.
   - Task has a **dedicated feature channel** → **all** questions go there, API ones included.
   - Otherwise, **product questions go to the frontend channel** (see `TEAM.md`) — never a DM — so
     colleagues from other teams (QA in particular) build the same understanding of the feature.
   - Other questions (API, design) default to a DM with the owner.
   - When posting to a channel, **always mention the addressee** — `<@member ID>` from `TEAM.md`
     (people missing from the roster: resolve by name via `slack_search_users` and suggest adding them).
3. Draft one message per owner, as [`slack-message.md`](../../reference/slack-message.md) says: brief task context (issue link), the questions, and why they block progress.
4. **Show every draft (with its destination) to the developer and wait for explicit approval** — never send
   unreviewed *new* outreach. (In-thread follow-ups on a thread already approved here are exempt — see
   [Watch for replies](#watch-for-replies-and-drive-each-question-to-settled) below.)
5. Send (`slack_send_message`), then keep each thread's permalink for the question's `questions.md` entry.

If the Slack MCP tools are unavailable, record the questions with owners anyway and tell the developer to route
them manually.

Outreach is complete when every question has a recorded permalink — or an explicit note that the developer
routes it manually.

### Watch for replies and drive each question to settled

Once the questions are sent, don't hand the reply round-trip back to the developer to poll. Run the
**`slack-subscribe`** skill — one registration per `pending` question thread (the channel id and parent
`ts` from each `slack_send_message` you just sent), all in this turn — then stop once; a settled question
is unsubscribed the same way. Outside
local Claude Code that skill stops at its readiness check, and the developer polls manually as before.

Each forwarded reply arrives as a cross-session message carrying its `thread_ts`. Read the thread with
`slack_read_thread`, then for the question that thread belongs to:

- **Assess** the reply against the question's `Resolved when:` criterion — session-held here, since this
  runs before `to-spec`; it only becomes a `questions.md` line once `to-spec` writes one.
- **Insufficient** → send a clarifying **follow-up to the colleague directly, in the same thread, without
  developer approval** — this is continuing a conversation the developer already opened. Cap: **3**
  consecutive follow-ups per question, then escalate. Opening a *new* thread or contacting a *new* person
  stays approval-gated (Step 3 rules unchanged).
- **Sufficient** → **propose in the session chat**: the answer arrived, the proposed resolution, and the
  edits it implies. **Edit no file.** Apply only after the developer accepts in-session. Where the answer
  lands depends on how far the task has come: once `to-spec` has run, fold it into `questions.md` as
  [The spec is write-once](../../reference/tasks/concepts.md#the-spec-is-write-once) says — so
  `implement-ticket`'s question gate never releases work the developer hasn't read; before that (still
  grilling, or a small task that never gets a spec), hold it in session to inform the forthcoming spec or to
  unblock the in-session implementation.
- **Escalate** (one line: which task/question and why it's stuck) when the answer needs
  knowledge only the developer has, the 3-follow-up cap is hit, or the colleague goes silent.
  Claude Code: `PushNotification` with that line. Cursor: the same line in this session chat — Cursor has
  no OS nudge.

Every message posted to a colleague carries a disclosure — they must be able to tell they're in a
technical back-and-forth with an agent — [Attribution](../../reference/slack-message.md#attribution).

## Step 4 — Size and hand off

Decide whether the task needs a spec, by the test of
[Not every task needs a spec](../../reference/tasks/README.md#not-every-task-needs-a-spec).

- **Small task** — implement it in this same session, as [A small task](#a-small-task) says.
- **Larger task** — suggest proceeding with the `to-spec` skill **in this same session**.

End the message with [the local part line](../../reference/tasks/project.md#the-local-part-line).

### A small task

A small task has no spec, so the session holds what a spec would: the repositories the work is in. A small
task with work outside the lead is a spanning task, and is still implemented here.

1. **[Cut the branches](../../reference/tasks/branches.md#cut-the-branches) before the first edit**, naming
   every repository the work is in beyond the lead.
2. **Implement** the work, each change in its repository and on that repository's branch. If a `pending`
   question blocks the work, wait for the reply and pick the implementation back up here.
3. **Open the pull requests**:
   - **Work in the lead only** → hand off to the `create-pr` skill.
   - **A spanning task** → agree the order of the pull requests with the developer, recommending one. Then
     hand each repository to `create-pr` in that order, with the repository as the active child and its
     closing fact: the last pull request closes the issue, and every other one is part of it.
