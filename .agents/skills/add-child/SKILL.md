---
name: add-child
description: Onboard a repository to home as a child, or report what an onboarded child still lacks.
argument-hint: <name> [<url> <category>]
disable-model-invocation: true
---

# Add a child

Take a repository from nothing to a child that home's tools, rules and skills work in.

The run **assesses** first, every time. It reads what the child has and continues from the first section
that is not done. A phased onboarding is this skill run again in a later session. A run on an onboarded
child is a gap report.

You execute. The developer decides which sections apply and every choice the inventory raises.

## Inputs

| Input | Meaning |
|---|---|
| `<name>` | The directory the child is cloned into, as home's `children.txt` names it |
| `<url>` | The repository's SSH URL. Required when `children.txt` does not list `<name>` yet |
| `<category>` | `product` or `tooling`, the child's [category](../../AGENTS.md#a-childs-category). Needed with `<url>`. When it is missing, ask the developer |

## Where it runs

Run in the main clone of home, at the home root. Stop when `git rev-parse --git-dir` prints anything but
`.git`. That is a task worktree, and a child that is not onboarded cannot work in one yet.

A path in this skill is home's unless it says "the child's".

- **Home's files** change on a home branch cut from `main`. Run the commands at the home root.
- **The child's files** change in `<name>/`, on a branch cut from the child's main branch. Run `git`, `gh`
  and `pnpm` from `<name>/`.

## The sections

