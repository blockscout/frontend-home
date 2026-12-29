# Home repo for the Blockscout frontend repositories

Agent sessions for the Blockscout frontend repositories start here, in home. `children.txt` lists the children.
The glossary, `./rules/glossary.md`, loads with this file and defines each term that these documents share.

## Work in the active child

In a task worktree each child is detached until work starts in it. A child on a branch is one that
work has started in. At the root, `./scripts/task.sh resolve` prints the task those branches name: its lead and
its task repositories, home among them when it is one.

The first case that fits decides the active child. A case that gives home gives no active child, and the
paragraph on home's own files below applies:

- **During a ticket** → the ticket's repository.
- **In a task, outside a ticket** → the task's lead.
- **With no task and one child on a branch** → that child.
- **Otherwise** → infer it from the request: a path, a pull request, an issue, a repository named. If the
  request does not settle it, ask.

A root-relative path in a skill, a rule or a request names a file in the active child. A skill's glossary
path resolves to `<child>/.agents/GLOSSARY.md`. A path meant for home itself says so. Run `git`, `gh` and
package-manager commands from the active child's directory.

"The branch" in a skill is the active child's branch.

**Cut a branch before the first change in a detached child.** For a task, the task skills
[cut it](./reference/tasks/branches.md#cut-the-branches). For work with no issue, cut a branch named after the
worktree's directory, from the commit the child is at.

In a task worktree, keep each Bash call plain: one command, no loop, script or heredoc. The harness refuses a
command it cannot verify stays inside the worktree. Write and change files with the Write and Edit tools.

Work on home's own files has no active child. That covers a ticket in home, and a task home leads outside a
ticket. There a rule's paths, such as where a new record or `CONTEXT.md` is listed, name home's files, and
commands run at the home root. A task with home among its repositories goes through the task workflow too.
Before its work in home, read `./reference/tasks/project-home.md`.

The active child sets the default, not a boundary. When a skill names another child or a folder outside
home, as `resolve-config-request` does with the `frontend-configs` checkout, use it as named.

Before the first change in a child, read a file inside it. That loads the child's own instructions, and its
rules load for the files they match.

A skill that is a symlink in `.agents/skills/` is a child's skill: see
[Child skills](./README.md#child-skills) before editing one.

## A child's category

Each child's line in `children.txt` gives its category. Home itself is `tooling`. At the home root,
`scripts/children.sh --category <category>` prints the children of one.

## A frozen child

At the home root, `scripts/children.sh --frozen` prints the frozen children. Before the first change in a
child, check whether it is one. In a frozen child:

- **The pin of home stays at its commit.** Leave `pnpm home:bump` alone. The child takes no new tool, config
  or gate from home.
- **The agent setup stays as it is**: its skills, its rules, its local parts and its `.agents/tasks/` folder,
  absent ones included. `add-child` only reports there.
- **Its own work goes on**: a bug fix, a bump of its own dependencies, a release, a new issue.
- **A task that needs a spec stops when the child is its lead.** The spec would add the task folder. Ask the
  developer whether to remove `frozen` from the child's line first.
- **A task led by another repository goes on.** The child is then one of its task repositories and holds no
  file of the task.

## Per-directory context

Before a change under one of these, read its `CONTEXT.md`. A line adds any other time to read it.

- `tools/doc-links/` — the doc-link checker.
- `tools/code-complexity/` — the Cognitive Complexity and CRAP gate. Also when the gate fails, and before a
  child's config for it changes.
- `tools/mutation-testing/` — the mutation-testing gate for unit-test assertion strength. Also when the gate
  fails, and before a child's config for it changes.
- `tools/CONTEXT.md` — the two gates as home runs them on its own tools.
- `tools/home-bump/` — the command that moves a child's pin of home. Also before a pin moves.
- `configs/cspell/` — the cspell base config the children import. Also before a word goes in a word list.

## Architecture decision records (ADRs)

Read a record before changing what it decided. See `./rules/adr.md` when proposing or adding a new record.

- `adr/0001-home-repo-over-submodule.md` — why the shared agent setup is a home repo and not a submodule in
  each child, and the costs accepted for phase 1.
- `adr/0002-one-home-package-for-every-tool.md` — why every command and library export ships in the one
  `frontend-home` package, who supplies a runtime dependency, and the build budget.
- `adr/0003-type-fest-over-a-home-types-export.md` — why the shared generic type utilities come from
  `type-fest` and home exports no types.
- `adr/0004-honk-orchestrator-starts-inside-the-child.md` — why Honk's orchestrator is the one session that
  starts inside a child, and why `honk-start` is not linked into home.
- `adr/0005-layer-shaped-ticket-leaves.md` — why a task's tickets cut vertically while the leaves inside them run
  along layers.
- `adr/0006-one-lead-for-a-spanning-task.md` — why a task that spans repositories has one lead, and its other
  branches carry the lead's name.

## Reference documents

A child's file names a document of `./reference/` by name, as "home's `honk.md`": open `./reference/honk.md`.

## Task workflow

Before the first step of a task, read `./reference/tasks/README.md`. For a frozen child, read
[A frozen child](#a-frozen-child) first. Before deciding whether a step is an agent's or the developer's, read
`./reference/delegation.md`.

## Slack: messages, people and channels

Text that will be read on Slack, whether you send it, draft it or return it for another agent
to post: read `./reference/slack-message.md` first. Slack IDs come from `./reference/TEAM.md`. Draft and get
approval before sending anything, unless the skill you are running names an explicit exception.

## Editing this instruction set

Before changing anything under `.agents/`, read `./README.md`.
