# 09 — Dry runs: notes

Three dry runs of `to-spec`, `to-tickets` and `implement-task --no-finalize`, each on a throwaway task with an
invented issue number. Nothing reached GitHub: `git ls-remote` shows no branch of a dry run on the remote of
home or of `app-sdk`, and every agent reported that it made no `gh` call.

**The landing with its pause was not run.** `finalize-task`, `land-in-order.md` and the pull-request modes of
`create-pr` are untested by these runs. The first real spanning task is their first run.

## What was run

| Run | Worktree | Skills | Task | Result |
| --- | --- | --- | --- | --- |
| Spanning | `dry-run-spanning` | this branch, at `d6c7193` | home issue 9101, over home and `app-sdk` | spec with the table, both branches, two tickets, both boxes checked |
| One repository, new | `dry-run-single-new` | this branch, at `d6c7193` | `app-sdk` issue 9102 | spec with no table, two tickets, both boxes checked |
| One repository, old | `app-sdk-dry-run-old` | home's remote main, at `edf4ef6` | `app-sdk` issue 9103 | the same |

How each run was driven:

- **A fresh sub-agent ran each of `to-spec` and `to-tickets`**, from the skill file in the run's worktree. It
  reported every stop, and this session answered as the developer.
- **This session was the `implement-task` orchestrator**, and spawned one worker per ticket with the brief the
  skill of that worktree prescribes.
- **Each agent listed what it found unclear or wrong** in the skills and the documents. "What was fixed" and
  "What was left" below come from those lists.

### The spanning run

- **`to-spec`** stopped once, at the content gate. The spec has the `Task repositories` table: `app-sdk` first
  on `frontend-home-issue-9101`, then `frontend-home` on `issue-9101`. It cut both branches and committed the
  spec in home.
- **`to-tickets`** stopped once, at the quiz. Ticket 01 is in `app-sdk`, ticket 02 in home, and each names its
  repository in a `Repository` row.
- **Ticket 01, outside the lead,** ended on two commits: the work in `app-sdk`, then a commit in home that
  ticks the boxes. The orchestrator accepted it on that state: one new commit in each repository, the lead's
  made after the work commit, the box checked, both trees clean.
- **Ticket 02, in the lead,** ended on one commit. The worker ran home's five lint commands, all green.
- **The discard** removed home's `issue-9101` and the left-behind `dry-run-spanning` branch, as FR 26 says.

### The comparison in one repository

The two runs wrote the same files, stopped at the same points and gave reports of the same shape:

- **Files**: `spec.md` and `questions.md`, then `progress.md` and two ticket files. Neither spec has a
  `Task repositories` table, and no ticket has a `Repository` row.
- **Stops**: the content gate of `to-spec`, and the quiz of `to-tickets`. Both runs proposed two tickets with
  `02` blocked by `T01`, and both asked the same question about blank lines.
- **Commits**: the spec, then one commit per ticket. In both runs the first ticket's commit carried
  `progress.md` and both ticket files, which `to-tickets` leaves uncommitted.
- **Reports**: the same `STATUS: done` reports and the same `Local part: none` line.

What differed, and why:

- **The branch cut.** The old `to-spec` ran `git switch -c issue-9103 main` with no fetch. The new one fetched
  and ran `git switch --no-track -c issue-9102 origin/main`. FR 8 and FR 9 ask for this.
- **The worktree.** The old one held `app-sdk` alone, on a branch `dry-run-old`, as main's hook makes it. The
  new one held every child, detached. FR 22 asks for this.
- **A stop on a frozen child, in the old run only.** It comes from a commit main gained after this branch was
  cut, which changes none of the task skills and none of the task documents: see "For the rebase" below. FR 21
  compares with the workflow before this change, and there the stop does not exist.

## What was fixed

Each fix is a sentence or two in the file named.

