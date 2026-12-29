# Notes — 05

The audit of the seven task skills against `.agents/rules/agent-docs.md`: `grill-the-task`, `to-spec`,
`to-tickets`, `implement-ticket`, `implement-task`, `process-task-inbox` and `finalize-task`, templates and
briefs included. Each breach is listed under the statement it broke, with its fix.

## Breaches found and fixed

### One file owns each fact

| File | The restatement | Fix |
| --- | --- | --- |
| `to-tickets/SKILL.md`, `implement-ticket/SKILL.md`, `finalize-task/SKILL.md` | How a commit is written: a plain subject, the `Co-Authored-By` trailer, no `#issue` reference | Moved to a new section of `reference/tasks/branches.md`, "A commit on a task branch". Each skill links to it |
| `grill-the-task/SKILL.md`, Step 4 | The sizing test for a spec, which `tasks/README.md` owns | A link to the section |
| `to-spec/SKILL.md`, the opening | That `to-spec` runs once and has no update mode, which `concepts.md` owns | A link to the section |
| `to-spec/SKILL.md`, Step 1 | The name of the task folder, which `structure.md` owns | "named as The tree says" |
| `to-spec/SKILL.md`, Step 1 | The spec as an index of decisions, which `concepts.md` owns | Cut. "Read first" links the section |
| `to-spec/SKILL.md`, Step 1 | Which header rows are dropped, when the `Demo` row stays, and what the `Task repositories` table holds. The template's comments say each | Cut to one sentence that sends to the template |
| `to-spec/spec-template.md` | That the spec body is immutable, and how to point at existing code, which `concepts.md` owns | A link to each section |
| `to-spec/questions-template.md` | Who creates the file and how an answer is folded in, which `structure.md` and `concepts.md` own | Cut |
| `to-tickets/SKILL.md`, Step 1 | "`frontend-home` for home", which `branches.md` owns | Cut |
| `to-tickets/SKILL.md`, Step 3 | The bounds of a ticket, the kinds of blocker, and what a deferred ticket gets, which `concepts.md` owns | A link to each section |
| `to-tickets/SKILL.md`, Step 6 | The order of UI leaves, which `concepts.md` owns, and what a brief holds, which `structure.md` owns | A link to each section |
| `to-tickets/SKILL.md`, Step 6 | The `Repository` row and the source of the "How to verify" command. The template's comments say both | Cut |
| `to-tickets/ticket-template.md` | When a blocker clears, what the acceptance criteria gate, which ones earn `(human)`, how leaves are tagged, and that a leaf box is progress state. `concepts.md` owns each | A link to each section |
| `to-tickets/ticket-template.md`, "Skill inputs" | How `to-tickets` collects the answers, which its `SKILL.md` owns | Cut |
| `to-tickets/progress-template.md` | What a checked box means and who writes the file, which `structure.md` owns | A link to the section |
| `implement-ticket/SKILL.md`, Step 1 | That the ticket's repository is the active child, which `AGENTS.md` owns | Cut |
| `implement-ticket/SKILL.md`, Step 2, and `implement-task/SKILL.md`, step 3 | When a `T<NN>` and a `Q<NN>` entry clear, which `concepts.md` owns | A link to the section |
| `implement-task/SKILL.md`, step 1 | Why every brief carries the list of local parts, which `.agents/README.md` owns | Cut |
| `implement-task/worker-brief.md` | Where the command and the route of a hand-off come from, which `implement-ticket` owns | A link to its close |
| `process-task-inbox/SKILL.md`, step 2 | That ticking a criteria box is not an edit, which `concepts.md` owns | A link to the section on the freeze |
| `finalize-task/SKILL.md`, the opening and Step 1 | Why only `spec.md` survives, and why the prune comes first, which `concepts.md` owns | A link to the section |
| `finalize-task/SKILL.md`, Step 1 | The list of the files of a task folder, which `structure.md` owns | "every other entry of The tree" |
| `finalize-task/SKILL.md`, Steps 2 and 3 | What `create-pr` does in its mode, and what the review loop does in a round | Cut |

### A defined term is used bare

