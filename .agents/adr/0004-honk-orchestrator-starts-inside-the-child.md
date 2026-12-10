# Honk's orchestrator session starts inside the child

| | |
| --- | --- |
| Status | Accepted |

## Decision

Honk's orchestrator starts in `honk/` in the main home clone, and not at the home root, where every other
session starts. It runs in the Claude desktop app, which sets MCP servers and permission rules for a folder
and never for one session, so only Honk's own folder keeps its Slack tools and their allow rules away from
every other session. The decision stands while the desktop app has no configuration for one session.

## Alternatives

**The home root, with Honk's MCP server at local scope and its allow rules in home's local settings.**
Every session would start in one place, and `honk-start` would be a linked skill like any other. A task
worktree reads the main clone's local Claude Code settings, so every home session, every task worktree and
every worker started in one would hold the rule that lets Honk's `reply` tool post to Slack with no
prompt. Closing that takes a check in Honk's server that the caller is the orchestrator's own process, a
`--setting-sources` flag and a deny rule on each worker, and every path in Honk's skill, rules and
playbooks rewritten to resolve from the home root.

**A terminal launcher at the home root** that passes `--mcp-config` and `--settings` for one session. It
gives the same isolation with no exception to where sessions start. The desktop app takes no such flags.

## Consequences

- **`honk-start` is not linked into home.** It opts out of the skill links (`../README.md`, "Child
  skills"), so a home session does not list a skill that cannot run there.
- **Home's skills do not load in the orchestrator session**, and Honk's project settings exclude home's
  root instructions, which the session would load from the folder above. The orchestrator reads a shared
  document by its path.
- **The exception is the orchestrator's alone.** Work on Honk starts in home, in a `honk-<name>` task
  worktree, as for any child.
