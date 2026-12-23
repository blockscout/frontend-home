---
name: create-pr
description: >-
  Create or finalize a pull request — three modes: placeholder draft PR at spec time, finalize a draft
  into ready-for-review, or a regular PR right away for work done outside the task workflow.
---
# Create PR

The PR is opened in **this repository**: the active child, or home for work on home's own files. A skill that
hands off here says which repository that is. Invoked by hand, it is the active child that home's instructions
give. Run every `git` and `gh` command of this skill in this repository's checkout: `<root>/<child>` for a
child, the home root for home.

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

## Find the issue from the branch

The branch of this repository (`git branch --show-current` in its checkout) gives the issue and the **lead**,
the repository of the issue. Match the whole name:

| Branch | The issue | The lead |
|---|---|---|
| `issue-<number>` | `#<number>` of this repository | this repository |
| `<lead>-issue-<number>` | `#<number>` of the lead | the repository `<lead>` names |
| any other name | none | none |

`<lead>` is `frontend-home` or a child's name in home's `children.txt`. A name with any other prefix names no
issue. "Find the task from a branch" in [`structure.md`](../../reference/tasks/structure.md) gives the lead's
checkout and the task folder in it. The task has a spec when that folder holds a `spec.md`.

**Fetch the issue from the lead**: `gh issue view <number> --repo <owner>/<repository>`, with the lead's
`<owner>/<repository>` from the `origin` URL of its checkout. Where the local part fetches the issue the branch
names, it is this issue, fetched with the same `--repo`.

On a `<lead>-issue-<number>` branch, `#<number>` belongs to the lead. Fetch it and write it only with the
lead's `<owner>/<repository>`, never as an issue of this repository.

## Pick the mode

Check the branch's open PR (`gh pr list --head <BRANCH> --state open`), then:

- **A. Draft placeholder** — no PR exists and the work is *not done yet*: the branch holds a freshly
  written spec from the task workflow (typically invoked from the `to-spec` skill, or the branch's only
  changes are under `.agents/tasks/`). The PR is a placeholder for work to come. Only the lead gets one.
- **B. Finalize draft** — a **draft** PR already exists for the branch and the work is done: reached via the
  `finalize-task` handoff (which has just pruned the task folder down to `spec.md`), or the user asks to
  make it ready for review.
- **C. Regular PR** — no PR exists and the work is already done: a task executed without the spec
  workflow, or a `<lead>-issue-<number>` branch, whose PR opens ready for review once its work is done.
- A non-draft PR already exists → don't create or update anything; write the description content as a
  summary for the user (per [Write the description](#write-the-description-modes-b-and-c)), tell them the
  PR is already open, and link to it.

If the signals conflict or are ambiguous, ask the user which mode they mean.

## The issue line (all modes)

The body starts with one line naming the issue. The line either closes the issue or says that the PR is part
of it. A branch that names no issue gets no line.

| Task | Closes | Part of |
|---|---|---|
| In one repository | `Resolves #<number>` | never |
| Spanning | `Resolves <owner>/<repository>#<number>` | `Part of <owner>/<repository>#<number>` |

`<owner>/<repository>` is the lead's, in the lead's own PR too. The first case that fits decides the line:

1. **The spec has the `Task repositories` table** → the task is spanning. The PR of the table's last row
   closes the issue. Every other PR, the lead's included, is part of it.
2. **The spec has no table** → the task is in one repository, and the PR closes the issue. A
   `<lead>-issue-<number>` branch contradicts such a spec: stop and report the branch and the spec.
3. **No spec, and the caller gives the closing fact** → the task is spanning, and the PR closes the issue or
   is part of it as the caller says.
4. **No spec and no closing fact** → on an `issue-<number>` branch the task is in one repository, and the PR
   closes the issue. On a `<lead>-issue-<number>` branch, ask the user whether this PR closes the issue.

## PR title (all modes)

The title must stand on its own — a reader who has never heard of the parent task should understand what
the PR does from the title alone:

- Describe the change in plain language, scoped **accurately** — with a spec, derive it from the spec's
  **Context & goal**, not from a breakdown shorthand; with none, from the change itself.
- **No** issue numbers, "step N", or internal codenames/jargon (`lever 3`) in the title — those are
  abstract to an outside reader. The parent-task relationship lives in the **description** (the issue line +
  the spec link).

## Mode A — Draft placeholder (spec time)

Nothing is implemented at this stage, so the description is a placeholder pointing at the plan. Do not
describe changes or write checklists, and skip the child's template: it describes finished work.

1. **Prepare the branch** — commit `spec.md` and `questions.md` if needed, with the user's approval.
   Reached from `to-spec`, they are already committed and its content confirmation covers this. Push
   with `-u`.
2. **Compose the placeholder body**:
   - [The issue line](#the-issue-line-all-modes).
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
   `issue-<number>` when it came from an issue of this repository, otherwise a kebab-case slug naming the
   change.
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
- **The issue.** When the branch names one, fetch it as
  [Find the issue from the branch](#find-the-issue-from-the-branch) says, and start the description with
  [the issue line](#the-issue-line-all-modes).
- **The spec, on a `<lead>-issue-<number>` branch whose task has one.** Link it in the lead:
  `https://github.com/<owner>/<repository>/blob/<ref>/.agents/tasks/<dir>/spec.md`. `<ref>` is the lead's
  `issue-<number>` branch. Once the lead's PR is merged
  (`gh pr view issue-<number> --repo <owner>/<repository> --json state`), it is the lead's main branch.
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
