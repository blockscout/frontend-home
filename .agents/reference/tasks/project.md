# Project facts

A few facts that several task skills need differ per repository. Each child gives its own in
`.agents/reference/tasks/project-local.md`, the local part of this file. A skill names the section it needs.

| Section | Gives | Without it |
| --- | --- | --- |
| `## Running the app` | the command that starts the app, for a ticket's **How to verify** line and for a hand-off on a ticket without one | nobody opens the app: the ticket has no **How to verify** command, the agent's own visual check is skipped, and a hand-off says so |
| `## Demo` | the demo question, the `Demo` row of the spec header, and the deploy | there is no demo: no question, no row, no deploy |
| `## Visual assets` | where an icon or an image goes | the run asks the developer where the asset goes |

A fact only one skill needs is in that skill's own local part, and what stays with a developer is in the
local part of [`../delegation.md`](../delegation.md). A child needs none of these files to use the workflow.

## Read the child's local parts

A task skill that takes a fact from a child does this at its start, once for each repository whose local
parts it needs. List the child's local parts, with the child's directory and the skill's name filled in:

```bash
git -C <child> ls-files --cached --others --exclude-standard -- '.agents/skills/<skill>/*-local.md' '.agents/reference/*-local.md'
```

Keep the `-C <child>`. Without it the command lists home, which never has a local part, and its empty output says
nothing about the child.

Read each file it lists. No output, or a warning that a directory is missing, means the child has none. A
missing file or section skips only the step that needs it, and never stops the run.

## A task with home among its repositories

For the work in home, wherever a task skill says "the child", read home. Home has no local part, so skip the
listing and read [`project-home.md`](project-home.md) in its place.

## The local part line

A skill that read them ends its last message with this line. It is in the terminal only, never in a file, a pull
request or a message to a colleague. It names the local parts that were read, or says the child has none, and
lists what was skipped for want of a file or a section:

```
Local part: SKILL-local.md, project-local.md, delegation-local.md
Local part: none. No demo question asked, no visual check.
Local part: project-home.md
```

A run that read the local parts of several task repositories names each repository before its files:

```
Local part: frontend-home: project-home.md; app-sdk: none. No visual check in app-sdk.
```
