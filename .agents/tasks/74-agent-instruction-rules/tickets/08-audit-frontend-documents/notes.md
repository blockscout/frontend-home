# Notes — 08

The audit of `frontend`'s `.agents/AGENTS.md`, `.agents/README.md`, the eight files of `.agents/rules/`, the two
of `.agents/reference/` and the eight local parts under `.agents/skills/`, against home's
`.agents/rules/agent-docs.md`. Each breach is listed under the statement it broke, with its fix. A path below is
from `frontend`'s `.agents/`, unless it says otherwise.

Two files had no breach: `rules/design-system.md` and `rules/design-conventions.md`.

## Breaches found and fixed

### One file owns each fact

| File | The restatement | Fix |
| --- | --- | --- |
| `AGENTS.md`, "Task workflow" | The steps of the lifecycle, where a task folder is, and that its `spec.md` stays. Home's `tasks/README.md`, `structure.md` and `concepts.md` own them | Cut. The section is one pointer |
| `README.md`, "The rules contract" | The whole section: the frontmatter for both tools, the Cursor link of a new rule, a rule with no `paths`. Home's `.agents/README.md` owns it, under the same title | Removed. A pointer to the three sections of home's README |
| `README.md`, the table | Why Cursor needs the root `AGENTS.md` link, which the table of home's README owns | Cut |
| `rules/code-quality-local.md`, `rules/typescript-local.md`, `rules/tests-unit-local.md`, the opening | What the home rule holds, and that the local rule wins. The opening of each home rule says both | "The local rule of home's `<name>` rule." |
| `rules/code-quality-local.md`, "Complexity and CRAP" | What a `BROKE` of each gate means and what fixes it, which home's `tools/code-complexity/CONTEXT.md` owns | Cut. Two pointers, each with its condition |
| `rules/code-quality-local.md`, "Links" | The module that `route()` and the route types are imported from, which `rules/architecture.md` owns | A link to "Key rules" |
| `rules/architecture.md`, "Data flow" | Where the config reads its values at runtime, which `rules/env-vars.md` owns | A link to "Runtime delivery (not build-time)" |
| `rules/env-vars.md`, "Accessing variables in code" | "Only a `config.ts` reads envs, and only `src/config` exposes the result", which `frontend`'s `src/config/CONTEXT.md` owns | A pointer with its condition |
| `rules/tests-unit-local.md`, "Shared and isolated projects" | Which file name runs in which project, and what an isolated spec gets. `frontend`'s `vitest/CONTEXT.md` owns both | A pointer with its condition |
| `rules/typescript-local.md`, "Default exports", "Window globals", "Module type declarations" | That a component is a default export, that a third-party global is declared in the global file, what the module declaration file is for, and its sample. Home's `typescript` rule says each | Cut. Each section keeps the file name or the exception that is `frontend`'s |
| `rules/typescript-local.md`, "API response types" | Where a response type comes from, which `frontend`'s `src/api/CONTEXT.md` owns | A link to the section |
| `reference/delegation-local.md`, the opening | What home's file says, and that the boundary moves by a pull request and never per task | Cut |
| `reference/tasks/project-local.md`, the opening | What home's `project.md` is for | Cut |
| `reference/tasks/project-local.md`, "Running the app" | What the command does and where the aliases are. "Running locally" of `AGENTS.md` owns both | A link to the section. The command stays: it is the value home's `project.md` asks for |
| `reference/tasks/project-local.md`, "Demo" | That the question is asked on every task, which home's `grill-the-task` says. That the `Demo` row always stays, which home's spec template says. That `none` is a decision, that the entries are positional, and that a small task keeps the answer in session: `skills/deploy-demo/demo-entries.md` owns the three | Cut. Each entry links to its section of `demo-entries.md` |
| `skills/create-pr/SKILL-local.md`, `skills/review-changes/SKILL-local.md`, the opening | What a local part is for | Cut |
| `skills/create-pr/SKILL-local.md`, "Description template" | "The home skill says when each item applies". That the row may list several services, which `spec-template-local.md` says. That the header drops an empty row, which home's spec template says | Cut |
| `skills/create-pr/SKILL-local.md`, "After the PR is created" | That a small task holds the demo answer in session | Cut |
| `skills/grill-the-task/SKILL-local.md`, `skills/review-changes/smells-local.md` | "Each entry adds to the … of the same name". The home file says how the entries add | Cut |
| `skills/implement-ticket/SKILL-local.md`, "Style leaf" | That the rule "holds the layout questions this repo has settled", which is home's sentence for the section | Cut. The section is the pointer |
| `skills/review-loop/ci-fixes-local.md`, the opening | That the file holds the procedures of the gates only this repo has, and that the escape binds them. "3. The child's own gates" of home's `ci-fixes.md` says both | Cut |
| `skills/review-loop/ci-fixes-local.md`, step 2 | "A baseline from a plain local run is never committed", which `rules/tests-visual.md` owns. The step still takes the baseline from the Docker run | Cut |
| `skills/to-spec/spec-template-local.md`, "Data & API" | "Name the env vars and feature flags", which the comment of home's template asks for | Cut |
| `skills/to-tickets/SKILL-local.md`, "Leaf skills" | What the section lists and where the answers of an interview go, which step 5 of home's `to-tickets` says. That the scaffold leaf comes before the style leaves, which home's `concepts.md` says | Cut |

