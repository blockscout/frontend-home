# Notes — 03

## The rule's text did not arrive with a read

After `.agents/rules/agent-docs.md` and its Cursor link were written, the implementing session read one file
of home and one of `frontend`:

- `.agents/reference/slack-thread.md`
- `frontend/.agents/README.md`

Neither read brought the rule's text. The read in `frontend` brought the child's `.claude/CLAUDE.md` and
nothing else.

The session cannot show a load either way. It was a worker started by `implement-task`, and no rule with
`paths` arrived in it at all: a read of `tools/doc-links/CONTEXT.md` before the rule existed did not bring
`docs.md`, whose `paths` match that file.

**Hypothesis**, not confirmed: a worker session gets no rule with `paths`, or a session lists its rules at
launch and misses a file made after it.

What was checked in its place: the glob `**/.agents/**` against these paths, with `picomatch` 4.0.7 and with
`ignore` 5.3.2, the gitignore matcher. Both gave the same answer.

| Path | Matches |
| --- | --- |
| `.agents/README.md` | yes |
| `.agents/skills/to-spec/SKILL.md` | yes |
| `frontend/.agents/README.md` | yes |
| `frontend/.agents/skills/add-new-page/SKILL.md` | yes |
| `README.md` | no |
| `tools/doc-links/CONTEXT.md` | no |

Still open: a read of both files in a session launched in home after this commit, with `/context` to list
what loaded.