| File | The words that explained the term | Fix |
| --- | --- | --- |
| `grill-the-task/SKILL.md`, `to-spec/SKILL.md` | "the repository of the issue", for the lead | Cut |
| `to-tickets/SKILL.md`, Step 3 | "a narrow but COMPLETE path through every layer", "demoable or verifiable on its own", for a vertical slice | Cut. The layers are kept, as the skill's own list |
| `to-tickets/SKILL.md`, Step 3 | "it orders the pull requests", for the land order | Cut |
| `to-tickets/ticket-template.md` | "each one project skill's worth of work", for a leaf. What a ticket with a `brief.md` is | Cut |
| `implement-ticket/SKILL.md`, twice | "(the one linking a Figma node)", for a style leaf | Cut |
| `implement-ticket/SKILL.md`, Step 5 | "work that goes beyond or against the main `spec.md`", for a spec deviation | The sentence now says which three sections a deviation is measured against |
| `implement-task/SKILL.md` | "a point where a worker needs a person", for a touchpoint | Cut |
| `implement-task/SKILL.md`, the pre-flight markers | "the folder holds a `brief.md` and no `spec.md`" | "a deferred ticket" |
| `process-task-inbox/SKILL.md`, the opening | "decisions that arrived from outside any session: a meeting, a thread, a document", for the inbox | Cut |

### One thing has one name

| File | The second name | Fix |
| --- | --- | --- |
| `grill-the-task/SKILL.md`, `to-spec/SKILL.md`, `to-tickets/SKILL.md` | "the user", five times, and the heading "Quiz the user" | "the developer". The heading is "Quiz the developer" |
| `grill-the-task/SKILL.md` | "a human", for the developer | "the developer" |
| `to-tickets/ticket-template.md` | "a person", for the one who checks a result by hand | "the developer" |
| Every skill but `process-task-inbox` | "local file" for a local part | "local part" |
| `implement-ticket/SKILL.md`, `implement-task/SKILL.md`, `implement-task/worker-brief.md` | "human touchpoint" | "touchpoint" |
| `implement-ticket/SKILL.md`, `implement-task/SKILL.md`, `finalize-task/SKILL.md` | "feature branch", for the task's branch | "the task's branch", the words of `branches.md` |
| `grill-the-task/SKILL.md`, `to-tickets/SKILL.md`, `to-tickets/ticket-template.md` | "executor skill", "executor inputs", "executor question", and the heading "Front-load the executor inputs" | "project skill". The heading is "Front-load the inputs of the project skills" |
| `to-tickets/SKILL.md`, `to-tickets/ticket-template.md` | "user-facing interview", "user-facing questions" | "interview of the developer", "the questions that skill asks the developer" |
| `implement-task/SKILL.md`, `implement-task/worker-brief.md` | "sub-agent". `.agents/README.md` and the review skills write "subagent" | "subagent". The heading is "Your own subagents" |

### A pointer says when to open the target

| File | The pointer | Fix |
| --- | --- | --- |
| `grill-the-task/SKILL.md`, "Read first" | `TEAM.md` "the contacts and channels" | The two steps it is read for |
| `to-spec/SKILL.md`, `to-tickets/SKILL.md`, `implement-ticket/SKILL.md`, "Read first" | A summary of `concepts.md`, `structure.md` and `project.md` | The file, then a link to the section the skill needs most |
| `to-spec/SKILL.md` | "What that means … is in `concepts.md`", "see …" with no condition | A link in the sentence that needs it |
| `to-spec/spec-template.md` | "The branch names are in home's `branches.md`", "what changes … is in …" | "For the name of each branch, read …" |
| `implement-task/SKILL.md`, the opening | "The ticket model and the files read below are in …" | "Before reading a file of the task folder, read …" |
| `process-task-inbox/SKILL.md`, the opening | "what the file is and who writes it is in `structure.md`" | "Before editing a task file, read …" |
| `finalize-task/SKILL.md`, the opening | "Why only `spec.md` survives … is in `concepts.md`" | "For why only `spec.md` survives, read …" |

### A section of another file is referenced by an anchor link