### A defined term is used bare

| File | The words that explained the term | Fix |
| --- | --- | --- |
| `README.md`, the table | "what this repo adds to the home rule of the same name", for a local rule. "what this repo adds to a file of a home skill" and "… to a reference document of home, at the same path", for a local part. "One folder per specced task", for a task folder | "Local rules", "Local parts of home's skills", "Local parts of home's reference documents", "Task folders" |
| `AGENTS.md`, "TypeScript Conventions" | "what this repo adds to home's `typescript` rule", for the local rule | "its local rule" |
| The three local rules, the opening | "what this repo adds to those conventions or does differently", with the term missing | The term, in the opening above |

### One thing has one name

| File | The second name | Fix |
| --- | --- | --- |
| `reference/delegation-local.md` | "a human", for the developer | "the developer" |
| `skills/review-changes/SKILL-local.md` | "human-generated" | "the developer generates them" |
| `skills/to-tickets/SKILL-local.md` | "user-facing interview" | Gone with its sentence, above |
| `skills/to-tickets/SKILL-local.md`, "Visual tests" | "a slice", for a vertical slice. In `frontend` a slice is also a folder of `src/slices/` | "a vertical slice" |
| `rules/code-quality-local.md` | "the home repo", in a line this ticket rewrote | "home" |

### A pointer says when to open the target

| File | The pointer | Fix |
| --- | --- | --- |
| `AGENTS.md`, six sections from "Domain terminology" to "Testing" | "See `<file>` for …", with a list of what the file holds | The condition for reading each file |
| `AGENTS.md`, "Running locally" | "how the fetch and env layering work is documented in `tools/dev-server/CONTEXT.md`" | "Before changing how …, read …" |
| `AGENTS.md`, "Per-directory context" | Each of the twenty lines said what the `CONTEXT.md` holds | One condition for the list. A line names the area, and adds any other time to read its file |
| `AGENTS.md`, the decision records | No condition for reading a record | "Read a record before changing what it decided" |
| `AGENTS.md`, "Task workflow" | What `project-local.md` and `delegation-local.md` hold | Cut. The home file that names a local part sends the reader to it |
| `AGENTS.md`, "Editing this instruction set" | What the README owns | The condition alone |
| `README.md` | Home's README "owns the contract for a local rule and a local part: what each holds, and how a home file names it" | Three sections of it, each with its condition |
| `rules/code-quality-local.md` | "Reading a failure and suppressing a finding: `<file>`". "How a score is counted, …: `<link>`". "How this repo's scope and caps are derived, …: `<link>`" | "When it fails, and before …, read …", for each |
| `rules/env-vars.md` | The stages of the pipeline, before `deploy/scripts/CONTEXT.md`. "see … for how the schemas are organized and where to add new rules". "The convention, its ESLint enforcement and its exemptions: `<file>`". What each of the two skills is a checklist of | The condition for each file. The skills are named alone |
| `rules/tests-visual.md` | "Flags, the Docker setup, and where the reports land are in …" | "For a flag, …, read …" |
| `rules/typescript-local.md` | "File naming lives in `./architecture.md`" | "For file naming, read …" |
| `reference/tasks/project-local.md`, "Demo" | "What an answer may hold, how the `Demo` row is written and how its entries deploy are in …" | Cut. Each entry links to the section it needs |
| `skills/create-pr/SKILL-local.md`, "Labels" | "Every label and its meaning is in …" | "For what a label means, read …" |
| `skills/review-changes/smells-local.md` | "see `src/slices/CONTEXT.md` on slice ownership" | "before reporting it, read …" |
| `skills/review-loop/ci-fixes-local.md`, step 1 | "`.agents/rules/tests-visual.md` has the command" | "with the command of …", as a link |

