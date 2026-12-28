# Let a task span several repositories

| | |
| --- | --- |
| Issue | https://github.com/blockscout/frontend-home/issues/65 |
| Feature branch | `issue-65` |

## Context & goal

The task workflow assumes that a task lives in one repository, on one branch, and lands as one pull request.
A task on the shared agent setup often changes home and several children, and lands as two to four pull
requests. Today its tickets cover one repository, and every other pull request is made by hand outside them.
A developer then tracks by memory what is left to do, in which repository, and in which order it lands.

After this task the workflow carries such a task from the interview to the last merge, from one task folder.
A task in one repository runs as it does today.

The same change settles what a task worktree holds. Today the worktree's name picks the child. A task that
spans repositories has no single child to name, and the name is the developer's own label for a session. The
worktree name stops deciding anything: every child is present, and the skills cut the branches a task needs.

Terms used below:

- A **spanning task** is a task whose work is in more than one repository.
- The **lead** is the repository of the task's issue. It holds the task folder.
- A **task repository** is the lead or any other repository the task changes.
- The **land order** is the order in which the task's pull requests merge.

## Functional requirements

**The task**

1. A task can span any set of repositories among home and its children. The lead is always the repository of
   the issue, whichever of them that is.
2. The spec of a spanning task lists its task repositories in one table: the repository, its branch and its
   place in the land order. The spec of a task in one repository has no such table and is read as today.
3. Each ticket is in one repository and is one commit there. A ticket names its repository, and a ticket that
   names none is in the lead.
4. A ticket outside the lead is done when two commits exist: its work in its own repository, and after it a
   commit in the lead that ticks its box in the progress list and the boxes in its ticket file.
5. `implement-ticket` works in the ticket's repository: it reads that repository's local files, runs its
   checks and follows its rules. It reads and updates the task folder in the lead.
6. `implement-task` gives each worker the skill, the ticket's repository and the lead, and accepts a ticket as
   done only when both repositories show the state requirement 4 describes.
7. When `to-tickets` finds work in a repository the spec does not list, it adds the repository to the spec as
   a spec deviation, after the developer confirms it.

**Branches and pull requests**

