# Notes — 09

<!-- cspell:ignore requiredif -->

The audit of the eleven skills that `frontend` owns, against home's `.agents/rules/agent-docs.md`:
`add-api-resource`, `add-env-var`, `add-new-page`, `deploy-demo`, `deprecate-env-var`, `diagnose-bug`,
`publish-beta-types`, `release`, `resolve-api-url`, `resolve-config-request` and `triage-monitoring-event`, with
every supporting markdown file. Each breach is listed under the statement it broke, with its fix. A path below
is from `frontend`'s `.agents/skills/`, unless it says otherwise.

All seventeen files changed.

## Breaches found and fixed

### One file owns each fact

| File | The restatement | Fix |
| --- | --- | --- |
| `add-api-resource/SKILL.md`, Step 3 | That some payloads are hand-typed in a `types/api.ts`, and that it is the usual place for a local type. `frontend`'s `src/api/CONTEXT.md` owns both | Two links to "The exceptions" |
| `add-env-var/SKILL.md`, the opening and Step 0 | The three value types, each with a description, which `rules/env-vars.md` owns | "one of the three in Value types", as a link. The `_URL` suffix stays: no other file states it |
| `add-env-var/SKILL.md`, Step 1 | How an undocumented variable is kept from the browser, which `rules/env-vars.md` owns | "For why the row is mandatory, read Runtime delivery" |
| `add-env-var/SKILL.md`, Step 2 | The helper for each value type, and the ban on `process.env` in client code. `rules/env-vars.md` owns both | "the helper that Value types gives for its type" |
| `add-new-page/SKILL.md`, Step 0 | The test that tells a slice from a feature, which `rules/architecture.md` owns | A link to "Slice vs feature" |
| `add-new-page/wiring.md`, the opening | How the phase is entered, and what a direct entry runs first. Step 10 of `SKILL.md` owns both | Cut |
| `deploy-demo/SKILL.md`, "Prerequisites" | What `check-github-cli` does: `gh auth status`, and no further step when it fails | Cut. The skill is named |
| `deprecate-env-var/SKILL.md`, A5 | Why a removed variable goes in `deprecatedEnvs`, which `frontend`'s `tools/dev-server/CONTEXT.md` owns | "For why, read Dropped envs", as a link |
| `diagnose-bug/SKILL.md`, step 8 | That a screenshot baseline is the developer's to generate, which `reference/delegation-local.md` owns | A link to "Humans only" |
| `diagnose-bug/SKILL.md`, step 9 | Four rules of a Slack reply: the answer first, the reader's vocabulary, four sentences, and where the detail stays. "Content" of home's `slack-message.md` owns them | Cut. The sentence names the document and the section |
| `publish-beta-types/SKILL.md`, the opening | Where the types packages are generated and published, and when a stable version is. `frontend`'s `src/api/CONTEXT.md` owns both | Cut. "Before Step 0, read Where a resource's response types come from" |
| `publish-beta-types/SKILL.md`, Step 3 | Why `@beta` is never pinned | "For why, read Stable vs. beta package versions" |
| `release/SKILL.md`, `alpha` | What goes in the roll-up request and where each part comes from, which `slack-message-template.md` owns | "Write the message as `slack-message-template.md` says". The release page as a second source of the notes moved to the template |
| `release/slack-message-template.md`, the opening | "Always draft first", which the `alpha` step of `SKILL.md` owns. That home's `TEAM.md` is the one source of a Slack ID, which that file says | Cut |
| `release/slack-message-template.md`, twice | The form of a group mention, which "Addressing" of home's `slack-message.md` owns | "mention it as home's `slack-message.md` → Addressing says for a group" |
| `resolve-api-url/SKILL.md`, the opening | How a request URL is assembled, which `src/api/CONTEXT.md` owns | "Before Step 1, read How a request URL is assembled". Step 4 keeps the formula: it is the step |
| `resolve-config-request/SKILL.md`, "The DevOps message" | The form of a person's mention | "as home's `slack-message.md` → Addressing says for a person" |
| `resolve-config-request/SKILL.md`, "Value formatting" | Why a JSON value takes single quotes, which `rules/env-vars.md` owns | A link to "2. JSON-encoded strings" |
| `resolve-config-request/SKIN-REQUESTS.md`, "Demo mechanics" | The steps that add a preset, which `tools/dev-server/CONTEXT.md` owns | "add it as `tools/dev-server/CONTEXT.md` says for a new preset" |
| `resolve-config-request/SKIN-REQUESTS.md`, "On the designer's reply" | That a question of intent goes to the developer, which "Sure" of `SKILL.md` owns | "as Sure says", as a link |
| `triage-monitoring-event/rollbar.md` | That the run stops at a group item and asks for a constituent item, which step 3 of `SKILL.md` owns | Cut |

