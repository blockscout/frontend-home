# Notes — 04

The audit of `.agents/AGENTS.md`, `.agents/README.md`, `.agents/rules/` and `.agents/reference/` against
`.agents/rules/agent-docs.md`. Each breach is listed under the statement it broke, with its fix.

## Breaches found and fixed

### One file owns each fact

| File | The restatement | Fix |
| --- | --- | --- |
| `AGENTS.md`, "Task workflow" | The steps of the lifecycle, and where a task folder is | Cut. The section is now two pointers |
| `AGENTS.md`, "Reference documents" | What `reference/` holds, which the README owns | Cut |
| `README.md`, the first table | The list of the documents in `reference/` and in `reference/tasks/` | Cut to what the folder is |
| `rules/typescript.md`, "JSDoc" | The ban on JSDoc, which `code-quality.md` owns | A pointer to the owner |
| `reference/tasks/README.md`, the opening | Where a task folder is, and that `spec.md` survives | Cut. `structure.md` and `concepts.md` own them |
| `reference/tasks/README.md`, "A task can span repositories" | Where the folder of a spanning task is and what its spec lists, which `structure.md` owns | The section is removed |
| `reference/tasks/README.md`, "Lifecycle" | What `to-spec`, `to-tickets` and `finalize-task` do in their own steps, and the rules of the inbox gate and of write-once | Each step names its skill. Step 4 links to the two sections of `concepts.md` |
| `reference/tasks/concepts.md`, "The spec is write-once" | The list of the mutable files, which `structure.md` owns | A link to its file ownership |
| `reference/tasks/project.md` | That a local part adds and never replaces, which the README owns | Cut |
| `reference/tasks/project-home.md` | Why home has no local part, which the README owns | A link to the owner |

### A defined term is used bare

| File | The words that explained the term | Fix |
| --- | --- | --- |
| `rules/code-quality.md`, `rules/typescript.md`, the opening | The definition of a local rule, with the term missing | "The active child's local rule is …" |
| `reference/tasks/concepts.md` | The definitions of a vertical slice, a leaf, a style leaf, a deferred ticket and the whole-task review | Cut. The glossary has each |
| `reference/tasks/structure.md`, the tree and the `inbox.md` row | "(a meeting, a thread, a document)" and "decisions from outside any session" for the outer loop | Cut |
| `reference/tasks/structure.md`, the `brief.md` row | "Deferred-ticket marker" for a brief | Cut |

### One thing has one name

| File | The second name | Fix |
| --- | --- | --- |
| `reference/slack-thread.md` | "the user", three times | "the developer" |
| `reference/honk.md` | "the user" twice, and the heading "No user in the conversation" | "the developer". The heading is "No developer in the conversation" |
| `reference/honk.md` | "an operator" | "a person", the word its table already uses |
| `reference/delegation.md` | "a human developer", "a human" twice | "a developer", "the developer" |
| `reference/tasks/project.md`, `project-home.md` | "local file" for a local part | "local part". The heading is "Read the child's local parts" |
| `AGENTS.md` | "consumer" for a child, in four lines | "child" |
| `rules/code-quality.md`, `rules/typescript.md` | "the child's rule" for the local rule | "it", after the term |

### A pointer says when to open the target

| File | The pointer | Fix |
| --- | --- | --- |
| `AGENTS.md` | `project-home.md` "has home's facts and its checks" | "Before its work in home, read …" |
| `AGENTS.md`, "Per-directory context" | Each line said what the `CONTEXT.md` holds | One condition for the list, and the other times to read one on its line |
| `AGENTS.md`, the decision records | No condition for reading a record | "Read a record before changing what it decided" |
| `AGENTS.md`, "Task workflow", "Slack", "Editing this instruction set" | What `tasks/README.md`, `delegation.md`, `slack-message.md` and the README hold | The condition alone |
| `README.md` | What `project-home.md` holds | Who reads it, and in place of what |
| `rules/docs.md` | "See `./code-quality.md` for …" | "For when a comment is allowed, read …" |
| `reference/TEAM.md` | "How to turn an ID into …: `./slack-message.md`" | "Before turning an ID into …, read …" |
| `reference/tasks/README.md`, the companion documents and "Supporting files" | A summary of each document | The work each one is read before |
| `reference/tasks/concepts.md`, `structure.md`, the openings | "Layout and file ownership live in …", "What the files mean is in …", "The task's branches are named in …" | "For …, read …" |
| `reference/tasks/concepts.md` | The decision record "holds the reasoning" | "Before changing either cut, read …" |
| `reference/tasks/branches.md` | The script's header "has every option, every line it prints and every refusal" | When to read the header |
| `reference/tasks/project-home.md` | `tools/CONTEXT.md` "has the commands" | "with the commands of …" |

