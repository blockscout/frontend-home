# Land a spanning task in order

The landing of a task whose `spec.md` has the `Task repositories` table. [`SKILL.md`](SKILL.md) sends the run
here after its step 1. Each row of the table is one task repository with its branch, and gets one pull
request. The rows are in the **land order**, and the pull requests land in it, one at a time.

Merging a pull request is the developer's ([`delegation.md`](../../reference/delegation.md)). The run takes a
pull request to reviewed, green and deployed. Then it **pauses** until the developer has merged it.

One session holds the whole landing, from the first pull request to the report. Keep it open across every
pause: the landing has no way to resume in a new session.

## Before the first pull request

1. **Check the branches.** Run `git -C <checkout> branch --show-current` and `git -C <checkout> status` in
   every task repository. Each must be on the branch its row gives, with a clean tree. Otherwise stop. Report
   the repository, the branch it is on and the branch the table gives.
2. **Read the local files** of every task repository, as [`project.md`](../../reference/tasks/project.md) says,
   and keep the lists apart. For home, read [`project-home.md`](../../reference/tasks/project-home.md).
3. **Run home's link checks**, when home is a task repository. At the home root:

   ```bash
   pnpm lint:doc-links
   pnpm lint:skill-links
   ```

   Both read the children as they are checked out, so this one run sees every task branch together. A
   failure stops the landing: report the check and its output. No pull request is opened or made ready.

**Done when**: every task repository is on its branch and clean, and both checks pass or home is not a task
repository.

## Land each pull request

Take the rows in the land order. The row's repository is the active child until the run starts the next row.
Run every `git` and `gh` command for the row in that repository's checkout.

1. **Bring the branch up to date**, on every row after the first. Earlier merges have moved the main
   branches since the branch was cut.

   ```bash
   git fetch origin
   git symbolic-ref --short refs/remotes/origin/HEAD    # the remote main branch
   git merge <remote main>
   ```

   On a conflict, leave the merge as it stopped. Name the repository and the conflicted files to the
   developer, and wait. The developer resolves the conflict or says how. Go on when the merge is committed.
2. **Open the pull request or make it ready**: step 2 of `SKILL.md`, naming the repository to `create-pr`.
   The lead's draft is made ready. In every other repository `create-pr` opens the pull request ready for
   review, in its Mode C. `create-pr` takes the issue line from the table.
3. **Run the review loop**: step 3 of `SKILL.md`, with `--child <repository>`, or `--child home` for home. A
   loop that stops short ends the landing here. Go to [the report](#the-report).
4. **Deploy the demos**: step 4 of `SKILL.md`. The spec has one `Demo` row. It belongs to the task repository
   whose `project-local.md` has a `## Demo` section, and its entries deploy at that repository's pull
   request. A repository without the section deploys nothing.
5. **Pause**, on every row but the last, as [the pause](#the-pause) says. The last row goes to
   [the report](#the-report) with no pause.

**Done when**: the last row's loop has ended, or a loop has stopped short.

## The pause

1. Print the pull request's block of [the report](#the-report). Under it, name the next repository in the
   land order and ask for one of two answers: a fix, or that the pull request is merged.
2. Fire a `PushNotification` with the PR url and one line: reviewed and green, waiting for the merge.
3. End the turn and wait.

The first case that fits the answer decides what follows:

| The answer | Then |
| --- | --- |
| Asks for a `deferred` nit to be fixed | The nit is promoted. `review-loop` → "A promoted nit" runs it, with its one follow-up review. Pause again. |
| Asks for any other fix | [Fix it](#a-fix-at-the-pause). Pause again. |
| Anything else | [Confirm the merge](#confirm-the-merge). |

A repeated pause prints the block as it then stands.

### A fix at the pause

1. Make the fix in the pull request's repository.
2. Run the checks the change touches: the repository's `.agents/rules/code-quality-local.md` and
   `.agents/rules/tests-unit-local.md`, or `project-home.md` for home.
3. Commit with a plain subject, the repository's `Co-Authored-By` trailer and no `#issue` reference. Push
   once.
4. Wait for the Checks run of the new `headRefOid`, as step 4 of
   [`review-loop`](../review-loop/SKILL.md) does after `cleared`. That step fixes a red run, under its bound
   of two cycles. A run still red at the bound is named at the pause.

No review round follows the fix.

**Done when**: the fix is pushed, and the Checks run for it is green or named as red.

### Confirm the merge

Read the pull request's state from GitHub, whatever the answer says:

```bash
gh pr view <N> --json state,mergedAt
```

The first case that fits decides:

1. **`MERGED`** → start the next row.
2. **Any other state, and the developer said in as many words to go on without the merge**, such as "start
   the next one without the merge" → start the next row. Name the pull request in the report as passed
   unmerged.
3. **Any other state** → the run stays at this pull request. Say which state GitHub gives, and pause again.
   Approval of the pull request, "continue" and "looks good" all end here.

## The report

The report replaces step 5 of `SKILL.md` and covers the whole landing.

Fire a `PushNotification` with the url of the last pull request reached and one line: how many of the task's
pull requests the landing reached, and how that last one's loop ended.

Then report in the terminal, as clickable Markdown links where there is a url:

- **One block for each pull request the landing reached**, in the land order. It holds the items of step 5
  of `SKILL.md`, from the PR to what is left open. Add the PR's state on GitHub, merged or open, and say when
  the developer had the run pass it unmerged.
- **The repositories the landing did not reach**, each with its branch, and the stop that ended the landing
  before them. A landing that reached every row says so.
- The local part line that `project.md` gives, last, with each repository named before its files.

**Done when**: the notification is sent and the report is printed.
