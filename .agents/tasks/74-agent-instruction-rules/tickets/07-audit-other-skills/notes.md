# Notes — 07

The audit of home's eight remaining skills against `.agents/rules/agent-docs.md`: `add-child`,
`check-github-cli`, `create-issue`, `debrief-meeting`, `grilling`, `slack-file`, `slack-subscribe` and
`update-glossary`, with every supporting markdown file. Each breach is listed under the statement it broke,
with its fix.

## Breaches found and fixed

### One file owns each fact

| File | The restatement | Fix |
| --- | --- | --- |
| `add-child/SKILL.md`, step 2 | What the onboarding issue holds, which the opening of `issue.md` owns | "read in it what earlier runs decided" |
| `add-child/SKILL.md`, step 6 | That a pull request links the issue with `Part of` and none closes it, which "Close it" of `issue.md` owns | A link to the section |
| `add-child/SKILL.md`, step 7 | That a worktree's name picks no child and the worktree holds every cloned child, which "Task worktrees" of the root README owns | Cut. A link to the section |
| `add-child/agent-setup.md`, the opening | The list of what `.agents/README.md` holds | Cut |
| `add-child/agent-setup.md`, "Always-loaded instructions" | Why Cursor needs the root `AGENTS.md` link, which the table of `.agents/README.md` owns | "as home's are", with a link to the table |
| `add-child/agent-setup.md`, "The checks" | That `review-changes` and `implement-ticket` skip the kind whose rule is missing. Each skill owns that | Cut. The item's owner is a link to the step of `review-changes` |
| `add-child/inventory.md`, step 2 | That a local part is read only where the home skill sends the reader to it, which `.agents/README.md` owns | Cut. A link to the section |
| `add-child/inventory.md`, step 4 | The columns of the inventory table, which the body in `issue.md` owns | A link to the body |
| `add-child/issue.md`, "A split onboarding" | That section 7 is never deferred, which step 4 of `SKILL.md` owns | Cut |
| `add-child/tools.md`, the opening | "Read that document before doing the item", which step 6 of `SKILL.md` owns | Cut |
| `debrief-meeting/SKILL.md`, step 3 | The name of a task's branch, `issue-<n>`, which `branches.md` owns | "the branch that Task branches gives the lead for the issue", as a link |
| `debrief-meeting/SKILL.md`, steps 3 and 5 | The path of a task's `inbox.md`, which `structure.md` owns | "the `inbox.md` of the issue's task folder" |
| `debrief-meeting/SKILL.md`, step 5 | When the file header of an inbox goes in, which the template owns. Who commits an inbox, which `structure.md` owns | "as the template says", and a link to "File ownership" |
| `debrief-meeting/slack-template.md` | The language, the channel, the missing draft round and that every line is an approved row. `slack-message.md` owns the first, and steps 4 and 5 of `SKILL.md` the rest | Cut |
| `debrief-meeting/slack-template.md` | That the placeholders are filled after the issue writes exist, which step 5 of `SKILL.md` owns | Cut |

### A defined term is used bare

| File | The words that explained the term | Fix |
| --- | --- | --- |
| `add-child/SKILL.md`, "Inputs" | "`product` or `tooling`, as `.agents/AGENTS.md` defines them" | "the child's category", as a link |
| `debrief-meeting/products.md` | "the directory in home's `children.txt`", for a child | Cut |

### One thing has one name

| File | The second name | Fix |
| --- | --- | --- |
| The five files of `add-child` | "the person", 24 times, and the heading "4. Ask the person" | "the developer". The heading is "4. Ask the developer" |
| `check-github-cli/SKILL.md` | "the user", four times | "the developer" |
| `create-issue/SKILL.md` | "the user", five times | "the developer" |
| `grilling/SKILL.md` | "the user", nine times. "sub-agent", twice | "the developer", "subagent" |
| `slack-file/SKILL.md` | "the user", three times | "the developer" |
| `update-glossary/SKILL.md` | "the user", six times, and the heading "When the user asks …" | "the developer". The heading is "When the developer asks …" |

Four of these are in a frontmatter `description`: `check-github-cli`, `create-issue`, `grilling` and
`update-glossary`. No audited skill of tickets 05 and 06 has "the user" there.

### A pointer says when to open the target

| File | The pointer | Fix |
| --- | --- | --- |
| `add-child/agent-setup.md`, the opening | "What a child may hold is in `.agents/README.md`" | "For what a child may hold, read …" |
| `add-child/agent-setup.md`, "The project facts" | "The table there says what a run does without each" | "For what a run does without a section, read the table there" |
| `debrief-meeting/SKILL.md`, step 2 | `products.md` "lists the products the meetings cover, how the team names each in speech, and the child" | "Match each topic to one row of `products.md`" |
| `debrief-meeting/SKILL.md`, step 5 | "Language and link rules are in `slack-message.md`" | "Write its language and its links as `slack-message.md` says" |
| `debrief-meeting/SKILL.md`, step 6 | `report-template.md`, with a list of what the report holds | The list is cut |
| `slack-subscribe/SKILL.md`, step 2 | "see `honk.md` → Resume for what the transcript must carry" | "Before stopping, read Resume", as a link |

