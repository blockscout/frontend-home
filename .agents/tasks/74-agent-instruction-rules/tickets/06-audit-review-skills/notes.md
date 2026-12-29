# Notes — 06

The audit of the four review skills against `.agents/rules/agent-docs.md`: `review-changes`, `review-loop`,
`resolve-review` and `create-pr`, with every supporting file and the three files under
`review-loop/reviewers/`. Each breach is listed under the statement it broke, with its fix.

## Breaches found and fixed

### One file owns each fact

| File | The restatement | Fix |
| --- | --- | --- |
| `review-changes/SKILL.md`, "The child" | That home has no local part, which `.agents/README.md` owns. Where the commands of home's checks are, which step 1 of the same file says | A link to the README. The second copy is cut |
| `review-changes/SKILL.md`, step 2, and `create-pr/SKILL.md`, "Write the description" | Which work has no spec, which `tasks/README.md` owns | Cut. In `review-changes`, step 1 links the section |
| `review-changes/SKILL.md`, step 5, and `create-pr/SKILL.md`, "Finish" | The local part line: where it is printed and what it names, with examples. `project.md` owns it | A link to the section |
| `review-changes/axes.md`, the opening | The list of what each axis is given, which step 2 of `SKILL.md` owns. The rules on the child's directory and on any other child, which "The child" owns | "What the reviewer gave you with this brief", and a link to "The child" |
| `review-changes/prose-smells.md`, the opening | The paths of the instruction surface, which the table of the Standards axis owns. The count of the code smells | A link to the Standards axis. The count is cut |
| `review-changes/gh-commands.md`, the opening | Why a command runs in the child's directory, which "The child" owns | A link to the section |
| `review-changes/gh-commands.md`, the payload | The format of a finding's comment and the parts of the summary, which `output-pr.md` owns | `<the finding's comment>` and `<the summary>` |
| `review-changes/gh-commands.md`, "Gather" | That this workflow's review may be rejected and how a bot is caught, which the verdict table of `resolve-review` owns | Cut. A link to the table |
| `review-changes/gh-commands.md`, "Gather", and `resolve-review/SKILL.md`, step 2 | The title format of a finding with no diff anchor, and that it has no thread. `output-pr.md` owns both | A link to "Findings with no diff anchor" |
| `review-changes/gh-commands.md`, the closing notes | Which threads stay unresolved. `output-pr.md` owns the reviewer's side and step 7 of `resolve-review` the other | Cut |
| `review-changes/output-md.md` | What the guard against a second reviewer does, which `SKILL.md` owns | A link to the guard |
| `review-changes/output-md.md` | That `finalize-task` prunes a review file and only `spec.md` survives, which `concepts.md` owns | A link to the section |
| `review-changes/output-md.md` | Why `md` mode records no `needs-human`, which step 4 of `SKILL.md` owns | A link to the step |
| `review-changes/output-pr.md`, "Before posting a `first` round" | What the guard does | A link to the guard |
| `review-loop/SKILL.md`, "Inputs" | That every command runs in the child's directory | Cut. The paragraph links "The child" |
| `review-loop/SKILL.md`, round step 1 | The reviewer's command, when `--round follow-up` is passed, the background run and the three results of a run. `reviewers/_shared.md` owns each | Cut. A link to "Deciding the run" |
| `review-loop/SKILL.md`, round step 2 | The command that lists the PR's reviews, which `gh-commands.md` owns | A link to "Gather". The reason for `--paginate` stays |
| `review-loop/SKILL.md`, step 3 | What the `needs-human` block holds, which `resolve-review` owns | Cut. A link to the section |
| `review-loop/ci-fixes.md`, the opening | Which agent gets the brief and what it is given, which step 4 of `SKILL.md` owns. The rules on the child's directory | Cut. A link to "The child" |
| `review-loop/ci-fixes.md`, step 2 | Two sentences quoted from `tools/mutation-testing/CONTEXT.md` and `tools/code-complexity/CONTEXT.md` | Cut. The sentence that sends to the gates' own docs stays |
| `review-loop/ci-fixes.md`, step 4, and `resolve-review/SKILL.md`, step 6 | How a commit is written: a plain subject, the `Co-Authored-By` trailer, no `#issue` reference | A link to "A commit on a task branch" in `branches.md`. Both files named all three parts already, so no run changes |
| `review-loop/reviewers/_shared.md` | "Edit nothing in the child's tree" while the reviewer runs. Round step 1 of `SKILL.md` owns it, with the reason | Cut |
| `review-loop/reviewers/_shared.md` | That `release` uses the same flag: a fact about a child's skill | Cut |
| `resolve-review/SKILL.md`, "Inputs" | Which review file each `--scope` gives, which `output-md.md` owns | A link to "Where the file goes" |
| `create-pr/SKILL.md`, "Read the local part first" | That home has no local part | A link to the README |
| `create-pr/SKILL.md`, "Find the issue from the branch" | What `task.sh resolve` prints, which `branches.md` owns | "Take … from its output" |