| File | The reference | Fix |
| --- | --- | --- |
| `grill-the-task/SKILL.md` | "The ticket model", twice, and "Not every task needs a spec", as quoted titles | Three links. The second "ticket model" goes to "Acceptance criteria", which holds the test |
| `grill-the-task/SKILL.md` | "lifecycle step 2" and "step 4 of the lifecycle" of `tasks/README.md` | The first is cut. The second links to "The spec is write-once", where that step sends |
| `grill-the-task/SKILL.md` | `slack-message.md` → Attribution | A link |
| `grill-the-task/SKILL.md` | "Watch for replies" below, a quoted title of its own file | An in-page link |
| `to-spec/SKILL.md` | "Not every task needs a spec" as a quoted title. The modes of `create-pr` by name | Links |
| `to-spec/spec-template.md`, three comments | "see home's `structure.md`", "File ownership" and "What the spec holds" as quoted titles | Links, relative to the template |
| `to-tickets/SKILL.md` | "per the ticket model", "Leaves" in `concepts.md` | Links |
| `to-tickets/ticket-template.md`, three comments | "The ticket model" twice and "Leaves", as quoted titles of home's `concepts.md` | Links, relative to the template |
| `to-tickets/progress-template.md`, the comment | "see home's `structure.md`" | A link |
| `implement-task/SKILL.md`, step 1 | "the inbox gate `concepts.md` defines", "the command in `project.md`" | Links |
| `implement-task/SKILL.md`, step 6 | "`finalize-task` step 5" | A link to its "Report" |
| `implement-task/worker-brief.md` | "the listing of `project.md`" | A link |
| `process-task-inbox/SKILL.md` | The file `concepts.md`, for the in-place requirement change | A link to "The spec is write-once" |
| `finalize-task/SKILL.md` | "finalize-draft mode (Mode B)" of `create-pr` | A link |
| `finalize-task/land-in-order.md` | "the last four steps of `SKILL.md`", each named by its title. `delegation.md`, for the merge | Four links, and a link to "Humans only" |
| Every skill but `process-task-inbox` | "the local part line that `project.md` gives" | A link to the section |

### A document that others call does not name its callers

| File | The callers | Fix |
| --- | --- | --- |
| `process-task-inbox/SKILL.md`, the opening | The four skills that refuse to start while a section is pending | A link to the inbox gate |

The templates named the skills that read the file they make: `create-pr`, `finalize-task` and
`implement-ticket`. Those lines went with the restatements above.

### The other statements

No breach of "a new variant of a workflow extends the file that owns the fact" was found: a line on a
spanning task is in a skill only where the skill's own step changes. "A mechanical step is tried as a check,
then a hook, then a script" binds new and changed text, and the audit for it is #75.

## Headings renamed or added

Each old title was searched in home and in every child of `children.txt`.

| Heading | Change | Named in home | Named in a child |
| --- | --- | --- | --- |
| `to-tickets/SKILL.md`, "Step 4 — Quiz the user" | "Step 4 — Quiz the developer" | nowhere | nowhere |
| `to-tickets/SKILL.md`, "Step 5 — Front-load the executor inputs" | "Step 5 — Front-load the inputs of the project skills" | nowhere | nowhere |
| `implement-task/worker-brief.md`, "Your own sub-agents" | "Your own subagents" | nowhere | nowhere |
| `reference/tasks/branches.md`, "A commit on a task branch" | added | four skills of this ticket | — |

## The glossary

**Added**:

- Work commit and lead commit. `implement-ticket`, `implement-task` and the worker brief use them. They link
  to the commit step of `implement-ticket`.
- Orchestrator and worker. `implement-task`, its worker brief and `tasks/README.md` use them. They link to
  `implement-task`.
- `needs-human`, under a new heading "Reviews". `finalize-task` and the worker brief use it, and the review
  skills own it. It links to the step of `review-changes` that sets it.

The glossary grew from 4,923 bytes to 5,902.

**No entry**:

- "Feature branch" and "local file" are second names. They are gone from the seven skills.
- "Task branch" reads as task plus a plain word, and `branches.md` opens with what it is.
- "Runnable" is a plain word in `concepts.md` and in `implement-ticket`. `implement-task` gives it a test of
  its own, in its own file.
