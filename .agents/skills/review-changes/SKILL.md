---
name: review-changes
description: >-
  Review a change axis by axis — spec compliance, repo standards and correctness — then
  publish the findings as inline PR comments or into a review file in the task folder.
argument-hint: pr|md [--child <name>] [--round first|follow-up] [--scope branch|uncommitted] [--as <tag>] [--ticket <NN>]
disable-model-invocation: true
---

# Review changes

Review a change the way a lead reviewer would: the **axes** that apply, in parallel, each in its own fresh
subagent context, then one normalized report.

You produce **findings** and nothing else. Fixing them is `resolve-review`'s job.

## Inputs

Nothing here is inferred but the child, and that by a fixed probe. The output is the one positional and the one required input; a run
without it stops rather than guessing.

| Input | Values | Default | Meaning |
| --- | --- | --- | --- |
| `output` *(positional)* | `pr` · `md` | **required** | where the findings are published |
| `--child <name>` | a child in home's `children.txt`, or `home` | deduced | the repository under review ([The child](#the-child)) |
| `--round` | `first` · `follow-up` | `first` | `follow-up` is arbitration (step 3), never a fresh pass |
| `--scope` | `branch` · `uncommitted` | `branch` | what to diff. `md` only |
| `--as <tag>` | short slug (`cursor`, `codex`) | none | namespaces the findings, for concurrent reviewers |
| `--ticket <NN>` | ticket number | inferred | `--scope uncommitted` only |

```
/review-changes pr                              round 1 on the PR of the deduced child's current branch
/review-changes pr --child frontend             the same, with the child named
/review-changes pr --child home                 round 1 on the PR of home's own current branch
/review-changes pr --round follow-up            arbitrate the rulings on that PR
/review-changes md --scope uncommitted          the ticket in flight, before it is committed
/review-changes pr --as cursor                  a second reviewer on a PR another agent already reviewed
```

Contradictory inputs stop the run: `--scope` or `--ticket` with `pr`, or `--ticket` with `--scope branch`.

A `--scope uncommitted` run also stops when you cannot determine **whose** working-tree changes these are — 
the resolved ticket, task-level work spanning several tickets, or fixes from an earlier round. Ask the 
operator which, and review only after they answer.

### The child

The change under review is in a **child**, and this skill runs from home: the session sits at the home root
or at a task worktree's root, and the child is the directory `<child>/` inside it. The review skills take
the child as an input, where other shared skills rely on the active child alone, because they launch other
processes (a reviewer CLI, subagents) and every one of them has to land in the same repository.

- **Without `--child`, the child is deduced**, and the first probe that names one child wins:
  1. A PR or comment url among the inputs → the child whose repository in home's `children.txt` is the
     url's `owner/repo`, or `home` when that is home's own repository (`gh repo view` at the session's
     root). A url of any other repository stops the run.
  2. One task repository at the session's root → that repository. The task repositories are the children on
     a branch, and `home` when home's own branch is `issue-<number>` or `<lead>-issue-<number>`. Home's
     `scripts/children.sh` prints the children, and `git -C <child> branch --show-current` prints nothing
     for a detached one. Several task repositories do not settle it: go to the next probe.
  3. The active child, as home's `.agents/AGENTS.md` gives it. A request about home's own files settles on
     `home`.

  When none of them settles on one child, ask. A headless run has nobody to ask and stops.
- **Every `git`, `gh` and `pnpm` command in this skill and its supporting files runs in the child's
  directory.** Run at the home root, the same command reads home's branch, home's tree and home's pull
  request.
- **A path written from the root is from the child's root**: `.agents/rules/`, a finding's `path:line`. A
  relative link, such as [`axes.md`](axes.md), is a home file beside this one.
- **The task folder is in the lead**, with the spec and the review file. Step 1 finds it. In a task in one
  repository the lead is the child.
- **Every subagent is given the child's name and absolute path** with its brief, so it does not work out
  the repository for itself.
- **Any other child present is another repository.** Leave its files out of the review and out of the
  fixes, and do not cite them as precedent. The one exception is the diff of another task repository of a
  spanning task, which step 1 lists for the Spec axis to read.

**`--child home` reviews home itself.** `home` is a reserved name, and `children.txt` never lists it. The
repository is home and its directory is the session's root. Wherever the review skills and their supporting
files say "the child", read home. Three things differ:

- **Home has no local files**, so the list step 1 makes is empty. The commands of both kinds of checks are in
  [`project-home.md`](../../reference/tasks/project-home.md).
- **The rules are home's own**, in `.agents/rules/`. Read them once.
- **Every child cloned inside home is such another repository.** It is gitignored.

### `--as` and concurrent reviewers

Two agents may review the same change simultaneously; comparing their findings is the point. The tag keeps
them separate by prefixing every finding ID (`cursor-F1`) and, in `md` mode, the file name. Without a tag,
IDs are bare (`F1`), with no collision because only one reviewer is present. A `follow-up` round applies
only to findings carrying **its own** tag, where an untagged round owns the untagged findings — the rest
belong to another reviewer's round. Do not derive the tag: guessing it from the running model makes it
change when the model does, causing round 2 to disown round 1's findings.

