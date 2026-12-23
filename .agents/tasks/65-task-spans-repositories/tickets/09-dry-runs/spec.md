# 09 — Dry runs

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 09 of #65 |
| Blocked by | T03, T04, T06, T08 |

## What to build

The proof that the changed workflow carries a spanning task and leaves a task in one repository alone. A
throwaway task over home and `app-sdk` goes through `to-spec`, `to-tickets` and
`implement-task --no-finalize`. A throwaway task in one repository goes through the same three, once with
this branch's skills and once with the skills on home's remote main branch, and the two runs are compared.
Every defect the runs show is fixed here.

## Acceptance criteria

- [x] The spanning dry run ends with a spec that has the table, the branch of FR 8 in both repositories, at
  least one ticket in each, and every progress box checked.
- [x] The ticket outside the lead shows the two commits of FR 4, and `implement-task` accepted it on that
  state.
- [x] The dry run in one repository writes the same files, stops at the same points and gives the same report
  with both sets of skills (FR 21).
- [x] Every difference and every defect is fixed in the skills or the documents. One that goes against the
  spec is handed to the developer as a spec deviation.
- [x] Nothing reached GitHub: no push, no pull request and no issue.
- [x] The throwaway worktrees, branches and task folders are gone from home and from `app-sdk`.
- [x] `notes.md` in this folder says what was run, what differed and what was fixed. It says that the landing
  with its pause was not run and that the first real spanning task is its first run.
- [x] The checks of `project-home.md` that a fix touches pass.

## Details

- Each skill stops before its first push. `to-spec` ends at its commit and opens no draft pull request.
- The throwaway tasks use an invented issue number, and no issue is created. Their tickets are one-line
  changes with no human touchpoint.
- Run each dry run in its own task worktree made with `scripts/task-worktree.sh`, so that this ticket's tree
  keeps its branch. A worktree cut from this branch's commit has the new skills, and one cut from home's
  remote main branch has today's.
- `implement-task` needs the Agent tool and `SendMessage`. A run that has neither cannot do this ticket and
  reports that.

## Leaf worklist

- [x] 1 `[agent]` Run the spanning dry run over home and `app-sdk`
- [x] 2 `[agent]` Run the dry run in one repository with both sets of skills and compare them
- [x] 3 `[agent]` Fix what the two runs showed
- [x] 4 `[agent]` Write `notes.md` and remove everything the dry runs made