### A section of another file is referenced by an anchor link

| File | The reference | Fix |
| --- | --- | --- |
| `reference/TEAM.md` | `./slack-message.md` → Addressing | `[Addressing](./slack-message.md#addressing)` |
| `rules/code-quality.md`, "Why-comments" | "in their own sections", one of them in `typescript.md` | Two links |
| `rules/docs.md` | The file `./code-quality.md` for its section on comments | `[Comments](./code-quality.md#comments)` |
| `AGENTS.md` | The file `branches.md` for the cutting of branches | `[cut it](./reference/tasks/branches.md#cut-the-branches)` |
| `README.md` | The file `project.md` for the reading of local parts | A link to the section |

### A document that others call does not name its callers

| File | The callers | Fix |
| --- | --- | --- |
| `reference/delegation.md` | "`to-tickets` consults it …; `implement-ticket` obeys it" | Cut |
| `reference/tasks/project.md`, the table | The "Read by" column | Cut. Each skill names the section it needs |
| `reference/tasks/project.md` | "`process-task-inbox` takes nothing from the child and skips it" | "A task skill that takes a fact from a child does this" |
| `reference/tasks/concepts.md`, "The inbox gate" | The four skills a pending section blocks | "every skill that breaks the task into tickets, implements it or lands it" |

### The other statements

No breach of "a new variant of a workflow extends the file that owns the fact" was found. "A mechanical step is
tried as a check, then a hook, then a script" binds new and changed text, and the audit for it is #75.

## Outside the rule

`rules/tests-unit.md` did not name its local rule, which "Local rules in a child" of the README asks of a home
rule. It names `.agents/rules/tests-unit-local.md` now, in the words of the other two rules.

## Headings renamed or removed

Each title was searched in home and in every child of `children.txt`.

| Heading | Change | Named in home | Named in a child |
| --- | --- | --- | --- |
| `honk.md`, "No user in the conversation" | "No developer in the conversation" | nowhere | nowhere |
| `project.md`, "Read the child's local files" | "Read the child's local parts" | nowhere, the new link in the README aside | nowhere |
| `tasks/README.md`, "A task can span repositories" | removed | two glossary entries, retargeted | nowhere |

No other heading changed. The titles that a skill or a child names today are kept as they were: "Addressing",
"Content", "Attribution", "Resume", "The ticket model", "Leaves", "File ownership", "Not every task needs a
spec", "Lifecycle" and its step 4, "The inbox gate", "A frozen child", "The rules contract", "Local rules in a
child", "Local parts of a skill in a child", "Child skills", "Schema-derived types".

## The glossary

**Added**, each used by a file of this ticket and by one more file: pin, Honk, task folder, vertical slice,
style leaf, deferred ticket, touchpoint, spec deviation, whole-task review.

**Retargeted**: spanning task, to the tree of `structure.md`. Task repository, to `branches.md`.