### A defined term is used bare

No breach. A term of home's glossary that these files use is written bare: "the style leaf" in `add-new-page`,
"a task" and "a spec" in `deploy-demo`, "local rules" in `triage-monitoring-event`.

### One thing has one name

| File | The second name | Fix |
| --- | --- | --- |
| `add-api-resource/SKILL.md` | "the user", ten times | "the developer" |
| `add-new-page/SKILL.md`, `wiring.md` | "the user", twelve times | "the developer" |
| `deploy-demo/SKILL.md` | "the user", four times | "the developer" |
| `deprecate-env-var/SKILL.md` | "the user", twice | "the developer" |
| `diagnose-bug/SKILL.md` | "the user", twice. "a human", for the one who generates a baseline | "the developer". The second went with the restatement above |
| `publish-beta-types/SKILL.md` | "the user", twice | "the developer" |
| `release/SKILL.md` | "the operator", twelve times, one of them in the frontmatter `description` | "the developer" |
| `release/slack-message-template.md` | "the user" | Gone with its line, above |
| `resolve-config-request/SKILL.md`, `SKIN-REQUESTS.md` | "the user", fourteen times, and the entry "The user is the face" | "the developer". The entry is "The developer is the face" |
| `triage-monitoring-event/SKILL.md` | "the user", three times | "the developer" |

### A pointer says when to open the target

| File | The pointer | Fix |
| --- | --- | --- |
| `add-api-resource/SKILL.md`, `publish-beta-types/SKILL.md` | "Background reading: …", in the second with a list of what the section holds | "Before Step 3, read …", "Before Step 0, read …" |
| `add-env-var/SKILL.md`, `deprecate-env-var/SKILL.md`, the opening | "Read `.agents/rules/env-vars.md` first for background: how runtime delivery works, …", and "the rule is the concept doc" | "Read `env-vars.md` first", as a link |
| `add-env-var/SKILL.md`, Step 3 | "The full procedure (which schema file, …) lives in …" | "Add the rule and its spec cases as Adding a new variable says" |
| `add-new-page/SKILL.md`, Step 1 | What `add-env-var` covers, as a list | Cut. What it does not create stays |
| `add-new-page/wiring.md`, Step W5 | "(see `tools/dev-server/`)" | "as Running locally says", as a link |
| `deploy-demo/SKILL.md`, "Overview" | "… — slots, image reuse, sequencing, how a failed run is read — is `demo-entries.md`" | "Before deploying the entries of a task's `Demo` row, read `demo-entries.md`" |
| `deprecate-env-var/SKILL.md`, the check of `deployment-values` | "see the `check-github-cli` skill" | "follow the `check-github-cli` skill first" |
| `deprecate-env-var/SKILL.md`, "Both branches" | "the command and the spec conventions … are in …" | "with the command and the spec conventions of Adding a new variable" |
| `release/SKILL.md`, the opening | "Which phase to run, and the release model behind it, is `docs/RELEASING.md`; what a phase does is `pnpm release --help`" | "Before picking a phase, read …. For what a phase does, run …" |
| `release/SKILL.md`, "A hotfix" | "where the branch is cut from, and how a fix found on staging reaches the open release, is the decision table in …" | "Before starting one, and when a fix is found on staging, read I need to…", as a link |
| `resolve-config-request/SKILL.md` | "How fetch and env layering work: `<file>`". "Schema organisation: `<file>`" | "For how …, read …", for each |
| `triage-monitoring-event/SKILL.md`, the opening | "everything provider-specific — reaching the tool, reading an event, muting it — is in `rollbar.md`" | "Before the first one, read `rollbar.md`, the provider doc, for how each is done" |
| `triage-monitoring-event/SKILL.md`, step 4 | "see the provider doc for what the frames do and do not give" | "For what the frames do and do not give, read Reading an event" |

### A section of another file is referenced by an anchor link

