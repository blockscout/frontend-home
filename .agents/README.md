# Agent configuration

Every agent document in home has one source here. Claude Code and Cursor reach it through symlinks.

| Path | What it is | Reached by |
|---|---|---|
| `AGENTS.md` | Always-loaded instructions | `.claude/CLAUDE.md`; Cursor loads it only from the root, so a root `AGENTS.md` link too |
| `rules/*.md` | Rules, scoped to file patterns | `.claude/rules/`, and one `.cursor/rules/<name>.mdc` per rule |
| `skills/*/SKILL.md` | Workflows loaded on invocation | `.claude/skills/` |
| `skills/<name>` symlinks | The children's skills, one link per skill | `.claude/skills/`, as home's own |
| `reference/*.md` | Documents read on demand: the team roster, the Slack rules, the contract for a run by Honk, the delegation boundary | A pointer from `AGENTS.md` or a skill. `.claude/reference` links here, so that a relative link in a skill resolves from `.claude/skills/` too |
| `reference/tasks/*.md` | The task workflow: its lifecycle, its concepts, the layout of a task folder, its branches, the facts a child gives | The task skills |

## Layer scopes

Each layer holds one kind of fact. A fact goes in the layer that holds its kind.

| Layer | Holds | Must not hold |
|---|---|---|
| The always-loaded instructions, `AGENTS.md` | What a session needs before it knows its work: which repository a request is about, and one pointer per document that only some sessions open | A procedure, a definition, or a fact that only some sessions need. Every session pays for each line |
| The glossary, `rules/glossary.md` | One sentence per term that more than one file uses, with a link to the section that holds the rules for the term | A rule for a term. A term that one file uses, which that file defines |
| A rule, `rules/*.md` | How the files that match its patterns are written | A step of a workflow. A fact that a session needs while it reads no matching file |
| The concept document, `reference/tasks/concepts.md` | What the parts of the task workflow mean, and the rules that follow from that model | Where a file is and who writes it. A step of a skill |
| The layout document, `reference/tasks/structure.md` | Where each file of a task is, who writes it and how mutable it is | What a file means. A step of a skill |
| A shared procedure or script, in `reference/` or in home's `scripts/` | The steps or the contract that more than one skill uses, written once | A step that one skill takes. What one caller adds to the procedure |
| A skill, `skills/<name>/` | Its own steps in order, and the facts that it alone needs | A fact that another file needs too: a definition, a contract, a procedure that another skill also runs |

A local rule or a local part is in the layer of the home file it adds to.

## The rules contract

Claude Code and Cursor discover rules differently, so a rule file carries frontmatter for both. Each tool
ignores the keys it does not recognise.

```yaml
---
description: what this rule covers
paths:                        # Claude Code — YAML list of globs
  - "**/*.{ts,tsx}"
globs: "**/*.ts,**/*.tsx"     # Cursor — the same patterns, comma-separated in one string
alwaysApply: false
---
```

Keep `paths` and `globs` in step by hand. Nothing warns when they drift.

- **A new rule needs a new Cursor symlink.** Cursor reads only `.cursor/rules/*.mdc`. Claude Code needs no
  per-file step, because `.claude/rules` links the whole directory.

  ```bash
  ln -s "../../.agents/rules/<name>.md" ".cursor/rules/<name>.mdc"
  ```

- **A rule with no `paths` loads at launch, in every session.** For Cursor it has no `globs` either, and
  `alwaysApply: true`. The glossary, `rules/glossary.md`, is the one such rule. A document meant to be read on
  demand sits in `reference/`, with a pointer to it from `AGENTS.md` or a skill.

## Local rules in a child

For home rule `<name>`, the local rule is the child's `.agents/rules/<name>-local.md`, with the same `paths`
and `globs`. It holds the child's commands, its file names and its exceptions. On a matching read a home
session loads the home rule and the local rule.

- **The home rule names the local rule in its opening lines**, and says the child's rule wins where the two
  disagree. A home rule names no other file of a child.