### A defined term is used bare

| File | The words that explained the term | Fix |
| --- | --- | --- |
| `review-changes/SKILL.md`, "The child" | "the child is the directory `<child>/` inside it" | Cut |
| `review-changes/SKILL.md`, step 1 | "which hold what the child adds to the files of this skill and to the delegation boundary", for the local parts | "The local parts of this skill's files and of the delegation boundary" |
| `review-changes/axes.md` | A paragraph that defined "local file" and gave its path | Cut. The term links to its section of the README |
| `create-pr/SKILL.md`, the opening | "the active child that home's instructions give" | Cut. The sentence before it names the active child |

### One thing has one name

| File | The second name | Fix |
| --- | --- | --- |
| `review-changes/SKILL.md`, `axes.md`, `prose-smells.md` | "local file" for a local part, twelve times | "local part" |
| `review-changes/axes.md`, six times | "the orchestrator", for the session that runs the review. The glossary gives that word to `implement-task` | "the reviewer", the word of the other review files |
| `review-loop/SKILL.md`, the opening | "the orchestrator", for the session that runs the loop | "the loop", the word of the rest of the file |
| `review-changes/SKILL.md`, `output-pr.md` | "the operator" | "the developer" |
| `review-changes/output-pr.md` | "the coder", for the one who cites an id back | "`resolve-review`" |
| `create-pr/SKILL.md` | "the user", eleven times | "the developer" |

### A pointer says when to open the target

| File | The pointer | Fix |
| --- | --- | --- |
| `review-changes/SKILL.md`, step 1 | "see Not every task needs a spec", with no condition | The link is in the sentence that needs it |
| `review-changes/SKILL.md`, step 2 | `axes.md`: "its own brief, the finding shape and the per-finding cap all live there" | "`axes.md` as its brief" |
| `review-changes/prose-smells.md` | "`axes.md` says where local files are" | Cut |
| `review-changes/gh-commands.md` | "the finding format, the summary shape and the footer are `output-pr.md`" | "Write the summary and each comment as `output-pr.md` says" |
| `review-changes/output-pr.md`, the opening | "Commands and the all-or-nothing 422 hazard: `gh-commands.md`" | "Before posting, read `gh-commands.md`" |
| `review-changes/output-pr.md`, `resolve-review/SKILL.md` | "why, in `gh-commands.md`" | "For why, read Gather", as a link |
| `review-loop/SKILL.md`, "Inputs" | `review-changes/SKILL.md` "has the probe that deduces it and the rules" | "Settle the child as The child says" |
| `review-loop/SKILL.md`, "Inputs" | What a reviewer file holds and what `_shared.md` holds, each as a list | The two lists are cut. Step 1 says when both are read |

### A section of another file is referenced by an anchor link

| File | The reference | Fix |
| --- | --- | --- |
| `review-changes/SKILL.md`, "The child" | "The active child, as home's `.agents/AGENTS.md` gives it" | A link to the section |
| `review-changes/SKILL.md`, step 1 | "`../resolve-review/SKILL.md` step 6" | A link to its "Gate 2" |
| `review-changes/SKILL.md`, step 4 | "`resolve-review`'s Gate 1" | A link |
| `review-changes/SKILL.md`, "Out of bounds" | `code-quality.md`, for its section on comments | A link to "Comments". The restatement beside it took a ruling, below |
| `review-changes/axes.md` | "`SKILL.md` step 2". The "What a good test is" section of `tests-unit.md`. "The Out of bounds list in `SKILL.md`" | The first is cut with the caller. Two links |
| `review-changes/output-md.md` | "step 1 of `SKILL.md`". "`SKILL.md`'s guard". "the outcome `SKILL.md` defines" | Three links |
| `review-changes/output-pr.md` | "the two outcomes `SKILL.md` defines". `gh-commands.md`, for the reading of the threads | Links |
| `review-loop/SKILL.md`, "Inputs" | `review-changes/SKILL.md`, "`--as` and concurrent reviewers" | A link |
| `review-loop/SKILL.md`, steps 1 and 2 | "the discovery commands in `gh-commands.md`". "in the shape `output-pr.md` gives" | Links to "Repo & PR discovery" and to "The summary" |
| `review-loop/SKILL.md`, step 3, and `ci-fixes.md`, "Returning" | `resolve-review/SKILL.md` → "Returning on `needs-human`" | Links |
| `review-loop/reviewers/_shared.md` | "the `reviews` endpoint in `gh-commands.md`" | A link to "Gather" |
| `review-loop/reviewers/claude-code.md`, `cursor.md` | "poll it as `_shared.md` says" | A link to "Background run and polling" |
| `resolve-review/SKILL.md`, steps 1 and 2 | `gh-commands.md`, for the discovery commands and for the gathering | Links to the two sections |
| `resolve-review/SKILL.md`, "Inputs" | "the way the reviewer's Spec axis does" | A link to the axis |
| `create-pr/SKILL.md`, Mode A | "PR title" above, a quoted title of its own file | An in-page link |