| File | The reference | Fix |
| --- | --- | --- |
| `add-api-resource/SKILL.md`, three times, and `publish-beta-types/SKILL.md` | *Where a resource's response types come from* in `src/api/CONTEXT.md` | Links, two of them to "The exceptions" |
| `add-env-var/SKILL.md` | "env-vars.md § "Value types"". "the "Adding a new variable" section" of the validator's `CONTEXT.md` | Links |
| `deprecate-env-var/SKILL.md` | "`tools/dev-server/CONTEXT.md` § "Dropped envs"" | A link |
| `publish-beta-types/SKILL.md` | "the background reading", for the reason `@beta` is not pinned | A link to "Stable vs. beta package versions" |
| `release/SKILL.md` | "the decision table in `docs/RELEASING.md`" | A link to "I need to…" |
| `resolve-api-url/SKILL.md` | *How a request URL is assembled* in `src/api/CONTEXT.md` | A link |
| `resolve-config-request/SKILL.md` | "its `CONTEXT.md` ("Validating a real instance config by hand")" | A link |
| `resolve-config-request/SKILL.md`, four times | "**Fetched configs** below", "**Validation** below", "**The DevOps message** below", "see below": titles of its own file | In-page links |
| `resolve-config-request/SKIN-REQUESTS.md` | "parent **Fetched configs**", twice. "the *Sure* principle". "from **Read current state** through **Send, then hand over**" | Five links into `SKILL.md` |
| `resolve-config-request/SKIN-REQUESTS.md`, four times | "**Phase 1**", "**Demo mechanics**", "**On the designer's reply**", "**Phase 2**": titles of its own file | In-page links |
| `diagnose-bug/SKILL.md`, `loops.md` | "AGENTS.md → Temporary files", in each | Links |
| `diagnose-bug/loops.md` | "step 2 of the `diagnose-bug` skill". "step 9" | Links to "2. Build a red loop" and "9. Report" |
| `triage-monitoring-event/SKILL.md` | "the provider's **precheck**", "**Fetch the event**", "**Mute the event** per the provider doc", "See explanation in provider doc" | Links to "Precheck", "Reading an event" and "Muting" of `rollbar.md` |

Three references into home got the title of their section: "the approve-before-sending rule of home's
`AGENTS.md`" in `diagnose-bug`, `SKIN-REQUESTS.md` and `triage-monitoring-event` now ends with "Slack: messages,
people and channels".

### A document that others call does not name its callers

| File | The callers | Fix |
| --- | --- | --- |
| `add-api-resource/SKILL.md`, Step 1 | "later for stub values in the wiring phase": a phase of `add-new-page` | "the stub values of the code that consumes the resource" |
| `add-api-resource/SKILL.md`, Step 3 | "In a page flow this degrades to layout-only (the page's `TODO (api-data):` markers stay in place)" | Moved to Step W1 of `add-new-page/wiring.md`, the caller |
| `add-new-page/wiring.md`, the title and the opening | "(Step 10 of `add-new-page`)". "Entered from Step 10 of `SKILL.md`" | The title is "Data-wiring phase of `add-new-page`". The sentence is cut |
| `deploy-demo/SKILL.md`, "Overview" | "which `finalize-task` and `create-pr` follow" | Cut |
| `deploy-demo/demo-entries.md`, the opening and "The answer" | "the `deploy-demo` runs that `finalize-task` and `create-pr` Mode C trigger". "The task skills reach it through `## Demo` in …". "the land step reads it" | Cut. The opening says what the file holds |
| `release/slack-message-template.md`, the opening | "Used by the `alpha` phase of the `release` skill" | "The request to the DevOps team to …" |

### The other statements

No breach of "a new variant of a workflow extends the file that owns the fact" was found. "A mechanical step is
tried as a check, then a hook, then a script" binds new and changed text, and the audit for it is #75.

## The links were checked

- `pnpm lint:doc-links` and `pnpm lint:cspell` pass in `frontend`. `pnpm lint:doc-links` and
  `pnpm lint:skill-links` pass at the home root.
- Home's build of the checker, from this branch, was run at `frontend`'s root too. It has the in-page anchor
  check and GitHub's anchors, and it reported nothing.
- No link that this ticket wrote to another file targets a heading with a dash, an ampersand or a slash between
  two words. `frontend`'s own run takes each of them.