### A section of another file is referenced by an anchor link

| File | The reference | Fix |
| --- | --- | --- |
| `add-child/SKILL.md`, "The sections" and step 3 | "step 1 of `./inventory.md`", twice | Links to "1. List" |
| `add-child/SKILL.md`, "The sections" | `./tools.md`, for its sections 4 and 5 | Two links |
| `add-child/SKILL.md`, step 2 | `.agents/AGENTS.md`, "A frozen child" | A link |
| `add-child/SKILL.md`, step 2 and section 1 | "as `./issue.md` says", for finding the issue and for a blocker | Links to "Find it" and "A blocker" |
| `add-child/SKILL.md`, section 2 | "The README's "Children" section". `.agents/README.md`, for the skill links | Links to "Children" and "Child skills" |
| `add-child/agent-setup.md`, "Items" | `.agents/README.md` with "Local rules in a child" and "The rules contract". "`review-changes/SKILL.md`, step 1" | Links. The step is "1. Pin the ground" |
| `add-child/agent-setup.md` | "as home's `docs` rule asks" | A link to "Adding a new doc" |
| `add-child/inventory.md` | "the command of step 3 in `./SKILL.md`". `.agents/README.md`, "Local parts of a skill in a child" | Links |
| `add-child/issue.md` | "step 5 of `./SKILL.md`", "after step 4, after each section of step 6", "step 7 of `./SKILL.md`" | Four links |
| `add-child/tools.md`, the table | `RUNNING.md`, "What a new consumer sets up". `review-loop/SKILL.md`, for the Checks workflow | Links. The second goes to "4. Wait for CI, fix a red run" |
| `add-child/agent-setup.md`, `inventory.md`, `tools.md`, the openings | "Section 6 of `add-child`", and the like | A link to "The sections" of `SKILL.md` |
| `debrief-meeting/SKILL.md`, step 4 | "the Slack rule in `AGENTS.md`" | A link to the section |
| `debrief-meeting/SKILL.md`, step 5 | "the Public-safe rule from the `create-issue` skill". "its Step 2 round" | Links to "Step 3 — Draft" and "Step 2 — Pick the topic" |
| `debrief-meeting/slack-template.md` | "the table in step 1" | A link |
| `debrief-meeting/products.md` | "step 2 reads it" | A link |
| `slack-file/SKILL.md` | "**Setup** below", a title of its own file | An in-page link |
| `update-glossary/SKILL.md`, step 4 | "MUST NOT contain" from above, a quoted title of its own file | An in-page link |

### A document that others call does not name its callers

| File | The callers | Fix |
| --- | --- | --- |
| `check-github-cli/SKILL.md`, the last line | "Other skills that depend on `gh` (e.g. create-pr) should instruct the agent …". It also said again what the opening line says | Cut |
| `debrief-meeting/report-template.md`, the opening | "at the end of `debrief-meeting`" | Cut |
| `debrief-meeting/products.md`, the opening | "Step 2 of `debrief-meeting` matches each topic to one row" | Cut |

### The other statements

No breach of "a new variant of a workflow extends the file that owns the fact" was found. "A mechanical step
is tried as a check, then a hook, then a script" binds new and changed text, and the audit for it is #75.

## Headings renamed or added

Each old title, and its anchor, was searched in home and in every child of `children.txt`.

| Heading | Change | Named in home | Named in a child |
| --- | --- | --- | --- |
| `add-child/SKILL.md`, "4. Ask the person" | "4. Ask the developer" | `issue.md` of the skill, by a link this ticket added | nowhere |
| `update-glossary/SKILL.md`, "When the user asks "should X be in the glossary?"" | "When the developer asks …" | nowhere | nowhere |

## The glossary

**Added**:

- Main clone, under "Home and its children". `add-child` and `debrief-meeting` use it. It links to "Task
  worktrees" of the root README, which sets it against a task worktree.
- Checks workflow, under "Reviews". `add-child`, `finalize-task`, `review-changes` and `review-loop` use it. It
  links to the step of `review-loop` that waits for it.

The glossary grew from 6,643 bytes to 6,947.

**No entry**:

- "Onboarding issue", "the inventory", "the registry", "home side", "owner" and the sections 1 to 7 are
  `add-child`'s own, defined in its files.
- "Topic", "target", "kept topic" and "new-issue candidate" are `debrief-meeting`'s own, defined in its file.
- "Design tree" and "frontier" are `grilling`'s own. `concepts.md` uses "frontier" for another thing and
  defines it where it uses it.
