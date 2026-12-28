---
name: debrief-meeting
description: >-
  Debrief the latest team meeting: route each decision to its issue in the child it belongs to, file the new
  ones, post the summary.
disable-model-invocation: true
argument-hint: "[frontend|fe|micro-services|ms|cross-chain|cc]"
---

# Debrief meeting

A meeting produces decisions that the task workflow never sees: a session working a task was not in the
room, and an issue nobody has started carries none of what was said. This skill reads the latest transcript
of one meeting and routes every decision to the child it belongs to, in the place the workflow reads it
from. Then it tells the team where everything went. It writes nothing until the developer approves the plan
in step 4.

One run debriefs one meeting. The argument is the meeting's alias. Without one, the run picks the meeting
itself.

## 1. Fetch the transcript

| Alias | Meeting title | Search keyword | Name in the summary |
| --- | --- | --- | --- |
| `frontend`, `fe` | Blockscout front-end weekly | `front-end weekly` | фронтенд-синка |
| `micro-services`, `ms` | Sync: Microservices / Autoscout / PRO API | `Autoscout` | синка по микросервисам |
| `cross-chain`, `cc` | Universal Bridge Indexer (Service) | `Bridge Indexer` | синка по Bridge Indexer |

An argument that is no alias of the table is a stop: list the aliases and end.

Find the meeting with `fireflies_get_transcripts`: `fromDate` seven days ago, the row's keyword, `scope`
`title`. Keep the matches whose title is the row's. Drop a match that Fireflies marks `silent_meeting: true`:
nobody spoke, and the recording has no decisions. With an alias, take the newest one left. Without an
argument, search every row and take the newest match of them all.

Fetch it with `fireflies_get_transcript` and read the saved output to the last line. The transcript is long
and the tool truncates, so read it in chunks until the footer (`Title:`, `Duration:`) is in hand. Keep the
meeting id: every decision links back to the recording as `https://app.fireflies.ai/view/<id>?t=<seconds>`.

No match in seven days is a stop: say so and end.

**Done when:** every sentence of one transcript is read.

## 2. Match topics to children

A **topic** is one subject the meeting settled, asked for, or reported broken. [`products.md`](products.md)
lists the products the meetings cover, how the team names each in speech, and the child that holds its code.
Match each topic to one row. A codename you do not know resolves through the `.agents/GLOSSARY.md` of a
child that has one.

A row's child is a **target** when both hold:

- Home's `scripts/children.sh --category product --active` prints the child. It is a `product` child that
  is not frozen.
- `<child>/.agents/tasks/` exists in this home checkout. The child uses the task workflow.

Keep a topic whose row has a target. Exclude every other topic with its reason: the product has no child,
the child is `tooling`, the child is frozen, the child has no task workflow, or no row matches.

- A topic that touches a target's product and another product stays in with only the target's part.
- A topic that touches the products of two targets becomes one topic per child, each with its own part.

Per kept topic, note the child, the **decision** as a phrase, the timestamp of the sentence that settles it,
and a quote of a few words from that sentence. For an ask or a bug report, the decision is the ask or the
bug itself, and the sentence is the one that states it. Note the topic's **action points** too: what the
meeting asked someone to do for the topic, each with its owner, whatever team the owner is on.

**Done when:** every topic in the transcript is either kept with a child, a decision, a timestamp and its
action points, or excluded with its product and the reason.

## 3. Match topics to issues

Follow the `check-github-cli` skill. Then gather the lists once per child that has a kept topic. The
repository is the `<owner>/<name>` of the child's line in home's `children.txt`. Every `gh` command of this
skill names it with `--repo`: at the home root a bare `gh` reaches home's own repository.

- Open issues: `gh issue list --repo <owner>/<name> --state open --limit 300 --json number,title,labels,body`.
- Open PRs: `gh pr list --repo <owner>/<name> --state open --limit 100 --json number,title,headRefName`.
- Checkouts: `git -C <child> worktree list`, with the branch each path has checked out.

A command that fails stops the run: say so and end, because every topic of that child would read as "no
issue" and step 5 would file duplicates. An empty list is a real zero.

