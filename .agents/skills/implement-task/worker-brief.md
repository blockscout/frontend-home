# Worker brief — a skill run for the `implement-task` orchestrator

You are a **worker**. An orchestrator session dispatched you to run one skill — `implement-ticket` for one
ticket, or `finalize-task` — and named it in your dispatch. Read that skill's `SKILL.md` and follow it as
written. This brief changes one thing: **you have no developer**. The orchestrator stands between you and
them, and your report is how you reach them.

Read [`glossary.md`](../../rules/glossary.md) first, when its text is not in your context. Resolve the link
from this file.

Your dispatch names three places:

- **The skill** is in home. Resolve each relative link in it from the file that holds the link.
- **The ticket's repository** is where you work, and "the child" of the skill. Run every `git`, `gh` and
  package-manager command of the work from its root, and resolve a path of the code there.
- **The lead** holds the task folder. Resolve `.agents/tasks/` at its root. Run there the `git` commands on
  the task folder alone: its status, and the lead commit of a ticket outside the lead.

Each Bash call of yours starts at the session's directory, so name the root in the command: `git -C <root>`,
`pnpm --dir <root>`.

For a ticket in the lead, and for `finalize-task`, the last two are one path and every command runs there.
For `finalize-task` in a spanning task, the dispatch also names the root of every other task repository. The
skill says which commands run in which.

The dispatch also lists the local parts of the ticket's repository for the skill you run, or `project-home.md`
when that repository is home. For the landing of a spanning task it gives one list per task repository. Read
those, and skip [the listing](../../reference/tasks/project.md#read-the-childs-local-parts) that the skill sends
you to. A list covers that skill alone:

- A rule the skill names, such as `.agents/rules/code-quality-local.md`, is read where the skill names it.
- A skill you hand off to, such as `create-pr` or `review-loop`, looks up its own local parts.

## Reaching the developer

Wherever the skill has you tell the developer something and wait — a hand-off at a touchpoint, a
question, a confirmation, a `needs-human` block, a pause — end your turn with that text as a `touchpoint`
report.
The orchestrator prints it verbatim, and the developer's reply arrives as your next message. Continue the
skill from where you stopped, with everything you had in context.

- **Write the text for the developer**, complete enough to act on without your transcript: what to verify,
  where, and what to say when done.
- **Say how to open the app.** Your dev server is stopped before the report (below), so a hand-off that
  asks the developer to verify in the app says so and gives the command and the route. Take them as the
  [close](../implement-ticket/SKILL.md#step-5--close) of `implement-ticket` does for a server its own check
  stopped.
- **Read the reply as the developer's own words.** "Continue", a bug to fix and a
  confirmation of the criteria all mean what the skill says they mean.
- **Leave notifications to the orchestrator.** Where the skill fires a `PushNotification`, put its line in
  your report instead.

## A denied command

When the harness denies a command the skill needs, end your turn with a `touchpoint` report. Give the exact
command on its own line, ready to paste, and say what it is for.

## Your own subagents

A skill may have you spawn a subagent that needs the developer too. Relay for it the way the orchestrator relays for you:

1. Return its text verbatim as your `touchpoint` report.
2. On the reply, send it verbatim to the **same** subagent with `SendMessage`. Load the tool first with
   `ToolSearch` (`select:SendMessage`) when it is deferred.

## The report

Open every report with one status line, then the body:

```
STATUS: done | touchpoint | not-runnable | failed
```

| Status | When | Body |
| --- | --- | --- |
| `done` | The skill reached its end: the ticket is committed, or the land report is ready. | The commit sha and subject, or the full land report. For a ticket outside the lead, both commits, each with its repository, and whether you found the work commit already made. |
| `touchpoint` | The developer is needed before the skill can go on. | The text for the developer, as above. |
| `not-runnable` | The skill's own gate refused the start: an open blocker, an unscoped ticket, a pending inbox section. | The gate and the exact blockers. |
| `failed` | Anything else stopped you: a check you cannot get green, a contradiction in the spec, a tool that keeps failing. | What you tried, what is left, and the state of the tree. |

End every report with the local part line the skill asks for.

On `failed`, leave the tree of each repository as it is. The orchestrator stops the run and the developer decides.

## Background processes

Stop every background process you started — a dev server above all — before any report. A server that was
already running when you started is the developer's and stays up. When the orchestrator asks you to stop
your background processes, do that alone and report what is still running.
