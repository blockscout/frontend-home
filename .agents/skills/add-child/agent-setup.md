# Agent setup

Section 6 of `add-child`. It applies when agents will work in the child. A child nobody edits through an
agent skips this section.

`.agents/README.md` owns the contract: the rules contract, local rules, local parts of a skill, child
skills. Read it first. This file holds each item's condition and done test, and defines the two documents
no other file owns.

What a child may hold is in `.agents/README.md`, "Local rules in a child".

## Items

| Item | Applies when | Owner |
|---|---|---|
| Always-loaded instructions | always | this file |
| Local rules | a home rule names a local rule, and the rule's `paths` match files of the child | `.agents/README.md`, "Local rules in a child" |
| Rule links | the child has any rule | `.agents/README.md`, "The rules contract" and "Local rules in a child" |
| The checks | the child has lint commands or unit tests | `.agents/skills/review-changes/SKILL.md`, step 1 |
| The project facts | a section of `project.md` applies to the child | `.agents/reference/tasks/project.md` |
| Other local parts | the child needs a step that a home skill skips without one | the home skill file that names the part |
| Test documentation | the child has unit tests | the opening lines of `.agents/rules/tests-unit.md` |
| The registry | section 4 applies | [below](#the-registry) |
| `.worktreeinclude` | a session in the child needs a gitignored file | [below](#worktreeinclude) |
| Inventory decisions | section 3 applies | `./inventory.md` |

**Done when**, for each item that applies:

- **Always-loaded instructions.** The child's `.agents/AGENTS.md` is a real file. Its `.claude/CLAUDE.md`
  and its root `AGENTS.md` are links to it. Cursor reads `AGENTS.md` from the workspace root only, so the
  root link serves a Cursor session opened on the child. The file says that sessions start in home. It
  lists each `CONTEXT.md` of the child, as home's `docs` rule asks.
- **Local rules.** For each home rule this command prints whose `paths` match files of the child, and
  where the child has something to add, the child has `.agents/rules/<name>-local.md` with the home rule's
  `paths` and `globs`. It holds what the home rule's opening lines leave to the child.

  ```bash
  grep -l -e '-local\.md' .agents/rules/*.md
  ```

- **Rule links.** The child's `.claude/rules` is a link to `../.agents/rules`. Each rule file has its
  `.cursor/rules/<name>.mdc` link.
- **The checks.** The child's `.agents/rules/code-quality-local.md` has a `## Checks` section with its lint
  commands, and its `.agents/rules/tests-unit-local.md` has the commands of its unit tests. `review-changes` and
  `implement-ticket` read both, and skip the kind whose rule is missing.
- **The project facts.** The child's `.agents/reference/tasks/project-local.md` has the sections of
  `../../reference/tasks/project.md` that apply to it. The table there says what a run does without each.
- **Other local parts.** The person decides each. Find the home files that name one:

  ```bash
  grep -rl -e '-local\.md' .agents/skills .agents/reference --exclude-dir=add-child
  ```

  Each says what a run does without the part. `grep -r` does not follow the links to the children's
  skills, so only home's own skills print.
- **Test documentation.** The child's `AGENTS.md` says where the runner, its commands, its helpers and the
  naming of specs are documented, or holds them.
- **The registry** and **`.worktreeinclude`.** As defined below.
- **Inventory decisions.** Every row of the inventory table in the onboarding issue is carried out.

`.agents/GLOSSARY.md`, `.agents/adr/` and a rule of the child's own are added with first use. They are not
part of onboarding.

## The registry

The child's `tools/home/CONTEXT.md` is the registry of what the child takes from home. An agent working in
the child learns from it that a tool's behaviour is fixed in home, and where.

- **One table row per thing taken.** The columns: what it is, how it runs in the child (script, CI step,
  hook), a link to its context in home, and the child's own configuration for it.
- **Link to home by GitHub URL.** Home is not inside the child. A relative path to it fails the child's
  `doc-links`.
- **A section on the pin.** It points at home's pin context and holds only what is the child's own, such
  as a Docker stage that builds home.
- **It restates nothing a home context says.**

**Done when**: the file has a row for every tool of section 5 the child takes, and the child's
per-directory context list has a line for `tools/home/`.

## `.worktreeinclude`

The child's `.worktreeinclude` lists the gitignored files a task worktree needs from the main clone: local
secrets, env files. One pattern per line, in `.gitignore` syntax.

`scripts/task-worktree.sh` copies a file that matches a pattern and is gitignored. A tracked file
is never copied.

**Done when**: every gitignored file that the child's dev server, tests or scripts read is covered, or the
child has none and the item is not applicable.