8. The lead's branch is `issue-<n>`. The branch in every other task repository is `<lead repository
   name>-issue-<n>`. Each is cut from its repository's remote main branch.
9. `to-spec` cuts the branch in every task repository. It stops when a branch that already exists is not based
   on the remote main branch. For a task with no spec, `grill-the-task` cuts them before the first edit. Both
   follow one written procedure.
10. Every skill that finds a task from a branch finds it from either form of the name. From a branch outside
    the lead it reaches the task folder in the lead.
11. Each task repository gets one pull request. The lead's draft opens with the spec, as today, and lists the
    branches in the other repositories. A pull request outside the lead is opened at its turn in the landing,
    ready for review.
12. The last pull request in the land order closes the issue, naming it with its repository. Every other one
    says it is part of that issue and does not close it. `create-pr` never reads a branch of another
    repository's task as an issue of its own repository.
13. A task with no spec that spans repositories is implemented in the grilling session. Its pull requests are
    made one per repository in an order agreed in that session, under requirement 12.

**Landing**

14. `finalize-task` prunes the task folder in the lead. When home is a task repository, it then runs home's
    link checks once, with the children on their task branches, before any pull request is opened or made
    ready. A failure stops the landing.
15. The pull requests land one at a time, in the land order. For each: it is opened or made ready, the review
    loop runs, the repository's demos are deployed where it has them, and the run pauses for the developer.
16. At the pause the developer reviews the pull request and merges it. When they say it is merged, the run
    confirms the merge on GitHub, brings the next repository's branch up to date with its remote main branch,
    and starts the next pull request. Anything else they ask is done at that pull request, and the run pauses
    again.
17. The run starts the next pull request while the current one is not merged only when the developer says so
    in as many words.
18. The last pull request ends with the report and no pause. A review loop that stops short ends the landing
    at that pull request, with the report.
19. The review of a pull request outside the lead finds the spec in the lead. It may read the diffs of the
    other task repositories to judge a requirement, and raises findings only on its own pull request.
20. Merging a pull request is the developer's, and the delegation boundary says so.

**A task in one repository**

21. A task in one repository runs every stage with the same files, the same stops and the same report as
    before this change.

**Task worktrees**

22. A worktree of any name holds every child that is cloned in the checkout the session runs in, each
    detached. No part of the name picks a child or a branch, in the hook or in the script.
23. In a worktree made from the main clone, each child is at its remote main branch, fetched when the worktree
    is made. In a worktree made from inside another task worktree, each child is at the commit its copy in
    that worktree is on.
24. The task repositories of a worktree are the children on a branch. Home's instructions and the review
    skills infer the child from that, where they inferred it from the one child inside.
25. For work with no issue, a branch named after the worktree is cut before the first change in a detached
    child, from the commit the child is at.
26. When a worktree is retired, home's branch named after the worktree goes with it, once home has moved to a
    task branch and that branch holds no commit of its own.

**Records**

27. A decision record in home explains why a spanning task has one lead and how its branches are named.

## Data & API

None.

## UI inventory

None.

## Implementation decisions

**What changes**

- The six skills the issue names: `to-spec`, `to-tickets`, `implement-ticket`, `implement-task`,
  `finalize-task` and `create-pr`. Also `grill-the-task`, for a task with no spec, and `review-changes`, for
  how it infers the child and finds the spec.
- The three task documents. The section "One repository per task" goes, and with it the rule that a pull
  request in another repository is made outside the tickets. The vocabulary gets the four terms above. The
  branch names and the procedure of requirement 9 are in one script, `scripts/task.sh`, with a document of
  their own beside the three.
- Home's instructions, its README, the worktree-creation hook, the worktree script, the cleanup hook and the
  tests of all three.
- A new script that finds a task from its branches and cuts them, with its tests. Every skill reads the task
  through it, so a task in one repository and a spanning task are read the same way.
- The spec and ticket templates: the table of requirement 2 and the row of requirement 3, each present only
  in a spanning task.

**The active child**

- The concept stays singular. During a ticket it is the ticket's repository. Outside a ticket it is the lead.
- The review skills already take the child as an input, and keep doing so.

**Where the repositories of a task are kept**

- The spec stores them, the tickets refer to them, and the branch name is a check that needs no storage.
- The worktree is only where they are checked out. The worktree script already adds a missing child to an
  existing worktree.
- A name of the form `<lead repository name>-issue-<n>` is a branch name and never a worktree name.

**Commits of a ticket outside the lead**

- The work is committed first, then the lead's commit. A run that finds the first without the second makes
  the second and nothing else.
- Pull requests are squash-merged and the task folder is pruned at land, so the lead's extra commits leave no
  trace.

**Landing**

- The pause is held by the session that runs the landing. A landing picked up by a new session is not
  designed for.
- Every pull request pauses, so the land order is a plain list. It does not mark which pull requests need an
  earlier merge for their checks.
- Without a spec, `create-pr` learns from its caller whether its pull request closes the issue.
- The `Demo` row of the spec stays one row.

**Task worktrees**

- The hook decides by where the session runs, the main clone or a task worktree. It reads nothing from the
  name, so a subagent's worktree needs no rule of its own.
- A subagent's worktree has detached children too. Requirement 25 gives it the branch it had before.
- Existing worktrees reopen as they are.
- The hook that installs dependencies is not changed. It installs in every child of a worktree, which takes
  about half a minute once.
- Honk calls the worktree script with a list of children and is not affected by the hook. The script loses
  only its check on the name.

**Not affected**

- `frontend`'s `diagnose-bug` cuts `issue-<n>` in the repository of the issue, which is the lead's form.
- `debrief-meeting` writes to the inbox of the repository an issue belongs to, which is the lead.

**Proof**

- The hook and script changes are covered by the hook tests.
- A dry run of the spec, the tickets and `implement-task --no-finalize` on a throwaway task that spans home
  and `app-sdk`.
- The same dry run on a task in one repository, compared with a run of the skills as they are today.
- The landing with its pause is not run. The pull request says so, and the first real spanning task is its
  first run.

## Out of scope

- Installing dependencies only in the task repositories, or in the background at the start of a session.
- A landing that a new session picks up.
- Checks in CI that pass whatever the merge order.
- A task with demos in two repositories.
- A full throwaway landing with real pull requests.
- A review loop for a task with no spec.
- Local files in any child. The task changes home only.