**Guard.** In a `first` round, a review of this change already sitting under someone else's tag means
another agent is working. With no `--as` of your own, stop and ask for one rather than overwriting it —
with a tag, you are the second reviewer and carry on.

## 1. Pin the ground

Resolve the child, then the base and the preconditions in it, and **fail fast before spawning anything**. A breached
precondition, a base that does not resolve (`git rev-parse`), or an empty diff stops the run here, not
inside the subagents.

| output · `--scope` | Base | Precondition | Repo checks |
| --- | --- | --- | --- |
| `pr` | merge-base with the PR's `baseRefName` | clean tree, and `HEAD` == the PR's `headRefOid` | none — the Checks workflow owns them |
| `md` · `branch` | merge-base with `main` | clean tree | run them |
| `md` · `uncommitted` | `HEAD`, against the working tree | a non-empty working diff | run them |

```bash
git status --porcelain                                    # output = dirty
gh pr list --head "$(git branch --show-current)" --state open \
  --json number,headRefOid,baseRefName                    # pr mode; see gh-commands.md
git rev-parse HEAD
```

**A `md` `follow-up` round has no clean-tree precondition.** `resolve-review` leaves its `md`-mode fixes
uncommitted on purpose ([`../resolve-review/SKILL.md`](../resolve-review/SKILL.md) step 6), so the round
whose whole job is verifying those fixes expects a dirty tree — under either scope.

**An open PR plus an out-of-sync branch stops the run.** Say which way it diverged and what to run — `git
push` when `HEAD` is ahead, `git pull` when behind. Otherwise lines that were never pushed are absent from
the PR diff, every anchor fails, and the all-or-nothing POST discards the whole review.

Collect, in the review's own context:

- `git diff --stat <base>` and `git diff --name-only <base>`, plus untracked files
  (`git ls-files --others --exclude-standard`) — a new file is the most review-worthy thing in a change and
  `git diff` alone misses it. Under `--scope uncommitted` the new files are usually most of the change.
- The local files, which hold what the child adds to the files of this skill and to the delegation boundary.
  List them with the command below and read `SKILL-local.md` when it is listed. No output, or only a warning
  that the directory is missing, means the child has none. A child without `SKILL-local.md` has none of its
  sections. A missing section skips only the step that needs it: with no `## Documents` no further document of
  the child is read.

  ```bash
  git ls-files --cached --others --exclude-standard -- '.agents/skills/review-changes/*-local.md' '.agents/reference/delegation-local.md'
  ```
- The documents: home's [`delegation.md`](../../reference/delegation.md) with the child's
  `delegation-local.md`, and those under `## Documents` of `SKILL-local.md`, when it has that section.
- The task folder and its spec, when the child's branch is a task's. The folder comes off the branch name, by
  "Find the task from a branch" in [`structure.md`](../../reference/tasks/structure.md):

  | The child's branch | The task folder |
  | --- | --- |
  | `issue-<number>` | the child's `.agents/tasks/<number>-<slug>/` |
  | `<lead>-issue-<number>` | the same path in the lead's checkout at the session's root |

  The spec is `spec.md` in it. A task with no folder is normal: see "Not every task needs a spec" in
  [`README.md`](../../reference/tasks/README.md). Only the `md` output stops without one.
- The other task repositories, when the spec has the `Task repositories` table. For each row that is not the
  child, note its checkout at the session's root and the command that prints its diff:

  ```bash
  git -C <checkout> symbolic-ref --short refs/remotes/origin/HEAD   # its remote main branch
  git -C <checkout> diff <remote main>...<branch>                    # <branch> from the row
  ```

  A repository that has no such branch yet has no diff. These diffs are read to judge a requirement and
  nothing else: every finding is on the child's own diff.

Where the table says to run the checks, run them yourself rather than taking "checks pass" on trust —
verifying that claim is most of what a review is worth. There are two kinds, each in the child's own rule and each
narrowed to what changed since the base:

- **Code quality** — the commands under `## Checks` of `.agents/rules/code-quality-local.md`, without a flag that
  rewrites files, such as `--fix`. The gates in its other sections are CI's.
- **Unit tests** — the ones the change affects, as `.agents/rules/tests-unit-local.md` says.

A missing rule or section skips its kind. Home is the exception: it has neither rule, and the commands of both
kinds come from [`project-home.md`](../../reference/tasks/project-home.md).

**Done when**: the base, the touched-file list, the list of local files, and (where run) the check results
are in hand, and the diff is known non-empty.

## 2. Round `first` — spawn the axes