- Two in-page links target such a heading: `#phase-1--demo` and `#phase-2--ship` in `SKIN-REQUESTS.md`. They
  are written as GitHub gives them. Home's run resolves them, and `frontend`'s own run does not check an in-page
  anchor.

## The references into home

Each name and each title was read in home, on this branch.

| File of `frontend` | Names | In home |
| --- | --- | --- |
| `deploy-demo/SKILL.md`, `deprecate-env-var/SKILL.md`, `publish-beta-types/SKILL.md`, `release/SKILL.md`, `resolve-config-request/SKILL.md`, `SKIN-REQUESTS.md` | the `check-github-cli` skill | The skill |
| `diagnose-bug/SKILL.md` | `slack-thread.md`. `delegation.md`. The `create-pr` skill, Mode C. `slack-message.md` → Content. `TEAM.md` and its "Own:" lines. `AGENTS.md`, "Slack: messages, people and channels". `honk.md` | The six documents, the skill and its mode, both headings, and an "Own:" line under each team |
| `diagnose-bug/loops.md` | the `tests-unit` rule | The rule |
| `release/slack-message-template.md` | `TEAM.md`, with DevOps → Channels and QA → Groups. `slack-message.md` → Addressing | The file, both pairs of headings, the channel `blockscout-devops-requests`, and the heading "Addressing" |
| `resolve-config-request/SKILL.md` | the `create-issue` and `create-pr` skills. `slack-thread.md`. `TEAM.md`. `slack-message.md` → Addressing. `honk.md` | The two skills, the four documents and the heading |
| `resolve-config-request/SKIN-REQUESTS.md` | the `slack-subscribe` skill and its `--remove`. `AGENTS.md`, "Slack: messages, people and channels" | The skill, the option, the file and the heading |
| `triage-monitoring-event/SKILL.md` | `slack-thread.md`. The `code-quality`, `typescript` and `tests-unit` rules. The `create-pr` skill, Mode C. `slack-message.md`. `AGENTS.md`, "Slack: messages, people and channels". `honk.md` | Each of them |

## What tickets 01 and 04 to 08 record for `frontend`

- **Ticket 01** has no `notes.md`.
- **Ticket 04**: the status `needs_user` is in `resolve-config-request`, `diagnose-bug` and
  `triage-monitoring-event`. The developer ruled that it stays, and it is as it was.
- **Tickets 04, 05 and 07** renamed headings in home. No file of this ticket names one of them, by title or by
  anchor.
