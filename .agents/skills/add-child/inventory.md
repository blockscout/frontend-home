# The inventory

Section 3 of `add-child`, for a child that arrives with its own agent setup.

A home session reads home's settings, rules and skills. What the child has either stops applying or loads
beside home's copy. The inventory turns each of those into a decision the person makes.

## 1. List

One row per file the command of step 3 in `./SKILL.md` prints. A skill directory is one row.

Leave out what is already where `./agent-setup.md` puts it: the child's `.agents/AGENTS.md`, its links, a
`-local.md` file. Leave out `frontend`'s frozen copies too. They are deliberate (`.agents/README.md`,
"Frozen rules in a child"). Leave out task folders, `.agents/adr/` and `.agents/GLOSSARY.md`: home's
skills and rules read them in the child, where they already are.

With no row left, section 3 is not applicable.

## 2. Classify

Give each row its kind. The kind says what a home session does with the file as it is, and which decisions
are open.

| Kind | In a home session, untouched | Decisions | Default |
|---|---|---|---|
| Instructions at the child's root: `AGENTS.md`, `CLAUDE.md`, `.cursorrules` | loads, from the wrong place | move | move to the child's `.agents/AGENTS.md` |
| A rule that copies a home rule | loads beside home's | merge | delete the copy; what it did differently becomes the local rule |
| A rule of the child's own | loads once the child has its rule links | keep, promote | keep |
| A skill named as one of home's own | never loads: home's does | merge, rename | home's stays, the child's copy is deleted, what it did differently becomes a local part |
| A skill named as another child's | `skill-links.sh` fails | promote, rename | promote one to home when both children want the same behaviour, else rename this child's |
| A skill with a name of its own | linked into home | keep, promote, drop | keep |
| Settings: hooks, permissions, env | never read | port, drop | none: the person decides each |
| MCP servers | not started | port, drop | none: the person decides each |
| Subagent definitions | not available | port, drop | none: the person decides each |
| Any other document of the agent setup | read only when another file points at it | keep, drop | keep |

- **Keep**: the file stays the child's own.
- **Promote** or **port**: it moves to home and serves every child. That is a home pull request.
- **Merge**: home's version stays. The child keeps only its differences, in a local rule or a local part.
- A local part needs a place in the home skill that sends the reader to it. When the home skill has none,
  that place is added to home first (`.agents/README.md`, "Local parts of a skill in a child").

## 3. Show each conflict

For every `merge` row and every skill named as another child's, show the person the difference between the
two versions:

```bash
diff -ru .agents/skills/<skill> <name>/.agents/skills/<skill>
diff .agents/rules/<rule>.md <name>/<path of the child's rule>
```

Summarise what the child's version does that the other does not. Give the default from the table. The
person picks.

## 4. Record

Write the table into the onboarding issue as `./issue.md` says: file, kind, decision, carried out.

**Done when**: every row has a decision the person made. A default the person did not confirm is not a
decision.

## Carrying the decisions out

That is an item of `./agent-setup.md`, done with the rest of the agent setup.

- A decision that changes home is a home pull request. It merges before the child relies on it.
- A copy of a home rule or skill leaves the child in the same pull request that adds its local rule or
  local part.