### A section of another file is referenced by an anchor link

| File | The reference | Fix |
| --- | --- | --- |
| `rules/architecture.md`, `rules/env-vars.md` | "The toolkit" in `src/config/CONTEXT.md`, the label of a list entry | A link to "Exemptions the rules allow", the section that holds the entry |
| `rules/env-vars.md` | The file `src/config/CONTEXT.md`, for its convention | A link to "The convention" |
| `rules/typescript-local.md` | `src/api/CONTEXT.md` with a quoted title. The file `./architecture.md`, for file naming | Two links |
| `rules/tests-visual.md` | "see Component mounting", a title of its own file | An in-page link |
| `reference/tasks/project-local.md`, "Demo" | "The runs" in that file, "the order rule of that file", "the options that file gives" | Links to "The runs", "The row" and "The answer" of `demo-entries.md` |
| `skills/create-pr/SKILL-local.md` | "the question under `## Demo` in `.agents/reference/tasks/project-local.md`". The file `demo-entries.md`, for its runs | Two links |
| `skills/review-changes/SKILL-local.md` | The file `delegation-local.md`, for its entry on baselines | A link to "Humans only" |
| `skills/review-changes/smells-local.md` | `src/slices/CONTEXT.md` "on slice ownership" | A link to "Child-slice ownership" |
| `skills/review-loop/ci-fixes-local.md` | The file `tests-visual.md`, for the Docker command | A link to "File naming and location" |
| `skills/to-tickets/SKILL-local.md` | "the Purpose section of `.agents/rules/tests-visual.md`" | A link |

### A document that others call does not name its callers

| File | The callers | Fix |
| --- | --- | --- |
| `reference/tasks/project-local.md`, "Demo" | "the land step reads it", "for the demo offer of `create-pr` Mode C" | Cut |
| `skills/create-pr/SKILL-local.md`, `skills/review-changes/SKILL-local.md`, the opening | "A session started in home reads it" | Cut |

### The other statements

No breach of "a new variant of a workflow extends the file that owns the fact" was found. "A mechanical step is
tried as a check, then a hook, then a script" binds new and changed text, and the audit for it is #75.

## Outside the rule

`README.md`, the `GLOSSARY.md` row of the table: its two cells were in each other's column. "What it is" said how
the file is reached, and "Reached by" was empty. The row now says what the file is and how it is reached.

## The links were checked

- `pnpm lint:doc-links` and `pnpm lint:cspell` pass in `frontend`. `pnpm lint:doc-links` passes at the home root.
- Home's build of the checker, from this branch, was run at `frontend`'s root too. It has the in-page anchor
  check and GitHub's anchors, and it reported nothing.
- The one in-page link written here is `[Component mounting](#component-mounting)` in `rules/tests-visual.md`. It
  was read against the heading `## Component mounting` of the file.
- No heading that a link of this ticket targets has a dash or an ampersand between two words.

## The references into home

Each name and each title was read in home, on this branch.

