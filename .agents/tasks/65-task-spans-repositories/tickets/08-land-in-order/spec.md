# 08 — Land the pull requests in order

| | |
| --- | --- |
| Parent spec | [`spec.md`](../../spec.md), ticket 08 of #65 |
| Blocked by | T03, T04, T06 |

## What to build

`finalize-task` lands a spanning task one pull request at a time, in the land order. Each pull request is
opened or made ready, reviewed and deployed, and then the run pauses for the developer, who merges it. After
the merge the run moves to the next repository. The last pull request ends with the report. A task in one
repository lands as today.

## Acceptance criteria

- [ ] `finalize-task` prunes the task folder in the lead. When home is a task repository it then runs home's
  link checks once, with the children on their task branches, before any pull request is opened or made
  ready. A failure stops the landing (FR 14).
- [ ] For each pull request in the land order: `create-pr` opens it or makes it ready, the review loop runs,
  the demos are deployed in a repository that has them, and the run pauses (FR 15).
- [ ] At the pause, a request for a fix is fixed, pushed and waited for until the checks are green. The run
  then pauses again with no new review round. A promoted nit keeps the round `review-loop` gives it (FR 16).
- [ ] At the pause, the answer that the pull request is merged is confirmed on GitHub. The run then brings
  the next repository's branch up to date with its remote main branch and starts the next pull request
  (FR 16).
- [ ] The run starts the next pull request while the current one is not merged only when the developer says
  so in as many words (FR 17).
- [ ] The last pull request ends with the report and no pause. A review loop that stops short ends the
  landing at that pull request, with the report (FR 18).
- [ ] The report covers every pull request the landing reached, and names the ones it did not.
- [ ] `finalize-task` reads the `Demo` row as one row.
- [ ] Step 6 of `implement-task` relays the pause as a touchpoint, and `worker-brief.md` agrees with it.
- [ ] `delegation.md` lists merging a pull request under "Humans only" (FR 20).
- [ ] The lifecycle in the tasks `README.md` describes the landing of a spanning task.
- [ ] For a task in one repository, `finalize-task` runs the same five steps with the same stops and the same
  report as today (FR 21).
- [ ] `pnpm lint:doc-links`, `pnpm lint:skill-links` and `pnpm lint:cspell` pass.

## Details

- The pause is held by the session that runs the landing. A landing that a new session picks up is out of
  scope.
- The land order is a plain list. Nothing marks which pull request needs an earlier merge for its checks.
- The landing with its pause is not run in this task. Ticket 09 records that for the pull request.

## Leaf worklist

- [ ] 1 `[agent]` Change `finalize-task`: the link checks, the loop over the land order, the pause and its
  two answers, and the report
- [ ] 2 `[agent]` Change Step 6 of `implement-task` and `worker-brief.md` for the pause
- [ ] 3 `[agent]` Add merging a pull request to "Humans only" in `delegation.md`
- [ ] 4 `[agent]` Update the lifecycle in the tasks `README.md`
