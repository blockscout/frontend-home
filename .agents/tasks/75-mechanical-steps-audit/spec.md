# Audit the agent instruction set for steps a script or a check can do

| | |
| --- | --- |
| Issue | https://github.com/blockscout/frontend-home/issues/75 |
| Feature branch | `issue-75` |

## Task repositories

| Land order | Repository | Branch |
| --- | --- | --- |
| 1 | frontend-home | `issue-75` |
| 2 | frontend | `frontend-home-issue-75` |

## Context & goal

The agent instruction set holds steps that are mechanical: the same input gives the same output, and no
judgement is involved. An agent that follows such a step from prose can get it wrong, and every run pays for
reading it. The rule that a mechanical step is tried as a check, then a hook, then a script came with #74,
and it binds new and changed text only.

After this task the existing documents of home and the skills of `frontend` have been read against that rule.
Each mechanical step has a decision that the developer approved: it is replaced, it stays an instruction, or
it is an issue of its own. A replaced step runs from one command, and its document names the command.

The user here is an agent that follows the instruction set, and a developer who maintains it.

## Functional requirements

**The audit**

1. The audit covers these documents of home: each of home's own skills, the reference documents, the
   always-loaded instructions and the README of the agent configuration. In `frontend` it covers each of the
   repository's own skills, with every document in the skill's folder.
2. A step is a candidate when it is mechanical and one of these holds: it has logic, which is to parse, to
   compare, to derive or to branch on output; it is a fixed sequence of several commands; the same procedure
   is in two documents or more. A single literal command with placeholders is left as it is.
3. The audit gives a list. Each row names the document and the step, says whether a skill that Honk runs
   holds the step, and carries one decision:
   - replaced, with the form;
   - left as an instruction, with the reason;
   - moved to an issue, with the issue's number.
4. The rows are grouped into clusters, one per procedure. The developer approves the list cluster by cluster,
   and can strike a row. No step is replaced before that.
5. A defect that the audit finds and that is not a mechanical step is listed apart from the rows. A one-line
   fix to a document is made in this task. A fix that changes behaviour is an issue in its repository.
6. The pull request of each repository lists the rows of that repository with their decisions.

**A replaced step**

7. A replaced step runs from one command. Its document names the command and no longer describes the
   procedure.
8. The form is the first that fits: a check in CI, a hook, a script. A hook is used for a mechanic that only
   Claude Code has, or to enforce what a script already does. In the second case the document still names
   the script.
9. A script with logic has tests, and the Checks workflow of its repository runs them.

**Home**

Each requirement here holds for the clusters that the approved list keeps.

10. A check compares the hand-kept parts of an agent setup with the files they mirror: the two path lists of a
    rule, the Cursor link of each rule, the list of per-directory context documents, the list of decision
    records, and a local rule or a local part against the home file it adds to. The check is a command of
    home's package, and home's Checks workflow runs it.
11. The task script answers from a task folder what the task skills work out by hand today: which tickets are
    done, deferred, blocked and runnable, whether the inbox gate is open, which ticket runs next, and whether
    a ticket reported as done is done. A task skill that needs one of these runs the command.
12. One command lists the local parts of a repository for a skill, and gives home's stand-in when the
    repository is home.
13. A document that retells what a script, a hook or a check of home already does names it instead. It keeps
    only what its reader needs to call it.

**`frontend`**

14. Each pair of lists that a skill tells the agent to keep in step, and that the files of the repository
    alone decide, is compared by a unit test.
15. A skill that retells what a check or a script of the repository already enforces names it instead.
16. The task adds no new tool to `frontend`, and no new subcommand that needs the network or `gh`.

**What moves to an issue**

17. A cluster that needs a tool of its own is one issue, in the repository that gets the tool. The issues are
    filed once the developer has approved the list, and the list cites each number.
18. One more issue asks `frontend` to run the check of requirement 10 itself, at the next move of its pin.

**Honk**

19. When an approved replacement changes a command that a skill run by Honk types, Honk's rules allow the new
    command within this task. `honk` is then a task repository, and it lands after the repository that holds
    the command. Otherwise the task changes nothing in `honk`.

## Data & API

None.

## UI inventory

None.

## Implementation decisions

**The audit**

- The audit is the first ticket. It starts from two sweeps that were made while the task was grilled, kept in
  the ticket's notes and marked unverified. It reads each row against its document and against the checks
  that exist, and drops the rows of a document that is out of scope.
- The tickets that replace a step are deferred until the developer has approved the list. A later run of
  `to-tickets` scopes them against the list.
- Filing the issues is a ticket of its own, so that the list can cite the numbers.
- The list is in the notes of the audit ticket, and then in the pull requests. The tree keeps no document of
  it. A reason for leaving a step is written beside the step only where a review would raise it again.

**Scripts in home**

- A script that several skills use is in home's scripts folder. A script that one skill uses is in that
  skill's folder and has the skill's name, which the rule Honk has for a home skill's script already covers.
- Both kinds are tested in the harness that tests home's hooks and scripts. The skill scripts that exist
  today and have no tests stay as they are.
- The task-state commands are subcommands of the task script, in shell. The line formats they read are fixed
  by the templates. A format that needs more than line matching makes its row part of the issue for the lint
  of a task folder.

**The check of an agent setup**

- It is a new command with a tool folder of its own, in TypeScript, with unit tests and under both gates. It
  is not part of the doc-link checker, which resolves links. It has one finding format, and each comparison
  is a module.
- Home's run covers home. It covers a child once that child has no finding. A finding in `frontend` at the
  time of the task is fixed in `frontend`'s pull request, and a finding in any other child is an issue there.
  Home's run reads a child's main branch, so `frontend` joins the run only after both pull requests are
  merged.
- A check on a file that only home has is a shell script, as the existing checks of home's own files are.

**Scripts in `frontend`**

- A bash script that is a fixed sequence, with no parsing and no branching, may sit in its skill's folder,
  and it has no tests.
- Anything with logic is under the tools folder with unit tests. It is TypeScript by default, and bash where
  bash says the same thing more easily. It extends an existing tool where one fits.
- `frontend` gets no shell test harness in this task, so until one exists a script with logic is TypeScript.
  The first issue that is better served by tested bash sets the harness up. Its helper then ships from home's
  package, and `frontend`'s Checks workflow starts to run for a change in a skill's folder.

**Hooks**

- Cursor gets no hook. A step that only a hook would cover in Claude Code stays an instruction for Cursor.

**Proof**

- The proof is the tests, the link check and the whole-task review. The skills are not dry-run. A new command
  that can run read-only is run once for real in its ticket.

**Landing**

- The pull requests do not depend on each other. The land order is home, then `frontend`.
- `frontend`'s pin of home is not moved in this task.
- There is no demo. Home has none, and the change to `frontend` is to agent instructions and to checks.

## Out of scope

- In `frontend`: its local parts, its always-loaded instructions, its rules and its glossary.
- The children other than `frontend`, apart from `honk` as requirement 19 says.
- In home: the rules, the decision records, the task folders, every `CONTEXT.md`, the root README and the
  documents under `tools/`.
- The replacements that need a tool of their own. In home: the scripts of the review skills, the lint and the
  scaffolding of a task folder, the scripts of `add-child`. In `frontend`: the page scaffolder, the runner of
  a demo deploy, the command that reads an instance's config, the validator of an env overlay. Each is an
  issue.
- A shell test harness in `frontend`.
- `frontend` running the check of an agent setup itself, and the move of its pin.
- A hook for Cursor.
- A dry run of the skills.
- A durable document of the list.