### A document that others call does not name its callers

| File | The callers | Fix |
| --- | --- | --- |
| `review-loop/SKILL.md`, the opening | "`finalize-task` hands off here … `create-pr` never offers it" | Cut |
| `resolve-review/SKILL.md`, the opening | Where the task workflow runs it, and that `review-loop` dispatches it per round | Cut |
| `resolve-review/SKILL.md`, the examples, step 6 and "Returning on `needs-human`" | "one round of the review loop". "the `review-loop` skill pushes once per round". "the contract the `review-loop` skill reads" | "the caller" in each |
| `resolve-review/SKILL.md`, "Returning on `needs-human`" | What the caller does with the block: it presents it, collects the answers and sends a `SendMessage`. Step 3 of `review-loop` has each | Cut to "The caller resumes this same run with the developer's answers" |
| `review-changes/gh-commands.md`, the opening | What `review-changes` and `resolve-review` each do with the commands | "The `gh` and GraphQL commands of a review in `pr` mode" |
| `review-changes/axes.md`, `review-loop/ci-fixes.md`, the openings | The step that dispatches the brief | Cut |
| `create-pr/SKILL.md`, "Pick the mode" | "typically invoked from the `to-spec` skill". "reached via the `finalize-task` handoff (which has just pruned the task folder)" | "the caller names this mode". `to-spec` and `finalize-task` each name the mode by a link |
| `create-pr/SKILL.md`, Mode A | "Reached from `to-spec`, they are already committed and its content confirmation covers this" | Cut. The step commits "if needed", and `to-spec` commits before it hands off |

### The other statements

No breach of "a new variant of a workflow extends the file that owns the fact" was found: a line on a spanning
task or on `--child home` is in a file only where that file's own step changes. "A mechanical step is tried as
a check, then a hook, then a script" binds new and changed text, and the audit for it is #75.

## Headings renamed or added

None. Every heading of the four skills is as it was, so no file of home or of a child was searched for a
title.

## The glossary

**Added**, under "Reviews":

- Reviewer. The three review skills and `finalize-task` use it, and `axes.md` now uses it for the session that
  dispatches the axes. It links to the title of `review-changes`.
- Finding. The three review skills, `finalize-task` and `delegation.md` use it. It links to the shape of a
  finding in `axes.md`.
- Outcome. `review-changes` defines it, and `review-loop` and `finalize-task` read it. It links to the step
  that defines it.
- Verdict. `resolve-review` owns it, and `review-loop` and `delegation.md` use it. It links to the verdict
  table.

**Added**, under "The task workflow": closing fact. `create-pr` and `grill-the-task` use it. It links to the
issue line of `create-pr`.

**Kept**: `needs-human` links to "4. Normalize" of `review-changes`, the step that sets it.

The glossary grew from 5,902 bytes to 6,643.

**No entry**:

- "Round" names two things. In `review-changes` it is one run of the reviewer. In `review-loop` it is that run
  with the resolver, the CI wait and the push, and the file defines it in its opening.
- "Resolver", "reviewer file", "provider" and "promoted nit" are `review-loop`'s own, defined in its file.
  `resolve-review` uses "promoted" for a nit that the caller's brief names so.
- "Tag" and "footer" are written with their literal each time: `--as <tag>`, the `— Reviewed by` footer.
- "Review file" reads as two plain words, and the tree of `structure.md` lists it.
- "Nit", "blocker" and "major" are values of a finding's severity, and `deferred` and `answered` are values of
  a verdict.
- "The instruction surface" is used by two files of `review-changes`, and `axes.md` bounds it.

## For ticket 07, and outside this ticket's files

- **`add-child/agent-setup.md` names "`.agents/skills/review-changes/SKILL.md`, step 1".** The step is
  "1. Pin the ground", and its anchor is `#1-pin-the-ground`.
- **`check-github-cli/SKILL.md` names `create-pr` as a caller.**
- **`finalize-task/SKILL.md`, step 3, says what "cleared and green" is.** The opening of `review-loop` owns
  it. Ticket 05 audited the file.