| What a run showed | Fix |
| --- | --- |
| Finding the task was circular: `structure.md` read "the branch of the active child", and the active child is defined by the task. Three agents reported it. | `structure.md`, "Find the task from a branch": read home's branch, then each child's. |
| Home's instructions gave the lead as the active child, then said a task home leads has none. | `AGENTS.md`: a case that gives home gives no active child. |
| `to-spec` writes its files before any branch exists, against "cut a branch before the first change in a detached child". | `to-spec` Step 1 says the files are written first and move onto the branch. |
| `to-spec` recorded the branch in the header after the gate had confirmed the header. | Step 1 names the `Feature branch` row. Step 2 no longer records it. |
| `to-spec` did not say whose local files a spanning task reads. | "Read first": the lead's alone. |
| "Cut the branches" forks on whether a branch exists and gave no command for it. | `structure.md` step 4 has the command. |
| The spec's land order looked like a `Blocked by` edge to draft. | `to-tickets` Step 3: the land order is no edge. |
| The lead commit of a ticket outside the lead listed what it carries, and the files `to-tickets` left uncommitted were not in the list. | `implement-ticket` Step 6: the first commit in the lead carries them. |
| A worker cannot run a command "from the root": its Bash call starts at the session's directory. Four of the six workers reported it. | `worker-brief.md` names `git -C <root>` and `pnpm --dir <root>`. |
| `worker-brief.md` told the worker to skip a step of the skill that the skill does not have. | It names the listing of `project.md`. |
| `project-home.md` did not say that home has no `SKILL-local.md`. | One sentence there. |

No fix goes against the spec, so there is no spec deviation.

## What was left

These are in main's skills too, and the old run reported most of them. They are outside this task's spec:

- **A child with no `.agents/rules/`**, as `app-sdk`. `implement-ticket` Step 4 names two rule files and says
  nothing for a child without them. Every worker in `app-sdk` picked its checks from the scripts of
  `package.json`.
- **"The repo's `Co-Authored-By` trailer"** is defined nowhere. Every worker used the harness attribution.
- **`to-spec`**: where the slug comes from, the commit subject, whether the PM row is dropped or filled from
  `TEAM.md`, and the shape of `questions.md` with no question.
- **`to-tickets`**: where an answer to a spec gap is noted, and whether a template's comments stay.
- **The local part line** does not say what counts as skipped for `to-spec` and `to-tickets`.
- **`./reference/…` in `AGENTS.md`** resolves from `.agents/` and not from the home root.
- **Typos** in `questions-template.md` and `TEAM.md`.

## For the rebase

Home's remote main gained `edf4ef6`, "Give each child a category and let a child be frozen (#73)", after this
branch was cut. This branch does not hold it.

- **`app-sdk` is frozen on main.** Main's `AGENTS.md` stops a task that needs a spec in a frozen child, and the
  old `to-spec` stopped there before writing anything. This session, as the developer of the dry run, had the
  mark removed in the throwaway worktree, uncommitted, and the run went on.
- **The rule and a spanning task do not fit yet.** Main gives the reason "the spec would add the task folder".
  A frozen child that is a task repository and not the lead gets no task folder. The rule needs a ruling for
  that case when this branch takes main.

## Limits of the dry runs

- **Home's remote main stood in.** A spanning task with home in it cuts home's branch from `origin/main`, which
  does not hold these skills yet. The spanning run cut home's branch from `d6c7193` in its place.
- **One session entered each worktree in turn.** The harness refuses a git command in another worktree, so
  this session used `EnterWorktree` with the path of each dry-run worktree. Sub-agents started there still
  had the home instructions of this ticket's tree loaded, and each brief told them to follow the worktree's own.
- **The worktree hook was not run.** The worktrees were made with `scripts/task-worktree.sh`, with the specs
  the hook would pass. The hook tests cover the hook.

## What the dry runs made, and its removal

`scripts/task-worktree.sh discard` removed the three worktrees and the branches they were on: home's
`issue-9101`, `dry-run-spanning`, `dry-run-single-new` and `app-sdk-dry-run-old`, and `app-sdk`'s
`frontend-home-issue-9101`, `issue-9102` and `issue-9103`. `app-sdk`'s `dry-run-old` was left behind by the old
layout and was deleted by hand. `git worktree list` and `git branch` in home and in `app-sdk` show none of them.