- "Round" now names three things: in `grilling`, in `review-changes` and in `review-loop`. Each file defines
  its own.
- "Public-safe" is a rule of `create-issue`. `debrief-meeting` names it with its owner, as a link.
- "Gate" is a plain word with several uses: the two gates of `tools/`, the inbox gate, the gates of
  `resolve-review`, the one gate of a `debrief-meeting` run.
- "Home session" and "headless" read as plain words.

## Every skill of home is in a ticket

`.agents/skills/` has 19 directories that are not symlinks. Ticket 05 lists seven: `grill-the-task`, `to-spec`,
`to-tickets`, `implement-ticket`, `implement-task`, `process-task-inbox` and `finalize-task`. Ticket 06 lists
four: `review-changes`, `review-loop`, `resolve-review` and `create-pr`. This ticket lists the other eight.

## Outside this ticket's files

- **`finalize-task/SKILL.md`, step 3, said what "cleared and green" is.** The opening of `review-loop` owns
  it. Ticket 06 recorded the breach as outside its files, and ticket 05 had audited the file. Fixed here: the
  entry links to `review-loop` and no longer restates the two conditions. No run changes.

## For tickets 08 and 09

- **No file of a child names a heading that this ticket renamed.**
- **The `## Run by Honk` section of three `frontend` skills** has the shape of the one in `create-issue`:
  `resolve-config-request`, `diagnose-bug` and `triage-monitoring-event`. What is left as it is here, below,
  applies to them too.

## Left as they are

- **The section numbers 1 to 7 of `add-child`.** They are identifiers that the table of `SKILL.md` gives, and
  the onboarding issue carries them. Each supporting file now links to that table once, in its opening.
- **The four constraints on the order of the pull requests in `add-child/SKILL.md`.** Each opens with a fact
  another document owns, such as "the pin names a commit on home's `main`". The fact is the reason for an
  order that is the skill's own.
- **The done tests of `add-child`.** A test such as "the child's `.claude/rules` is a link to
  `../.agents/rules`" states what its owner states. It is the check the skill runs, and the item names its
  owner.
- **"What the owner does not say" in `tools.md`, and the two documents `agent-setup.md` defines.** The files
  say that no other document holds these.
- **The body of the onboarding issue in `issue.md`.** It is the literal text of a GitHub issue.
- **"Do not proceed with `gh` until `gh auth status` succeeds" in `create-issue`.** It is the skill's own
  gate, as ticket 06 left the like line in the review skills.
- **The `## Run by Honk` section of `create-issue`.** Its "Resumed?" column repeats the one of `honk.md` for
  the three shared statuses, and "a human" is `honk.md`'s word. `honk.md` asks each skill for this table, and
  every skill that Honk runs has it in this shape.
- **"The Honk orchestrator" in `create-issue` and `slack-subscribe`.** The glossary gives "orchestrator" to
  `implement-task`. Its entry for Honk writes "the child whose orchestrator", and `honk.md` writes "the Honk
  orchestrator".
- **"Other skills that need Slack file bytes follow this skill" in `slack-file`.** It names no caller.
- **"Act on it per the skill that subscribed" in `slack-subscribe`.** It names no caller either.
- **"User-facing capability" in `create-issue`.** That user is whoever uses the product.
- **"A colleague" in the description of `slack-subscribe`.** They are the one who answers in Slack, not the
  developer.
- **The subagent that `grilling` dispatches for a fact.** It gets a question the session writes, not a brief
  file, so it gets no line on the glossary.
- **`update-glossary`, in what it does.** Three things stay for #76, which reworks the skill:
  - "The glossary" there is a child's `.agents/GLOSSARY.md`, and in the layer scopes it is home's
    `rules/glossary.md`.
  - Its lists of the kinds and of what a row must not contain say again what the opening of `frontend`'s
    glossary says, with examples and rules the file lacks. A link in their place would change what the skill
    decides.
  - Its paths and examples are `frontend`'s.
- **The scripts of `slack-file` and `slack-subscribe`**, as the ticket says.

## The glossary's text did not arrive in this session

This session was a worker started by `implement-task`, like the ones of tickets 05 and 06. The always-loaded
instructions arrived at its start, and the text of `.agents/rules/agent-docs.md` arrived with the first read of
a file under `.agents/`. The text of `.agents/rules/glossary.md` did not arrive. The session read the file
because the worker brief says to.

**Hypothesis**, still not confirmed: a subagent gets no rule that has no `paths`. This is the third worker to
record it.

## Needs the developer

None. No fix that this audit found changes what a skill does: a run of each of the eight skills takes the same
steps and decides the same after it.

**Confirmed by the developer**, with the empty list and the judgement calls of the hand-off: the two glossary
entries, "the developer" in four frontmatter descriptions, and the fix in `finalize-task`.