| # | Section | Applies when | Items and done conditions |
|---|---|---|---|
| 1 | Prerequisites | always | [below](#section-1-prerequisites) |
| 2 | Home side | always | [below](#section-2-home-side) |
| 3 | Inventory | [the list](./inventory.md#1-list) of the inventory leaves a row | `./inventory.md` |
| 4 | The pin | the child takes any tool or config from home | [`tools.md`](./tools.md#section-4-the-pin) |
| 5 | Tools and gates | per tool | [`tools.md`](./tools.md#section-5-tools-and-gates) |
| 6 | Agent setup | agents will work in the child | `./agent-setup.md` |
| 7 | Final check | every section above is done or does not apply | [step 7](#7-run-the-final-check) |

Four constraints fix the order of the pull requests. Everything else may share one.

- **Home and the child are two repositories.** The home side is one pull request and the child's sections
  are another.
- **A home side that needs a child change waits for it.** A child skill named as another child's, or a
  broken path in a child skill, fails home's CI. The child pull request that fixes it runs ahead of the
  home-side pull request.
- **The pin names a commit on home's `main`.** A home change the child needs merges before the child pins
  it.
- **Home's skill links follow the child's main branch.** Home's CI checks them against it. A child pull
  request that adds, renames or removes a skill is followed by a home pull request with the new links.

The pin, the tools and the agent setup fit one child pull request.

## Steps

### 1. Get the child cloned

When `<name>/` exists, skip this step.

Otherwise do the first three items of [the home side](#section-2-home-side) on a new home branch.

**Done when**: `<name>/.git` exists and `pnpm lint:children` passes.

### 2. Assess

1. Say which branch and commit of the child is checked out, and how far it is behind its remote main
   branch: `git -C <name> fetch`, then `git -C <name> rev-list --count HEAD..<remote main>`, with the ref
   from [section 1](#section-1-prerequisites)'s probe. The assessment is of that checkout.
2. Read `./tools.md` and `./agent-setup.md`.
3. Find the onboarding issue as [`issue.md`](./issue.md#find-it) says, and read in it what earlier runs
   decided.
4. Test the done condition of every item of every section. Run the check. An earlier run's "done" in the
   issue is a claim to verify.
5. Print one table: section, item, state. A state is `done`, `missing`, `not applicable` with the reason,
   `blocked` with the blocker, `undecided` for a condition only the developer can answer, or `deferred` with
   its sub-issue, for a section an earlier run deferred.

**Done when**: every item of every section has a state, and each state comes from a check run in this run.
Section 7 is the exception: it stays `missing` until the pull requests merge.

**A frozen child gets the table and nothing else.** When `./scripts/children.sh --frozen` prints a line whose
first field is `<name>`, end the run here with [the report](#8-report), and say that it is a
[frozen child](../../AGENTS.md#a-frozen-child).

### 3. Take the inventory

Take it when the child has no onboarding issue yet and this command prints anything:

```bash
git -C <name> ls-files -- .agents .claude .cursor AGENTS.md CLAUDE.md .cursorrules .mcp.json
```

That includes a child onboarded before this skill, which has no issue either: the gap report takes the
inventory too. When `./inventory.md` leaves a row, the row goes into the inventory and step 5 opens the
issue. Files added after the first run are not inventoried.

Follow `./inventory.md`. [Its list](./inventory.md#1-list) decides whether section 3 applies.

### 4. Ask the developer

Ask in one message:

- For each `undecided` item, whether it applies.
- For each inventory row, the decision.
- Which `missing` or `deferred` sections this run takes. The rest are deferred. Section 7 is never
  deferred and gets no sub-issue: it waits for the pull requests to merge.

When the developer takes none and the inventory has no row, the run ends here and the table is the report.
Open no issue and change no further file. For a new child, step 1's changes stay uncommitted on their home
branch, and the report names them.

### 5. Open or update the onboarding issue

Follow `./issue.md`.

**Done when**: the issue shows the state of every section as step 2 found it and step 4 decided it.

### 6. Do the sections, in order

Do each section this run takes, in the order of [the table](#the-sections). The exception: when the home
side waits for a child change ([the second constraint](#the-sections)), the child pull request with that
change runs ahead of the home-side pull request. Read the document an item names as its owner before doing
the item. After each section, test its done conditions again and update the issue.

End each repository's work with a pull request. It links the onboarding issue as
[Close it](./issue.md#close-it) says.

### 7. Run the final check

Run it when every other section is `done` or `not applicable`, and the pull requests have merged.

1. At the home root, on an up-to-date `main`, with the child on its up-to-date main branch:
   `pnpm lint:children`, `pnpm lint:doc-links` and `pnpm lint:skill-links` pass.
2. Enter a [task worktree](../../../README.md#task-worktrees) under any name, such as `onboarding-check`. It
   tests what only a worktree can break. Skip the checks of a tool the child did not take.
   - `<name>/` is in the worktree, detached at the child's remote main branch.
   - The child's dependencies install on the first `pnpm` command.
   - Every file the child's `.worktreeinclude` covers is there.
   - `pnpm lint:cspell` in the worktree's `<name>/` reports more than zero files checked.
   - `pnpm lint:doc-links` in the worktree's `<name>/` passes.
3. Leave the worktree and remove it.
4. Ask the developer to start a fresh home session, read a `.ts` file in the child, and confirm that the
   child's `AGENTS.md` and local rules loaded. A session cannot test its own start. Skip this when
   section 6 is not applicable.

The child's gates are proven by its own Checks workflow on the onboarding pull request, not here.

**Done when**: every check of items 1, 2 and 4 that applies passes, and the worktree is removed. Then close
the onboarding issue ([`./issue.md`](./issue.md#close-it)).

### 8. Report

End every run with the table of step 2, as it stands now, and the links of the issue and the pull requests.
Name what the next run starts with.

## Section 1: prerequisites

| Item | Applies when | Done when |
|---|---|---|
| A remote main branch | always | `git -C <name> symbolic-ref refs/remotes/origin/HEAD` resolves, or `origin/main` or `origin/master` exists |
| pnpm with a frozen lockfile | the child has a `package.json` | `packageManager` names pnpm, `pnpm-lock.yaml` is tracked, and `pnpm install --frozen-lockfile` passes in `<name>/` |

- **A child with another package manager gets no dependencies in a task worktree, and no warning.**
  `.claude/hooks/worktree-deps.sh` installs only where it finds a `pnpm-lock.yaml`. The pin is a pnpm git
  dependency too.
- **An unmet prerequisite is a blocker.** Moving a repository to pnpm touches its CI, its Docker image and
  its hooks. That is the child's own task and this skill does not do it. Open the blocker issue as
  [A blocker](./issue.md#a-blocker) says.
- **A blocker stops only what needs it.** Without pnpm, sections 4, 5 and 7 and the registry of section 6
  are `blocked`. The home side, the inventory and the rest of the agent setup go ahead.

## Section 2: home side

[Children](../../../README.md#children) owns the layout, and [Child skills](../../README.md#child-skills)
the skill links.

| Item | Done when |
|---|---|
| A `<name> <url> <category>` line in `children.txt` | `./scripts/children.sh --category <category>` prints `<name> <url>` |
| A `/<name>/` line in `.gitignore` and a `!/<name>/` line in `.ignore`, in the order of `children.txt` | `pnpm lint:children` passes |
| The clone | `./scripts/bootstrap.sh` has run and `<name>/.git` exists |
| The README sentence that names the children | it names `<name>` |
| The links to the child's skills | `./scripts/skill-links.sh` has run and `pnpm lint:skill-links` passes |
| CI access, for a private child | the "Clone the children" step of `.github/workflows/checks.yml` passes on the pull request |

- **A skill named as another child's stops `skill-links.sh`.** That is an inventory row. The home side
  waits for the child's pull request that renames or removes the skill ([the second
  constraint](#the-sections)).
- **A private child cannot be cloned anonymously.** `gh repo view --json isPrivate`, run from `<name>/`,
  tells. The developer adds a read-only deploy key to the child and its private half as a secret in home.
  Each private child has its own key behind an SSH host alias, because GitHub accepts the first key offered
  and denies every other repository. Add a `private_child` line for the new child to the clone step.
- **`pnpm lint:doc-links` now reads the child's linked skills.** A broken path in one of them fails home's
  CI. Fix it in the child, ahead of the home side ([the second constraint](#the-sections)).
