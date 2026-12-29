# Land a spanning task in order

The landing of a spanning task, after the prune. Each `repository:` line of
[`task.sh resolve`](../../reference/tasks/branches.md#find-the-task) is one task repository with its branch, and
gets one pull request. The lines are in the **land order**, and the pull requests land in it, one at a time.

The run takes a pull request to reviewed, green and deployed, and reports it. Then it **pauses** until the
developer has merged it: a merge is on the [Humans only](../../reference/delegation.md#humans-only) list.

One session holds the whole landing. Keep it open across every pause: the landing has no way to resume in a
new session.

## Before the first pull request

1. **Check the branches.** Every `repository:` line must say `ok`, and `git -C <checkout> status` must show a
   clean tree in each. Otherwise stop, and report the line or the status.
2. **Read the local parts** of every task repository, as
   [`project.md`](../../reference/tasks/project.md#read-the-childs-local-parts) says, and keep the lists apart.
   For home, read [`project-home.md`](../../reference/tasks/project-home.md).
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

Take the lines in the land order. The line's repository is the active child until the run starts the next
line. Run every `git` and `gh` command for the line in that repository's checkout.

Each line runs the four steps of [`SKILL.md`](SKILL.md) that follow its prune. This list gives what a landing
adds to them:

1. **[Finalize the PR](SKILL.md#step-2--finalize-the-pr).** Name the repository to `create-pr`, and tell it to
   merge the remote main branch without asking: its
   [Prepare the branch](../create-pr/SKILL.md#prepare-the-branch-modes-b-and-c) takes that from a caller. The
   lead's draft is made ready. In every other repository `create-pr` opens the pull request ready for review.
2. **[Review loop](SKILL.md#step-3--review-loop).** Run the loop with `--child <repository>`, or `--child home`
   for home.
3. **[Deploy the demos](SKILL.md#step-4--deploy-the-demos)**, as it is.
4. **[Report](SKILL.md#step-5--report).** The report is for this line's pull request. The first case that fits
   decides what follows it:
   - **The loop stopped short** → the landing ends. Add to the report the repositories it did not reach, each
     with its branch.
   - **The last line** → the landing ends, with no pause.
   - **Any other line** → [pause](#the-pause).

**Done when**: the last line's report is printed, or the report of a loop that stopped short.

## The pause

Under the report, name the next repository in the land order. Ask the developer to merge the pull request and
to say when it is merged. End the turn and wait.

On every answer, read the pull request's state from GitHub:

```bash
gh pr view <N> --json state,mergedAt
```

The first case that fits decides:

- **`MERGED`** → start the next line.
- **Any other state, and the developer said in as many words to start the next pull request without the
  merge** → start the next line, and say that this pull request is left unmerged.
- **Any other state** → the run stays at this pull request. Do what the developer asks there, say which state
  GitHub gives, and pause again. "Continue", "looks good" and an approval of the pull request all end here.