Match each kept topic to one issue of its child by meaning, or to none. The matched issue's PR, if any, is
the one whose head branch is `issue-<n>`; classify on it:

- **WIP** when the PR is open and a checkout of the child, the main clone's included, is on `issue-<n>`.
  Target: that checkout's `.agents/tasks/<n>-<slug>/inbox.md`.
- **Not WIP** when the issue has no PR. Target: an issue comment, or a body edit when the decision
  contradicts what the body says.
- **Landed** when the PR is merged. The issue is closed history: a follow-up becomes a new-issue candidate,
  nothing is written to the folder.
- **Skip** when the PR is open and no checkout is on `issue-<n>`: say so in the report.

A topic matching no issue is a **new-issue candidate** when the transcript carries an ask or a bug for it.
A topic that matches an open PR with no issue, or matches nothing and carries no ask, is **excluded**.

**Done when:** every kept topic has a target class and, for a matched topic, an issue number.

## 4. The plan

Open with the meeting's title and date, then one line per child of step 3 with its counts of open issues
and open PRs. The developer checks there that the run picked the right meeting and that no list came back
short.

Show one table, rows numbered from 1, one row per kept topic: number, topic, child, decision, target (issue
link or `new issue` or `excluded`), action (`inbox` / `comment` / `edit body` / `create issue` / `skip` /
`none`), and the text that will be written. `none` is the action of an excluded row and of a Landed row
with no follow-up; step 5 makes no write for it. For a `create issue` row the text is the issue title and
the two or three sentences its Description will open with. Below the table, the topics step 2 excluded on
one line each with their product and reason, and the action points the Slack summary will carry, numbered
on from the table. The summary carries every action point step 2 noted for a kept topic, whoever owns it.

Wait for the developer. They answer by row number: edit a row, flip `comment` to `edit body`, drop a
candidate, rescue an excluded topic. **This is the run's one gate**: the approval covers every write in
step 5, issue creation and the Slack send included. The Slack message is composed from the approved rows
through a fixed template, so it is sent without a draft round; this sentence is the explicit exception the
Slack rule in [`AGENTS.md`](../../AGENTS.md) asks a skill to name.

**Done when:** the developer has approved every row.

## 5. Execute

In this order, so the Slack message can link what the earlier writes produced:

1. **Inbox sections.** Per WIP target, append a section from
   [`inbox-section-template.md`](../process-task-inbox/inbox-section-template.md) to
   `<checkout>/.agents/tasks/<n>-<slug>/inbox.md`.
   When the file is absent, create it with the template's file header first. Leave the file uncommitted:
   the session that resumes the task commits it with its folding. A checkout with uncommitted changes is
   mid-ticket; write anyway and name it in the report.
2. **Issue comments and body edits.** `gh issue comment <n> --repo <owner>/<name> --body-file <path>`. For
   an approved body edit, `gh issue edit <n> --repo <owner>/<name> --body-file <path>` replaces the whole
   body: read the current one (`gh issue view <n> --repo <owner>/<name> --json body`), change only the
   sentences the decision contradicts, and pass the full text in that file. English, with the Public-safe
   rule from the `create-issue` skill in force. A comment opens with "Decisions from the team sync on
   <date>:" followed by the decisions as bullets.
3. **New issues.** Run the `create-issue` skill once per approved `create issue` row, in sequence. Its
   source is the row alone, the title and opening sentences. It is told that the topic is picked, the title
   is given and the repository is the row's child's, so its Step 2 round, its own title draft and its
   choice of repository are already settled. It writes the rest of the body and creates the issue.
4. **Slack.** Compose the message from [`slack-template.md`](slack-template.md) out of the approved rows,
   with the links from 2 and 3 and names resolved to IDs through [`TEAM.md`](../../reference/TEAM.md), and
   send it to the frontend channel with `slack_send_message`. Language and link rules are in
   [`slack-message.md`](../../reference/slack-message.md). When the send fails, keep the composed text for
   the report so the developer can post it by hand.

**Done when:** every row of the plan has its write made, or a named failure.

## 6. Report

Print the report from [`report-template.md`](report-template.md): per topic the child, the target and the
decision, the writes with their paths and links, the new issues, the skipped and excluded topics, and every
failed write with its reason. The skill is done.