- "Closing fact" is `create-pr`'s term. `grill-the-task` uses it once, with what it is beside it. Ticket 07
  audits `create-pr`.

## For tickets 06 and 07

- **"Local file" for a local part** is still in `review-changes/SKILL.md`, `axes.md` and `prose-smells.md`.
- **"The orchestrator" names a second thing** in `review-changes/axes.md` and `review-loop/SKILL.md`: the
  session that runs a review. The glossary entry added here ties the word to `implement-task`.
- **The commit convention is restated** in `review-loop/ci-fixes.md` and `resolve-review/SKILL.md`. Its owner
  is now "A commit on a task branch" in `branches.md`.
- **The `needs-human` entry** links to "4. Normalize" of `review-changes`. Ticket 06 may find a better
  section, or more terms for the "Reviews" group.
- **"The user"** is on eleven lines of `create-pr/SKILL.md`, and "sub-agent" is in `grilling/SKILL.md` twice.

## Left as they are

- **The `Feature branch` row of the spec header.** It is an identifier of the spec format, and the specs that
  exist carry it. The prose around it says "the lead's branch".
- **The file header in `inbox-section-template.md`.** It restates who writes an inbox and explains the outer
  loop. The block is the literal text of a task's `inbox.md`, where the rule does not bind and a link to home
  does not resolve.
- **"In a child without the section …"** in `grill-the-task`, `to-spec` and `finalize-task`, on the `## Demo`
  section. "Local parts of a skill in a child" in `.agents/README.md` asks a home file to say what happens
  without the local part.
- **Each skill's own stop on a pending inbox section, and on a repository that is off its branch.** The gate
  is in `concepts.md` and the state in `branches.md`. The stop is the skill's own step.
- **`implement-task`'s test for a runnable ticket, and its checks of a `done` report.** They read what
  `implement-ticket` leaves, and are the orchestrator's own steps.
- **`[human]`, `(human)`, "human verification" and the sample criterion "only a person … can check".** They
  are the identifiers of the ticket format, and the words of `concepts.md`.
- **"The user" in the spec template and in "from the user's perspective" of the ticket template.** That user
  is whoever the change serves, as requirement 11 of the spec says.
- **"PR" beside "pull request", and "repo" beside "repository".** Each is an abbreviation, not a second name.
- **`concepts.md` names steps of `to-tickets`, `implement-ticket` and `finalize-task`.** Ticket 04 audited it.

## The glossary's text did not arrive in this session

This session was a worker started by `implement-task`. The always-loaded instructions arrived at its start,
and the text of `.agents/rules/agent-docs.md` arrived with the first read of a file under `.agents/`. The text
of `.agents/rules/glossary.md` did not arrive at any point. The session read the file itself, for the audit.

**Hypothesis**, not confirmed: a subagent gets no rule that has no `paths`.

The worker brief uses glossary terms bare: lead, task folder, touchpoint, work commit, lead commit. A worker
without the glossary reads them with no definition. See the second entry below.

## Needs the developer

- **`process-task-inbox/SKILL.md`, step 3, the commit.** It restates part of the commit convention: "a plain
  subject naming the source, the repo's `Co-Authored-By` trailer". That breaks "one file owns each fact". The
  fix proposed: "Write the commit as [A commit on a task branch](…) says, with a subject that names the
  source." The convention also says "no `#issue` reference", which this skill does not say today. A run would
  then leave the issue out of a subject where it may name it now, so the fix was not made without a ruling.

  **Agreed by the developer.** The fix is made as proposed.

- **`implement-task/worker-brief.md`, the terms a worker has no definition for.** No statement of the rule is
  broken: the brief uses each term bare, as the rule asks. The rule assumes the reader has the glossary, and
  this worker did not get it (above). The fix proposed: one line at the top of the brief, "Read
  `.agents/rules/glossary.md` first, when its text is not in your context." A worker would then take one more
  step, so the fix was not made without a ruling. The alternative was to confirm the hypothesis first, in a
  session with `/context`.

  **Agreed by the developer.** The line is in the brief, after its opening paragraph, as a link to the
  glossary. The hypothesis is still not confirmed.
