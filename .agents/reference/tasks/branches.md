# Task branches

A task has one branch in each task repository, named after the issue:

| Repository | Branch | Example |
| --- | --- | --- |
| The lead | `issue-<number>` | `issue-3219` |
| Any other task repository | `<lead>-issue-<number>` | `frontend-issue-3219` |

`<lead>` is the lead's repository name: the child's name in home's `children.txt`, or `frontend-home` for home.
A branch of any other name names no task.

Home's `scripts/task.sh` reads these names and makes them. Run it at the session's root. For an option, a printed
line or a refusal that this file does not name, read its header.

## Find the task

```bash
./scripts/task.sh resolve
```

It prints the lead, the issue, the task folder, the spec, and whether the task is spanning. Then it prints one
`repository:` line per task repository, in the land order: its place in that order, its name, its branch, its
state, its `<owner>/<name>` on GitHub and its checkout. A task in one repository has one such line. The place
is `-` when the spec has no `Task repositories` table. Take each of these from the output wherever a task skill
names it.

- **`--ticket <NN>`** adds the ticket's repository and its checkout.
- **Exit status 2** → no branch names a task.
- **Several tasks named** → run it again with `--repository <name>`, for the repository the request is about.
- **A state other than `ok`** → that repository is off its branch. A skill that works there stops and reports
  the line.

## Cut the branches

```bash
./scripts/task.sh cut <lead>#<number> [<repository>...]
```

It puts every task repository on its branch: each row of the spec's `Task repositories` table, or the lead
alone, then each repository given. For a task with no spec, give every repository the work is in beyond the
lead.

When it refuses, nothing is cut. Report what it printed and stop: the developer decides what an existing
branch is.

## A commit on a task branch

A commit that a task skill makes on a task branch has a plain descriptive subject, the repository's
`Co-Authored-By` trailer and no `#issue` reference. The pull request's `Resolves #N` already links the issue,
and a commit that names it spams the issue's timeline.