**Touchpoint and spec deviation link to the file of `implement-ticket`, with no anchor.** The section is its
"Step 5 — Close". GitHub's anchor for it is `#step-5--close`, and `pnpm lint:doc-links` rejects that anchor:
see [The checker and a heading with a dash](#the-checker-and-a-heading-with-a-dash).

**Left for tickets 05 to 07**, each used by skills alone:

- "feature branch", for a task's branch. `branches.md` says "branch".
- "work commit" and "lead commit", which `implement-ticket` defines.
- "local file", for a local part, in the task skills and the review skills. `review-changes/axes.md` defines
  it a second time.
- `needs-human`, "orchestrator" and "worker".

**Looked at and left out**: "home rule", "home skill" and "home file" read as home plus a plain word.
"Consumer" is used by one file under `.agents/` after this ticket. "Land" names two things in `concepts.md`,
a ticket's commit and a task's last step, and no entry can define both.

The glossary grew by nine entries, from 3,506 bytes to 4,923. That is past the "about 500 tokens" that
the spec accepted for it.

## Left as they are

- **`reference/tasks/branches.md` restates part of the header of `scripts/task.sh`**: the names of the
  branches, the lines `resolve` prints and what `cut` does. The spec puts what #65 delivered out of scope,
  and the header is outside `.agents/`.
- **`rules/docs.md` and `rules/adr.md` name `.agents/AGENTS.md` by path**, for the list a new `CONTEXT.md` or a
  new record goes in. The path names the file of the active child, so a link to home's file would be wrong.
- **`rules/docs.md` sends a project-wide term to `.agents/GLOSSARY.md`.** In home that file does not exist:
  the glossary is `rules/glossary.md`. One glossary approach is #76.
- **The lines of the decision records in `AGENTS.md` say what each record decided.** That is the operand of
  the condition "before changing what it decided".
- **`[human]`, `(human)` and the headings "Humans only" and "Agents, within bounds" of `delegation.md`.** They
  are identifiers of the ticket format, and the local parts of three children repeat the headings.
- **"A human" and "a person" in the status table of `honk.md`.** An approval can come from a colleague on
  Slack, so the one who answers is not always the developer.
- **The mutability of a file is in two layers**: the write-once and freeze rules of `concepts.md`, and the
  mutability column of `structure.md`. The layer scopes give each of them its half.
- **`TEAM.md`, the Bots table**: the column "But used ID" reads as a typo of "Bot user ID". Not a breach of the
  rule, so not touched.
- `children.txt` names `.agents/AGENTS.md`, "A frozen child" by title. The file is outside `.agents/`.

## The checker and a heading with a dash

`slugify` in `tools/doc-links/resolve.ts` turns a run of spaces into one hyphen. GitHub turns each space into
a hyphen. For a heading with a dash or an ampersand between two words the two differ:

| Heading | GitHub | The checker |
| --- | --- | --- |
| `## Step 5 — Close` | `step-5--close` | `step-5-close` |
| `## Data & API` | `data--api` | `data-api` |

GitHub's side was read from the rendered `implement-ticket/SKILL.md` of home's main branch, through
`gh api … -H "Accept: application/vnd.github.html"`. The checker's side is the failure of
`pnpm lint:doc-links` on `#step-5--close`, and the case `'Data & API' → 'data-api'` in `resolve.spec.ts`.

So a link to such a heading either passes the check and is dead on GitHub, or works on GitHub and fails the
check. About 60 headings of home's skills have a dash, the "Step N — …" headings among them, and ticket 05
turns the step numbers of another file into anchor links.

**The developer's ruling**: a new ticket fixes the checker, before ticket 05. This ticket leaves the checker
as it is. The two glossary entries keep their link to the file, and get the anchor once the checker takes it.

The new ticket is [10](../10-checker-github-slugs/spec.md). It gives the two entries their anchor, and it
blocks tickets 05 to 07.

## The rule's text arrived in this session

Ticket 03 left open whether a worker session gets a rule with `paths`. This session was a worker started by
`implement-task`. Its first reads were three files under `.agents/`, and the text of
`.agents/rules/agent-docs.md` arrived with them. The rule existed before the session started.

## Needs the developer

- **`reference/honk.md`, the status `needs_user`.** It names the person in the session "user", against "one
  thing has one name". The fix proposed: rename it to `needs_developer` in `honk.md`, in the status table of
  `create-issue`, in the three `frontend` skills that Honk runs (`resolve-config-request`, `diagnose-bug`,
  `triage-monitoring-event`), and in Honk, whose `honk-start` skill names the status and which reads the
  first line of a run's last message. A run of those skills would then print another status, so the fix is
  not made. The alternative is to leave it as an identifier, like `[human]`.

  **Rejected by the developer.** The status stays `needs_user`.
