---
name: create-pr
description: >-
  Create or finalize a pull request — three modes: placeholder draft PR at spec time, finalize a draft
  into ready-for-review, or a regular PR right away for work done outside the task workflow.
---
# Create PR

The PR is opened in the active child's repository. Work on home's own files has no active child: the PR
is then home's, and the commands run at the home root.

## Prerequisites: GitHub CLI

This workflow uses `gh` to check for existing PRs, fetch issue details, and create the PR. **Follow the
`check-github-cli` skill** first.

## Read the local part first

A child's labels, its PR check, its description template and its closing steps are in the child's
`.agents/skills/create-pr/SKILL-local.md`, the local part of this file. Read it once, before picking the
mode, when the child has one. Each step below names the section it takes from the local part.

| Section | Gives | Without it |
|---|---|---|
| `## Labels` | the labels to apply, per mode | no label is applied |
| `## Check` | the command that checks the finished PR | no check is run |
| `## Description template` | the body's template and what its sections hold | the body is free-form |
| `## After the PR is created` | the steps that follow, per mode | nothing follows |

A missing section skips only its own step. A child with no local part has none of the sections, and home
has no local part. The run goes on either way, and the [report](#finish-all-modes) says what was skipped.

## Pick the mode

Check the current branch (`git branch --show-current`) and its open PR
(`gh pr list --head <BRANCH> --state open`), then:

- **A. Draft placeholder** — no PR exists and the work is *not done yet*: the branch holds a freshly
  written spec from the task workflow (typically invoked from the `to-spec` skill, or the branch's only
  changes are under `.agents/tasks/`). The PR is a placeholder for work to come.
- **B. Finalize draft** — a **draft** PR already exists for the branch and the work is done: reached via the
  `finalize-task` handoff (which has just pruned the task folder down to `spec.md`), or the user asks to
  make it ready for review.
- **C. Regular PR** — no PR exists and the work is already done (a task executed without the spec
  workflow). This is the classic flow.
- A non-draft PR already exists → don't create or update anything; write the description content as a
  summary for the user (per [Write the description](#write-the-description-modes-b-and-c)), tell them the
  PR is already open, and link to it.

If the signals conflict or are ambiguous, ask the user which mode they mean.

## PR title (all modes)

The title must stand on its own — a reader who has never heard of the parent task should understand what
the PR does from the title alone:

- Describe the change in plain language, scoped **accurately** — with a spec, derive it from the spec's
  **Context & goal**, not from a breakdown shorthand; with none, from the change itself.
- **No** issue numbers, "step N", or internal codenames/jargon (`lever 3`) in the title — those are
  abstract to an outside reader. The parent-task relationship lives in the **description** (`Resolves #N` +
  the spec link).

## Mode A — Draft placeholder (spec time)

Nothing is implemented at this stage, so the description is a placeholder pointing at the plan. Do not
describe changes or write checklists, and skip the child's template: it describes finished work.

1. **Prepare the branch** — commit `spec.md` and `questions.md` if needed, with the user's approval.
   Reached from `to-spec`, they are already committed and its content confirmation covers this. Push
   with `-u`.
2. **Compose the placeholder body**:
   - `Resolves #<ISSUE_NUMBER>` — the branch is `issue-<number>`, so extract the number from it.
   - One short paragraph: the task's goal, taken from the spec's **Context & goal**.
   - A link to the spec file on this branch: `.agents/tasks/<dir>/spec.md`.
   - When the spec has the `Task repositories` table, the branches of the other task repositories: one line
     per row that is not this repository, as `<owner>/<repository>` and its branch. The `origin` URL of that
     repository's checkout gives the first. Without the table, leave this item out.
   - A note that this is a **spec-first draft**: the branch will receive the task's work ticket by ticket,
     and the final description will be written when the PR is marked ready for review.
3. **Create as draft**: write the body to a temp file with the Write tool, so that shell escaping cannot
   mangle it, then `gh pr create --draft --title "..." --body-file <path>`.
   Title per "PR title" above (not "spec for..."; the PR becomes the task's PR, describing the whole task).
4. **Labels** — see [Labels and check](#labels-and-check).
5. **Finish** — see [Finish](#finish-all-modes).

## Mode B — Finalize a draft into ready-for-review

1. **Prepare the branch** — see [Prepare the branch](#prepare-the-branch-modes-b-and-c).
2. **Rewrite the description** following [Write the description](#write-the-description-modes-b-and-c).
   It replaces the placeholder body wholesale: `gh pr edit <N> --body-file <path>`.
3. **Labels and check** — see [Labels and check](#labels-and-check).
4. **Flip to ready**: `gh pr ready <N>`.
5. **Finish** — see [Finish](#finish-all-modes).

## Mode C — Regular PR (work already done)

1. **Prepare the branch** — see [Prepare the branch](#prepare-the-branch-modes-b-and-c).
2. **Write the description** — see [Write the description](#write-the-description-modes-b-and-c).
3. **Create**: `gh pr create --title "..." --body-file <path>`. Add `--draft` only if the user asked for it.
4. **Labels and check** — see [Labels and check](#labels-and-check).
5. **Finish** — see [Finish](#finish-all-modes).

## Prepare the branch (Modes B and C)

1. **Commit.** In Mode B, ensure everything is committed. In Mode C, commit any outstanding changes, with
   the user's approval and a clear message. When the Mode C work sits on `main`, create the branch first:
   `issue-<number>` when it came from an issue, otherwise a kebab-case slug naming the change.
2. **Compare with `main`**: `git fetch origin main`, then
   `git rev-list --left-right --count origin/main...HEAD`. Merge `main` if the user wants, and resolve
   conflicts before continuing.
3. **Push** what the remote does not have yet, with `-u` when the branch has no upstream.

## Labels and check

- **Labels (all modes).** Apply the labels that `## Labels` of the local part gives for the mode. Without
  the section, apply none.
- **Check (Modes B and C).** Run the command of `## Check` of the local part. It must pass before the PR is
  reported done. Fix what it names rather than reporting the failure. Without the section, run no check.

## Write the description (Modes B and C)

- **Shape.** With `## Description template` in the local part, the body follows the child's template, and
  that section says where each item below goes. Without it the body is free-form: the items below in
  order, with headings only when its length calls for them.
- **Issue number from branch name:** If the branch name matches `issue-\d+`, extract the number, fetch the
  issue (`gh issue view <N>`), and start the description with `Resolves #<ISSUE_NUMBER>`.
- **Summary of changes:** clear and concise, at most two paragraphs; bullet points if needed. Be precise;
  keep it short.
- **The why, whenever there is no spec to hold it.** A diff shows *what* changed; the description is the
  only place the reasoning survives, and most PRs through this skill have no spec behind them — work done
  by hand, and tasks small enough to finish inside their own grilling session. Add the problem the change
  solves and any decision a reader would otherwise have to reverse-engineer, sourced from wherever it
  actually is:
  - **This conversation**, when the work happened here — the decisions and the alternatives ruled out are
    already in context; use them.
  - **The issue**, when the branch names one — its body states the problem the diff only implies.
  - **The diff and the surrounding code**, otherwise. Infer the intent and write it plainly; the user
    corrects it on the open PR. Where the reasoning genuinely cannot be recovered, ask the user for it
    rather than inventing a rationale.
- **Body file.** Write the finished body to a temp file with the Write tool, so that shell escaping
  cannot mangle it. Its path is the `<path>` of `--body-file`.

## Finish (all modes)

1. **Closing steps.** Follow the steps that `## After the PR is created` of the local part gives for the
   mode. Without the section there are none.
2. **Report.** Link the PR. Format every URL in the output as a clickable Markdown link:
   `[Link Text](URL)`. Then print one **local part** line. The line is in the terminal only, never in the
   PR. It names the local part that was read, or says the child has none, and lists what the mode left
   out for want of the file or of a section:

   ```
   Local part: SKILL-local.md
   Local part: none. No labels applied, no check run, free-form description.
   ```