- **A local rule is the child's own.** Edit it in the child.
- **The child links its own rules.** A local rule loads only through the child's `.claude/rules` link to
  its `.agents/rules`. Without the link nothing loads and nothing warns. Cursor needs one
  `.cursor/rules/<name>.mdc` link in the child per rule.
- **A child holds no copy of a home rule or skill.** A copy of a rule loads beside home's on every matching
  read. What the child did differently becomes a local rule or a local part
  (`skills/add-child/inventory.md`).
- **A session started inside a child loads the local rule without the home rule**, and has none of home's
  skills. Sessions start in home.

## Local parts of a skill in a child

For the file `<file>.md` of home skill `<name>`, the local part is the child's
`.agents/skills/<name>/<file>-local.md`. It holds the child's commands, its documents and the procedures of
its own gates. A child has one only for a file it adds something to.

Nothing loads a local part. A local rule loads when a matching file is read; a local part is read only
because the home file sends the reader to it.

- **The home file names its local part where it is read**, with "when the child has one", and says what
  happens without it. A skill may say both once for all its reads, before the first one. The task skills do it by
  reading `reference/tasks/project.md` at their start.
- **A local part adds and never replaces.** It has no "the child wins" clause. Three shapes:

  | Shape | The home file | The local part |
  |---|---|---|
  | A hole | one sentence that names a section of the local part | the values under that heading |
  | A list entry | its list, then a pointer to the child's entries | more entries, under the home item's name when they extend one |
  | A whole procedure | a pointer saying the child may add procedures of its own | the procedure |

  A child that needs a home step done differently is a reason to put a hole in the home file first.
- **A fact two files of one skill need is in `SKILL-local.md` only.** The other home file points there or
  gets the fact in its brief.
- **A skill that starts subagents lists the child's local parts once** and passes the list in every brief,
  with the path of each document the local part names. A subagent then cannot take a file it did not look
  for as a file that is not there.
- **A child with no local part never stops a run.** The step that needs one is skipped and the closing
  report names it. The home file states the exception when a mode cannot run without a section.
- **Home has no local part.** It would sit beside the home files it adds to, and a file missing in a child would
  resolve to it from the home root. A skill that takes home as its repository treats it as a child with none.
  What the task and review skills need to know about home is in `reference/tasks/project-home.md`.
- **A local part is the child's own.** Edit it in the child.

## Reference documents

A document in `reference/` holds what every child shares and no skill owns. Nothing loads it: a pointer
sends the reader there.

- **A home skill or rule names it by relative path**, as `create-issue` links `honk.md`.
- **A child adds to one in a local part at the same path**, `.agents/reference/<path>/<file>-local.md`. It follows
  the rules for a local part of a skill: it adds and never replaces, the home document or the skill that needs it
  names it, and a child without one never stops a run.
- **A child's file names it by name**, as "home's `TEAM.md`": the
  [one exception](rules/agent-docs.md#the-one-exception-a-childs-file-names-a-home-document) to linking. Home's
  `doc-links` run judges a child's file against the child's files only, and nothing checks the name. A rename
  here takes a search of every child.

## Child skills

A session started in home has a child's skills only through the committed symlinks in `skills/`. Each is named
as the skill and points into the child: `skills/<name>` -> `../../<child>/.agents/skills/<name>`. In a task
worktree a link resolves to that worktree's child, so the skill is the branch's.

- **A symlinked skill belongs to the child it points into.** Edit it in the child and commit it there. Home
  commits only the link.
- **A skill home has as a real directory gets no link.** Home's copy is the one that loads, whatever the child
  has under that name.
- **A skill that works only in a session started inside its child opts out of the link.** Its frontmatter
  carries the key below, and `scripts/skill-links.sh` writes no link for it. Honk's `honk-start` is the one
  such skill (`adr/0004-honk-orchestrator-starts-inside-the-child.md`).

  ```yaml
  metadata:
    home-link: false
  ```

- **`scripts/skill-links.sh` writes the links** from `children.txt` and each child's skills. Run it and commit
  the result when a child adds, renames or removes a skill, or when a skill moves to home.
  `pnpm lint:skill-links` fails when the links and the children's skills disagree. It compares against the
  child branch that is checked out, so it is run by hand and in CI, never from a session hook.