| File of `frontend` | Names | In home |
| --- | --- | --- |
| `AGENTS.md` | the `code-quality`, `typescript`, `tests-unit`, `docs` and `adr` rules. The task-workflow `README.md` | `.agents/rules/<name>.md`. `.agents/reference/tasks/README.md`, titled "The task workflow" |
| `README.md` | `.agents/README.md`, with "The rules contract", "Local rules in a child" and "Local parts of a skill in a child" | The file and the three headings |
| `rules/code-quality-local.md` | the `code-quality` rule. By URL: `tools/code-complexity/CONTEXT.md` and its `docs/CALIBRATION.md` | The rule and both files |
| `rules/tests-unit-local.md`, `rules/tests-visual.md` | the `tests-unit` rule | The rule |
| `rules/typescript-local.md` | the `typescript` rule, with "Schema-derived types" | The rule and the heading |
| `reference/delegation-local.md` | `delegation.md`. Its headings "Agents, within bounds" and "Humans only", and its entry "Fixing a red CI run" | The file, both headings and the entry |
| `reference/tasks/project-local.md` | `project.md`. Its sections "Running the app", "Demo" and "Visual assets" | The file, and the three rows of its table |
| `skills/create-pr/SKILL-local.md` | the `create-pr` skill. Its sections "Labels", "Check", "Description template" and "After the PR is created". Its modes A, B and C | The skill, the four rows of its table, and the three modes |
| `skills/grill-the-task/SKILL-local.md` | the `grill-the-task` skill. "Research" and "Interview domains". The entries "The codebase", "The API", "Field propagation" and "Data & API" | The skill names both sections, and has the four entries |
| `skills/implement-ticket/SKILL-local.md` | the `implement-ticket` skill. "Style leaf" and "Checks" | The skill names both |
| `skills/review-changes/SKILL-local.md`, `smells-local.md` | the `review-changes` skill and its `smells.md`. "Not a finding". The smell "Feature Envy" | The skill, the file, the section name and the smell |
| `skills/review-loop/ci-fixes-local.md` | `ci-fixes.md` of the `review-loop` skill. "The escape" | The file. Its heading is "2. The escape" |
| `skills/to-spec/spec-template-local.md` | `spec-template.md` of the `to-spec` skill. The `Backend` row and "Data & API" | The file, the row and the heading |
| `skills/to-tickets/SKILL-local.md` | the `to-tickets` skill. "Leaf skills" and "Visual tests" | The skill names both |

## What tickets 04 to 07 record for `frontend`

Nothing among the files of this ticket. Tickets 04, 05 and 07 each say that no file of a child names a heading
they renamed, and ticket 06 renamed none. A search of `frontend`'s `.agents/` for each old title confirmed it.
The status `needs_user` is in three skills of `frontend`, which are ticket 09's, and the developer ruled on
ticket 04 that it stays.

## Headings renamed or removed

| Heading | Change | Named in `frontend` | Named in home |
| --- | --- | --- | --- |
| `README.md`, "The rules contract" | removed | `AGENTS.md`, in a sentence this ticket cut | nowhere. Home links its own section of that title |

No other heading changed. Two titles that other files of `frontend` name are as they were: "Temporary files" of
`AGENTS.md`, and "Mock flow" of `rules/tests-visual.md`.

## For the move of the pin

| File | Line | The reference | The section |
| --- | --- | --- | --- |
| `.agents/skills/to-tickets/SKILL-local.md` | 12 | "Its interview is Step 0" | `## Step 0 — Agree on the shape (REQUIRED before writing anything)` of `.agents/skills/add-new-page/SKILL.md`. On GitHub its anchor is `#step-0--agree-on-the-shape-required-before-writing-anything` |

## For ticket 09

- **This ticket links three headings of `skills/deploy-demo/demo-entries.md`**: "The answer", "The row" and "The
  runs". The links are in `reference/tasks/project-local.md` and `skills/create-pr/SKILL-local.md`. A rename
  there takes them.
- **The opening of `demo-entries.md` names its callers**, and says how the task skills reach it.
- **`diagnose-bug` names "Temporary files" of `AGENTS.md` by title**, in `loops.md` and in `SKILL.md`.
- **`add-env-var` and `deprecate-env-var` point at `rules/env-vars.md` with a summary of it.** The rule no longer
  says what either skill is a checklist of.

## Left as they are

- **The opening of `AGENTS.md`.** It says what a session started inside `frontend` lacks, which "Local rules in a
  child" of home's README owns. `add-child` asks the file to say that sessions start in home, and a session
  started in `frontend` has this file and no file of home.
- **"The home repo"**, in the opening of `AGENTS.md` and in `README.md`. It reads as home plus a plain word, and
  the title of home's own `AGENTS.md` has it.
