# 04 — One pull request per repository

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 04 of #65 |
| Blocked by | T01 |

## What to build

`create-pr` opens the pull request of any task repository and names the right issue in it. The last pull
request in the land order closes the issue, and every other one says it is part of it. A small spanning task
with no spec gets its branches and its pull requests from the grilling session.

## Acceptance criteria

- [ ] On a branch `<lead repository name>-issue-<n>`, `create-pr` never writes `Resolves #<n>` for its own
  repository and never fetches issue `<n>` there (FR 12).
- [ ] With a spec, the last pull request in the land order closes the issue and names it with its repository.
  Every other one, the lead's included, says it is part of that issue and does not close it (FR 12).
- [ ] A pull request outside the lead is opened ready for review, never as a spec-time draft, and links the
  spec in the lead (FR 11).
- [ ] Without a spec, `create-pr` takes from its caller whether its pull request closes the issue.
- [ ] `grill-the-task` treats the repository of the issue as the lead. For a task with no spec it cuts the
  branches by the procedure in `structure.md` before the first edit (FR 9).
- [ ] `grill-the-task` implements a spanning task with no spec in the session. It agrees the order of the pull
  requests with the developer and hands each to `create-pr` with the closing fact (FR 13).
- [ ] For a task in one repository, `create-pr` picks the same mode and writes the same `Resolves #<n>` as
  today, and `grill-the-task` asks the same questions (FR 21).
- [ ] `pnpm lint:doc-links`, `pnpm lint:skill-links` and `pnpm lint:cspell` pass.

## Details

- Ticket 01 has already added the list of branches to the Mode A body.
- `create-pr` only opens a pull request here. When it is opened in a landing is ticket 08's.
- A review loop for a task with no spec is out of scope.

## Leaf worklist

- [ ] 1 `[agent]` Change `create-pr`: the mode pick, the issue line of each mode, and the caller's closing
  fact
- [ ] 2 `[agent]` Change `grill-the-task`: the lead, the branches of a task with no spec, and its pull
  requests