## Left as they are

- **The command that lists the local parts in `review-changes`, step 1.** It is not the one of `project.md`:
  its second pattern is `delegation-local.md` alone, and the reviewer reads `SKILL-local.md` only and passes
  the rest to its subagents. The sentences on a missing file or section are what "Local parts of a skill in a
  child" of `.agents/README.md` asks a home file to say. The table of sections in `create-pr` is the same case.
- **The three headings of `gh-commands.md` that name a skill**: "Posting a review (review-changes)", "Gather
  (resolve-review)" and "Reply, then resolve (both skills)". Each says whose action the commands are, which
  the rule allows.
- **`` `frontend-home` for home ``, in `review-changes` and `create-pr`.** It turns the value of `--child`
  into the value of `--repository`. `branches.md` gives the name for a branch, not for this option.
- **"One defect, one label" in `SKILL.md`, `smells.md` and `prose-smells.md`.** Each has its own scope: across
  the axes, among the code smells, among the prose smells.
- **The three rules that bind each smell baseline.** The two lists have the same titles and different content.
- **The smells of `prose-smells.md`**, the quoted title "Picking the file" in one of them included.
  Requirement 4 of the spec keeps them unchanged, and the title is of its own file.
- **The status strings that `review-loop` reads from the summary**: `✅ **Cleared**`, `🛑 **Blocked**` and the
  `🙋` count. They are what the loop parses, and the sentence links to "The summary" of `output-pr.md`.
- **"A human" and "a colleague" in the review skills.** They name a source of a comment on a pull request,
  who is not always the developer. "The developer" is the person in the session throughout.
- **The `Tag:` line of each reviewer file, and "Run from the home worktree root" in both.** Each file gives
  its own value and its own provider's reason.
- **"`implement-ticket` checks the box only once the commit exists"** in `output-md.md`. It is the reason
  for the file's own rule on `<NN>`, and it names the skill that owns the action.
- **"Confirm `gh auth status` succeeds"** in `gh-commands.md`, `review-loop` and `resolve-review`. It is each
  skill's own step.
- **`create-pr`'s own commits**, written "with a clear message". The file does not restate the commit
  convention, so it gets no link to it: a link would add the trailer and the ban on `#issue` to a run.
- **`run-reviewer.sh`**, as the ticket says.

## The glossary's text did not arrive in this session

This session was a worker started by `implement-task`, like the one of ticket 05. The always-loaded
instructions arrived at its start, and the text of `.agents/rules/agent-docs.md` arrived with the first read of
a file under `.agents/`. The text of `.agents/rules/glossary.md` did not arrive. The session read the file
because the worker brief now says to.

**Hypothesis**, still not confirmed: a subagent gets no rule that has no `paths`. This is the second worker
to record it, after the one of ticket 05.

## Needs the developer

- **`review-changes/SKILL.md`, "Out of bounds", the entry on comments.** It restates the comment rule of
  `code-quality.md`, and the copy is stale: "`code-quality.md` bans comments outright; its one exception — a
  *why* comment …". The rule has three exceptions today: the why-comment, the header comment and the source
  pointer. That breaks "one file owns each fact". The fix proposed:

  ```md
  - **Any "add a comment here" suggestion.** A comment that [Comments](../../rules/code-quality.md#comments)
    allows is the author's call, never a reviewer's request. A comment the diff *adds* that the section does
    not allow is the opposite: a citable rule breach.
  ```

  A review would then decide differently in one case: a header comment or a source pointer that the diff adds
  is a rule breach under today's text, and is none under the fix. So the fix was not made without a ruling.
  The recommendation is to make it: a review cannot cite a rule for a comment that the rule allows.

  **Agreed by the developer.** The fix is made as proposed.

- **`review-changes/axes.md` and `review-loop/ci-fixes.md`, the terms a subagent has no definition for.** No
  statement of the rule is broken: each brief uses its terms bare, as the rule asks, and after this ticket
  `axes.md` no longer defines a local part itself. A subagent that gets no glossary (above) reads "child",
  "local part", "reviewer", "spanning task" and "task repository" with no definition. The fix proposed: the
  line of the worker brief at the top of both files, "Read `glossary.md` first, when its text is not in your
  context", with the file as a link. The two subagents with no brief file get the same sentence in the
  step that dispatches them: the arbitration agent in step 3 of `review-changes`, and the resolver in step 3
  of `review-loop`. Each subagent would then take one more step, so the fix was not made without a ruling.
  The recommendation is to make it, as on ticket 05.

  **Agreed by the developer.** The line is in `axes.md` and in `ci-fixes.md`, after the opening paragraph of
  each, and the sentence is in the two dispatch steps. The hypothesis is still not confirmed.