- **The GitHub URLs into home**: to home's `.agents/README.md` from `README.md`, and to two documents of
  `tools/code-complexity/` from `rules/code-quality-local.md`. A URL is not a path out of the child, and
  `add-child/agent-setup.md` asks for one in the registry of what a child takes from home. Each link names its
  document beside the URL.
- **The modes A, B and C in `skills/create-pr/SKILL-local.md`.** They are identifiers of home's `create-pr`,
  whose table asks the section for the labels "per mode".
- **The section names of the pull request template in `skills/create-pr/SKILL-local.md`.** They are the sections
  of the body the skill writes, and the template is under `docs/`.
- **"Its interview is Step 0"** in `skills/to-tickets/SKILL-local.md`: see
  [For the move of the pin](#for-the-move-of-the-pin).
- **The lines of the decision records in `AGENTS.md` say what each record decided.** That is the operand of the
  condition, as in home. The list has two of the four records of `.agents/adr/`, and the records are not this
  ticket's.
- **`rules/architecture.md` says "(see `.agents/rules/env-vars.md`)" and "(see `.agents/rules/design-system.md`)".**
  Each names a whole file, in the sentence that needs it.
- **The values that the code owns**: the colours, the radii, the shadows and the text styles of
  `rules/design-system.md`, and the tables of `rules/architecture.md`. The rule is about a fact in two
  documents.
- **"Running locally" and "Temporary files" stay in `AGENTS.md`.** Whether every session needs them is a question
  of the layer scopes, and moving them is no fix of a restatement.
- **`*.isolated.spec.ts(x)` in "Temporary files" of `AGENTS.md`.** It is the name that section gives a probe, with
  its reason.
- **`reference/delegation-local.md` and `skills/review-loop/ci-fixes-local.md` both speak of a baseline update.**
  The first has the boundary and the second has the procedure.
- **"the only run whose pixels match CI"** in `skills/review-loop/ci-fixes-local.md`. It is the reason for the
  file's own step.
- **The heading "Humans only" and `needs-human`.** They are identifiers, as ticket 04 left them in home.
- **"User-facing UI", "an authenticated user" and "operator-facing"** in the rules. Each is whoever uses the
  product or runs an instance, not the person in the session.
- **`rules/tests-visual.md` describes `hooksConfig.router` twice.** Both are in the one file.

## The glossary's text did not arrive in this session

This session was a worker started by `implement-task`, like the ones of tickets 05 to 07. The text of home's
`.agents/rules/agent-docs.md` arrived with the first reads of files under `.agents/`. The text of
`.agents/rules/glossary.md` did not arrive. The session read the file because the worker brief says to.

**Hypothesis**, still not confirmed: a subagent gets no rule that has no `paths`. This is the fourth worker to
record it.

## Needs the developer

- **`skills/review-loop/ci-fixes-local.md`, step 2, the path of the spec.** The step names the spec as
  `.agents/tasks/<issue>-<slug>/spec.md`. Where a task folder is belongs to "The tree" of home's
  `structure.md`, so the path breaks "one file owns each fact". It is also wrong in a spanning task that another
  repository leads: the folder is in the lead, and `frontend` has no such file. The fix proposed:

  ```md
  2. **Decide what the diff is.** Match the changed region to the PR's diff and to the Functional Requirements
     of the task's spec (on a non-task PR, the PR body).
  ```

  A run in such a task would then read the spec in the lead, where today it is sent to a path that is not there.
  It would decide differently, so the fix was not made without a ruling. In a task that `frontend` leads, no run
  changes. The recommendation is to make it.

  **Agreed by the developer**, in a reply the orchestrator relayed. The fix is made as proposed.

- **`README.md`, the last line: "To check what actually loaded in a session, run `/context` in Claude Code and
  look under Memory files."** It is true in any repository, so it belongs in home: "The rules contract" of home's
  `.agents/README.md` is the place. Home's tickets are done, so the line stays in `frontend`. The fix proposed:
  move the line to home's README and cut it here. That is a change to home. The recommendation is to leave it in
  this task.

  **Left by the developer**, in the same reply. The line stays in `frontend`'s README.
