# Land a spanning task in order

The landing of a task whose `spec.md` has the `Task repositories` table. [`SKILL.md`](SKILL.md) sends the run
here after its step 1. Each row of the table is one task repository with its branch, and gets one pull
request. The rows are in the **land order**, and the pull requests land in it, one at a time.

Merging a pull request is the developer's ([`delegation.md`](../../reference/delegation.md)). The run takes a
pull request to reviewed, green and deployed, and reports it. Then it **pauses** until the developer has
merged it.

One session holds the whole landing. Keep it open across every pause: the landing has no way to resume in a
new session.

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

Each row runs steps 2 to 5 of `SKILL.md`. This list gives what a landing adds to them:

1. **Step 2.** Name the repository to `create-pr`. Its compare-with-main step merges the remote main branch
   without asking. The lead's draft is made ready. In every other repository `create-pr` opens the pull
   request ready for review, in its Mode C.
2. **Step 3.** Run the loop with `--child <repository>`, or `--child home` for home.
3. **Step 4**, as it is.
4. **Step 5.** The report is for this row's pull request. The first case that fits decides what follows it:
   - **The loop stopped short** → the landing ends. Add to the report the repositories it did not reach, each
     with its branch.
   - **The last row** → the landing ends, with no pause.
   - **Any other row** → [pause](#the-pause).

**Done when**: the last row's report is printed, or the report of a loop that stopped short.

## The pause

Under the report, name the next repository in the land order. Ask the developer to merge the pull request and
to say when it is merged. End the turn and wait.

On every answer, read the pull request's state from GitHub:

```bash
gh pr view <N> --json state,mergedAt
```

- **`MERGED`** → start the next row.
- **Any other state** → the run stays at this pull request. Do what the developer asks there, say which state
  GitHub gives, and pause again.

