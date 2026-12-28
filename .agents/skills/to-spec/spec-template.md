# <Task title>

| | |
| --- | --- |
| Issue | <GitHub issue URL> |
| Feature branch | `<branch name>` |
| PM | <name> |
| Designer | <name> |
| Backend | <name> |
| Slack channel | <#feature-channel, when the task has one> |
| Demo | <from grilling, as `## Demo` of the child's `project-local.md` says; no such section, no row> |

<!-- Header is static identity — no status row: task status is derived from `progress.md` (see
home's `structure.md`). Drop a row that has nothing to say (no designer, no backend owner, no feature
channel) instead of filling it with "—"; readers treat an absent row as "none". In a child that has demos,
`Demo` is the one row that always stays, because its value drives the land step's deploys. People default
from home's `TEAM.md`; override here per task. The spec body below is immutable once written; what
changes as work proceeds, and who changes it, is in "File ownership" in home's `structure.md`. -->

## Task repositories

<!-- ONLY in a spanning task. A task in one repository has no such section: delete the heading and the table.
One row per task repository, the lead included, in the land order. `Feature branch` in the header stays the
lead's branch. The branch names are in home's `branches.md`. -->

| Land order | Repository | Branch |
| --- | --- | --- |
| 1 | <repository name> | `<lead>-issue-<number>` |
| 2 | <the lead's name> | `issue-<number>` |

## Context & goal

<!-- The problem that the user is facing and solution to it, from the user's perspective. The user is whoever
the change serves. In a task on a tool or an agent setup, that is a developer or an agent: say which. -->

## Functional requirements

<!-- What the feature must do, as verifiable feature-level statements. THIS is the whole-task review
contract. Write each one so its truth can be judged from the shipped behaviour. -->

## Data & API

<!-- Endpoints, which API resources exist in the code vs. must be added, pagination/sorting/filtering params,
env vars / feature flags, API readiness (deployed vs. staging-only) and the backend release version that ships
the changes. Write "None" when the task touches no data. -->

## UI inventory

<!-- Affected pages/tabs/components: routes, navigation entry points, cross-links to existing entity
pages. One Figma node link per screen and state. State behavioral facts and placement; leave appearance
to the mockups and the style leaves. When you must lean on existing code, point to it by component or
symbol name ("match the component `<Name>`") — never transcribe its values, class names, or line
numbers; those rot and the code owns them. Capture only a deliberate deviation and its reason. See "What
the spec holds" in home's `concepts.md`. Write "None" when the task has no UI. -->

## Implementation decisions

<!-- A list of implementation decisions that were made. This can include:
- The modules that will be built/modified
- The interfaces of those modules that will be modified
- Technical clarifications from the developer
- Architectural decisions
- Specific interactions

Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits. -->

## Out of scope

<!-- Explicit non-goals, so agents don't wander. -->