Send **one** message with the `general-purpose` subagents the change actually has axes for. Each gets: the
child's name and absolute path, the scope, the base ref, the touched-file list plus untracked files, the spec's
absolute path when one resolved and the ticket when the run has one, the paths of the child's local files (or
that it has none) and of the documents, the check output as established fact, and [`axes.md`](axes.md) — its
own brief, the finding shape and the per-finding cap all live there. The Spec axis also gets the other task
repositories step 1 listed, each with its diff command.

**The spec axis is gated on a spec existing.** Plenty of changes have none — work done outside the task
workflow, and a task finished inside its own grilling session. Confirm the spec file is there before dispatching. With no spec, run the **two** other
axes and say so in the report.

**Done when**: every dispatched axis has returned, or one has failed and you have noted which.

## 3. Round `follow-up` — arbitration

Re-reviewing everything keeps surfacing unrelated findings, so the round never converges. This round rules
on what is already open and nothing else.

Spawn **one** fresh `general-purpose` agent — fresh, so it rules on the evidence rather than defending a
claim it made itself. Give it the child's name and absolute path, the paths of the child's local files (or
that it has none) and of the documents, your own tag's open findings with their full reply history,
and the current code. It does exactly three things:

1. Verify each claimed fix actually addresses its finding, rather than cosmetically silencing it.
2. Rule on each `reject`: **agree** — the finding closes, in the words its output file's ruling table
   gives — or **disagree**, with a counter-argument.
3. Flag regressions introduced **by the fixes only**. New findings elsewhere are out of scope for this
   round. [Out of bounds](#out-of-bounds) binds a regression as it binds a finding: one that the list
   names is dropped.

Under `--scope uncommitted` the fixes are not separable from the original work in the diff, so verify each
one against the code as it now stands rather than looking for what changed since round 1.

**Done when**: every open finding of yours is either closed or carries a ruling — and a deferred nit's
ruling is that it stays open.

## 4. Normalize

Only this context sees every axis, so only it can calibrate. Left alone, each axis inflates its own findings
to `blocker` because that axis is all it can see.

- **Severity.** `blocker` — a requirement missing or wrong, a correctness bug, or a rule breach with a real
  consequence. `major` — real cost, not shipping-critical. `nit` — taste. Set `needs-human` on any finding
  that turns on design intent the code cannot settle; it is orthogonal to severity and it is the loop's
  escape hatch. Only `pr` mode records it — `md` mode is read by agents alone, so the escape hatch there is
  `resolve-review`'s Gate 1, which puts the question to the developer in the terminal.
- **One defect, one label.** The same defect seen through two axes is one finding: pick the sharper label
  and drop the other. Never report it twice.
- **Another reviewer's finding stays theirs.** A defect already raised under a different tag gets a
  concurrence on their thread, not a second id under yours.
- **Anchor check.** For every surviving finding, open its `file:line`. Confirm the quoted code is actually
  there and the claim still holds. Drop what fails. Hallucinated line numbers and stale claims are the two
  things that end a reviewer's credibility.

**Done when**: every finding has a normalized severity, a verified anchor and exactly one axis label.

## 5. Publish

Both outputs carry the same findings, worded the same way, with the same ids and severities. They differ
only in where a finding lives and how its thread is closed.

| Output | Mechanics |
| --- | --- |
| `pr` | [`output-pr.md`](output-pr.md) |
| `md` | [`output-md.md`](output-md.md) |

Zero findings still publishes, with the outcome `cleared` and zeroed counts — a missing report is
indistinguishable from a review that never ran.

**The outcome is defined here; both output files render this definition rather than restating it.** It is
`blocked` while any `blocker` or `major` is open, and `cleared` once only nits remain.

Then close **in the terminal** with where the review was published — the review's `html_url` from the POST
response, or the review file's path — counts per severity, counts per axis (an axis that came back empty is
worth a second look), the outcome, and one **local part** line. The line is in the terminal only, never in
the published review. It names the local files that were read, or says the child has none, and lists what
was left out for want of a file or of a section:

```
Local part: SKILL-local.md, smells-local.md, delegation-local.md
Local part: none. No unit tests run.
```

**Done when**: the review is published, and the counts and the local part line reported.

## Out of bounds

Not findings, no matter how they look. Each of these otherwise fills a report with noise that trains the
reader to skim past real problems.

- **Any visual or styling judgement.** Presentation belongs to the style leaf and the developer who
  verifies it in the running app.
- **Anything the spec's Out of scope section names.**
- **Whatever the child's `SKILL-local.md` lists under `## Not a finding`**, when the child has that file
  and that section. Without either, the child adds no entry.
- **Style preferences with no basis** in `.agents/rules/`, a `CONTEXT.md`, or the surrounding code. No
  citable rule or precedent, no finding.
- **Any "add a comment here" suggestion.** `code-quality.md` bans comments outright; its one exception — a
  *why* comment on code whose obvious reading is wrong — is the author's call, never a reviewer's request.
  A comment the diff *adds* that is not such a why comment is the opposite: a citable rule breach.
- **A primitive or shortcut with a why-comment on it.** The comment is an override signal: read it and back
  off rather than arguing with it.