- **Ticket 07**: the `## Run by Honk` section of the same three skills is left as home's `create-issue` has it.
  See [Left as they are](#left-as-they-are).
- **Ticket 08**, four items:
  - The headings "The answer", "The row" and "The runs" of `deploy-demo/demo-entries.md` are as they were, so the
    links of ticket 08 hold.
  - The opening of `demo-entries.md` no longer names its callers.
  - `diagnose-bug` links "Temporary files" of `AGENTS.md`, in `SKILL.md` and in `loops.md`.
  - `add-env-var` and `deprecate-env-var` point at `rules/env-vars.md` with no summary of it.

## Every skill of `frontend` is in the file list

`frontend`'s `.agents/skills/` has eighteen directories. Eleven hold a `SKILL.md`, and they are the eleven of
this ticket. The other seven hold local parts alone, which ticket 08 audited: `create-pr`, `grill-the-task`,
`implement-ticket`, `review-changes`, `review-loop`, `to-spec` and `to-tickets`.

## Headings renamed or removed

| Heading | Change | Named in `frontend` | Named in home |
| --- | --- | --- | --- |
| `add-new-page/wiring.md`, the title "Data-wiring phase (Step 10 of `add-new-page`)" | "Data-wiring phase of `add-new-page`" | nowhere | nowhere |

No other heading changed. "Step 0 — Agree on the shape (REQUIRED before writing anything)" of `add-new-page` is
as it was, so `frontend`'s local part of `to-tickets` did not change.

## For the move of the pin

Each reference is to a section whose anchor on GitHub has two hyphens. It stays as it is until `frontend`'s pin
of home moves. The first line of ticket 08's table is still open too.

| File | Line | The reference | The section |
| --- | --- | --- | --- |
| `.agents/skills/add-api-resource/SKILL.md` | 41 | "`publish-beta-types` Step 0 inputs" | `## Step 0 — Interview + prerequisites` of `.agents/skills/publish-beta-types/SKILL.md`. Its anchor is `#step-0--interview--prerequisites` |
| `.agents/skills/add-new-page/SKILL.md` | 110 | "the Step 0 interview of the `add-api-resource` skill" | `## Step 0 — Interview (REQUIRED before writing anything)` of `.agents/skills/add-api-resource/SKILL.md`. Its anchor is `#step-0--interview-required-before-writing-anything` |
| `.agents/skills/add-new-page/SKILL.md` | 269 | "its verify step (W5)" | `## Step W5 — Verify` of `.agents/skills/add-new-page/wiring.md`. Its anchor is `#step-w5--verify` |
| `.agents/skills/add-new-page/wiring.md` | 20 | "its Step 0 answers" | The section of `add-api-resource`, two lines up |
| `.agents/skills/add-new-page/wiring.md` | 80 | "Step 0 item 7" | `## Step 0 — Agree on the shape (REQUIRED before writing anything)` of `.agents/skills/add-new-page/SKILL.md`. Its anchor is `#step-0--agree-on-the-shape-required-before-writing-anything` |
| `.agents/skills/resolve-config-request/SKIN-REQUESTS.md` | 48 | "as `tools/dev-server/CONTEXT.md` says for a new preset" | `## Adding / removing a preset` of that file. Its anchor is `#adding--removing-a-preset` |
| `.agents/skills/deprecate-env-var/SKILL.md` | 187 | "a companion rule as the tool's `CONTEXT.md` says" | The heading on companion variables of `deploy/tools/envs-validator/CONTEXT.md`. Its anchor is `#companion-variables-requires--requiredif-on-the-object`. The sentence is the second entry of [Needs the developer](#needs-the-developer) |

## Left as they are

- **The `## Run by Honk` section of `resolve-config-request`, `diagnose-bug` and `triage-monitoring-event`.** Its
  "Resumed?" column repeats the one of home's `honk.md`, and "a human", "the Honk orchestrator" and "the worker
  profile" are the words of `honk.md` and of home's `create-issue`. Ticket 07 left that table in home, and the
  developer confirmed it.
- **"Needs human fix"** in `diagnose-bug`. It is the name of an outcome, in two tables and in the report. The
  row that defines it is the first entry of [Needs the developer](#needs-the-developer), and it now names
  "Humans only", the heading of home's `delegation.md`.
- **"A rung that needs a human to click"** in `diagnose-bug/loops.md`. The one who clicks may be the reporter,
  who is not the developer.
- **"Operator"** in `deprecate-env-var` and `resolve-config-request`, and **"a real user"**, "user info" and
  "when users hover" in `triage-monitoring-event`, `add-env-var` and `add-new-page`. Each is whoever runs an
  instance or uses the product.
- **"The requester", "the reporter" and "the designer"** in `resolve-config-request` and `diagnose-bug`. Each is
  a colleague on Slack or GitHub.
- **"A spec"** for a Vitest file in `diagnose-bug`. It is the name of the file, `*.spec.ts`, and `frontend`'s
  rules use it so. The glossary ties its "spec" to a task.
- **"The task description"** in `add-api-resource` and `add-new-page`. The word is plain there: a run outside
  the task workflow has one too.
- **A reason in a clause beside a skill's own instruction**, where the paragraph links the owner or the owner
  is outside `.agents/`:
  - "stable versions are published only on API releases" in `add-api-resource`;
  - why `/node-api/proxy` is never used, and what the `service:` prefix selects, in `resolve-api-url`;
  - "dotenv-cli: the first `-e` file wins" and what `--omit-local-envs` drops in `resolve-config-request`;
  - "the release process replaces it" for `upcoming`, in the two env-var skills;
  - what the container does with an asset, in Step 5 of `add-env-var`;
  - "`deploy-demo` aborts on a run already in progress" in `demo-entries.md`.
- **"How removal is enforced" in `deprecate-env-var`.** It names two checks of the validator. The validator's
  `CONTEXT.md` has the first in half a sentence and lacks the second, and that file is outside this ticket.
- **The `repository` field as the pointer from a package to its repo**, in `publish-beta-types` and in
  `src/api/CONTEXT.md`. The step that repairs a stale cell of the table needs it, and the second copy is
  outside `.agents/`.
- **"Private mode" in `add-env-var`.** It is a rule for a config file that a skill holds, and no other document
  states it. Whether it belongs in `rules/env-vars.md` is a question of the layer scopes, and moving it is no
  fix of a restatement.
- **What `add-api-resource` hands back, in Step W1 of `add-new-page/wiring.md`.** It is what the caller takes,
  and it is in the caller.
- **"A visual item still with the designer is a question on the task"** in `add-new-page`. It is the reason
  for the skill's own rule on markers.
- **The commands in brackets after a script name**: "(`tsc -p ./tsconfig.json`)" and "(runs `nextjs-routes`)" in
  `add-new-page`. They repeat `package.json`, which is no agent document.
- **"its README *Usage* section"** in `add-api-resource`. The file is in `node_modules`, where no link
  resolves.
- **"Other token sources … are in its README"** in `rollbar.md`. The README is the MCP server's.
- **The modes of `create-pr` and the phases of the release CLI**, by letter and by name. They are identifiers.
- **The helpers of a Vitest spec in the first rung of `loops.md`, and "First load takes up to a minute".** The
  rung is the skill's own short list.
- **A step number or a bold title inside the file that holds it**, where the sentence has no "above" or
  "below": "Step 3" in `add-api-resource`, "step 9" in `diagnose-bug`, "a **Scope** exit" in
  `resolve-config-request`.
- **Step W5 of `add-new-page/wiring.md` asks for no `TODO (api-data):` marker**, and Step W1 now says a deferred
  resource keeps its markers. The two were in two files before. The sentence moved as it was.
- **The code templates under `add-new-page/templates/`**, as the ticket says.

## The glossary's text did not arrive in this session

This session was a worker started by `implement-task`, like the ones of tickets 05 to 08. The text of home's
`.agents/rules/agent-docs.md` arrived with the first reads of files under `.agents/`. The text of
`.agents/rules/glossary.md` did not arrive. The session read the file because the worker brief says to.

**Hypothesis**, still not confirmed: a subagent gets no rule that has no `paths`. This is the fifth worker to
record it.

## Needs the developer

- **`diagnose-bug/SKILL.md`, step 6, the row "Needs human fix".** It says what is on the developer's side of the
  delegation boundary: "(styling to a mockup, a visual asset, a design call)". "Humans only" of home's
  `delegation.md` owns that list, so the brackets break "one file owns each fact". The copy has drifted: home
  puts "Final markup and styling to the mockup" under "Agents, within bounds". The fix proposed:

  ```md
  | **Needs human fix** | The cause is found, but the fix is under "Humans only" of that boundary; or the bug lives only on the release branch (a bad pick; `origin/main` is clean) — name the pick, open no PR. |
  ```

  A run would then decide differently in one case: a bug whose fix is styling to a mockup is "Needs human fix"
  under today's text, and "Fix PR" under the fix. So the fix was not made without a ruling. The recommendation
  is to make it: the row above it already sends the reader to the boundary for what an agent may do.

  **Agreed by the developer**, in a reply the orchestrator relayed. The fix is made as proposed.

- **`deprecate-env-var/SKILL.md`, Branch B, Phase 1, step 4, the rule that rejects the old variable.** It gives
  the mechanism: "(a `.when` on the new name with a `not-exist` test in the otherwise-branch, see the tool's
  `CONTEXT.md`)". How a rule between two variables is written belongs to the heading on companion variables of
  `deploy/tools/envs-validator/CONTEXT.md`, so the brackets break "one file owns each fact". The copy has
  drifted: the schemas are valibot, that `CONTEXT.md` gives `requires` and `requiredIf`, and no file of the
  validator has a `.when` call. The fix proposed:

  ```md
  - **If there is a replacement:** also make the old variable's schema reject it when set *without* the new
    one, with a companion rule as the tool's `CONTEXT.md` says. This forces operators onto the new name while
    still accepting both. (This is the `NEXT_PUBLIC_RE_CAPTCHA_*` pattern from #2384.) Add a spec case for
    both paths.
  ```

  A run would then write another rule than the one today's text names, so the fix was not made without a
  ruling. The recommendation is to make it. The reference stays a file name until the pin moves: see
  [For the move of the pin](#for-the-move-of-the-pin).

  **Agreed by the developer**, in the same reply. The fix is made as proposed.
