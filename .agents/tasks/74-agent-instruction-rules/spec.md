# Add rules that keep each fact of the agent instruction set in one place

| | |
| --- | --- |
| Issue | https://github.com/blockscout/frontend-home/issues/74 |
| Feature branch | `issue-74` |

## Task repositories

| Land order | Repository | Branch |
| --- | --- | --- |
| 1 | frontend-home | `issue-74` |
| 2 | frontend | `frontend-home-issue-74` |

## Context & goal

The agent instruction set has no rule for how it is written. A fact that several skills need is restated in
each of them, and files point at each other by section title or step number. A change to one contract then
needs edits or checks in many files, and the copies drift. #65 showed the problem.

After this task a rule says how an agent document is written, and a review applies it. Each term that crosses
files has one definition, in a glossary that every session loads. A reference to a section is a link that the
doc-link checker resolves. The existing documents of home and of `frontend` follow the rule.

The user here is a developer who edits the instruction set, and an agent that reads it.

## Functional requirements

**The rule**

1. A rule for agent documents loads when a file under `.agents/` is read, in home and in any child. It says
   that it does not bind a task folder or a decision record.
2. The rule states each of these:
   - Each fact has one home. Other files link to it and do not restate it.
   - A defined term is used bare, without its definition repeated.
   - One thing has one name. A glossary term is used as written, with no synonym.
   - A pointer says when to open the target, not what the target holds.
   - A section of another file is referenced by an anchor link, never by a quoted title or a step number. A
     step number is allowed inside the file that holds the step.
   - A document that others call does not name its callers. What a caller adds stays in the caller. Naming
     the skill that owns an action is not naming a caller.
   - A new variant of a workflow extends the file that owns the fact. A skill gets a line only where its own
     steps change.
   - Before a step is written as an instruction, its mechanical part is tried as a check, then a hook, then a
     script. A part is mechanical when the same input gives the same output and no judgement is involved.
     The instruction covers what is left.
3. The rule has one exception. A child's file names a home document by name and a section of it by title,
   because a path out of the child fails the child's link check.
4. A review's Standards axis reports a breach of the rule and cites it. The prose smell baseline says that a
   defect the rule covers is reported as the breach, with no smell label. Its smells are otherwise unchanged.

**Layer scopes**

5. The README of home's agent configuration says, for each layer, what it holds and what it must not hold:
   the always-loaded instructions, the glossary, a rule, the concept document, the layout document, a shared
   procedure or script, and a skill.
6. The layer scopes are the one table of where a fact goes. The prose smell baseline keeps its test for
   picking a file and links to the scopes. It has no table of its own.

**The glossary**

7. Home has a glossary in a file of its own. It loads in every session started in home, in Claude Code and in
   Cursor.
8. The glossary defines every term that more than one file of home's instruction set uses. An entry is one
   sentence, with a link to the section that holds the rules for the term. A term used in one file is
   defined in that file.
9. The entries are grouped under headings. The terms of the task workflow are one group. The glossary holds
   at least: home, child, active child, category, frozen child, local rule, local part, task worktree, lead,
   task repository, spanning task, land order, spec, ticket, leaf, project skill, progress, questions, inbox,
   outer loop, brief.
10. Each term has one definition. The concept document of the task workflow has no vocabulary section. A
    rule that one of its entries carried is in that document, under the model it belongs to. No other
    document defines a glossary term again.
11. The glossary has no entry for "user". The person in the session is "the developer" in every document.
    The spec template says who the user is in a task on a tool or an agent setup.

**References**

12. In home's instruction set, every reference to a section of another file is an anchor link. A reference
    in a template comment is one too.
13. The doc-link checker resolves an in-page anchor link against the headings of its own file, and reports
    one that matches no heading. For any anchor link, the anchor it expects for a heading is the one GitHub
    gives the heading.
14. `pnpm lint:doc-links` passes in home with the children on their task branches.

**The existing documents**

15. Every document of home under `.agents/` follows the rule: the always-loaded instructions, the README, the
    rules, the reference documents and home's own skills. The linked skills of a child, the decision records
    and the task folders are left as they are.
16. Every document of `frontend` under `.agents/` follows the rule: its instructions, its README, its rules,
    its skills, its local parts and its reference documents. Its task folders, its decision records, its
    glossary and its code templates are left as they are. A reference into home stays as requirement 3 says.
17. The pull request of each repository lists the breaches that were found and fixed there, by rule.
18. A fix moves a fact or replaces a restatement with a link. A fix that changes what a skill does is made
    only after the developer agrees to it.

## Data & API

None.

## UI inventory

None.

## Implementation decisions

**The rule and the glossary**

- Both are rule files of home. The rule for agent documents is scoped to the `.agents` folder at any depth,
  so it loads for a child's files too. The glossary has no path scope, which is what loads it at launch.
  Each gets its Cursor link.
- The glossary is named `glossary`. It is not the file `update-glossary` edits: that skill keeps working on
  a child's glossary, and its table format does not fit home's.
- The always-loaded instructions name the glossary in one line.
- Loading the whole vocabulary of the task workflow in every session costs about 500 tokens. That is
  accepted for having every definition in one file.
- The words of the task workflow are everyday words. The group heading and the wording of each entry tie
  them to a task.
- An entry of the concept document that carries a rule is split: the sentence that says what the term is
  goes to the glossary, and the rule stays.

**References**

- A step number inside its own file stays. A renumbering there is an edit to one file.
- The checker does not look for a quoted title. A false positive costs more than a miss there, and the
  review covers it.
- The checker does not match the number GitHub adds to the anchor of a repeated heading, or the anchor of a
  heading with inline markup. No document links to either.

**The audit**

- Every file in scope is read against every statement of the rule. The fixes follow with no stop for the
  developer's approval of the list.
- The proof is the link check and the whole-task review. The skills are not dry-run.
- The work in `frontend` comes after the work in home, as tickets of its own.

**Landing**

- The two pull requests do not depend on each other. The land order is home, then `frontend`.
- `frontend`'s pin of home is not moved in this task. A pin takes a commit of home's main branch, which
  exists only after home's pull request is merged. `frontend`'s own link check gets the in-page anchor check
  with the next move of the pin, in a pull request of its own after both have merged.
- Until that move, `frontend`'s own link check rejects the anchor GitHub gives a heading with a dash or an
  ampersand between two words. A reference in `frontend` to such a section of another file stays as it is,
  and that pull request makes it an anchor link.
- There is no demo. Home has none, and the change to `frontend` is to agent instructions.

## Out of scope

- A whitespace check in CI. The issue asks for one. It was dropped: it does not serve the goal, and nothing
  showed a need for it.
- An audit of the existing instruction set for mechanical steps that a check, a hook or a script can do. It
  is #75. The rule applies to new and changed text.
- One glossary approach for home and the children, and the rework of `update-glossary`. It is #76.
- The children other than `frontend`.
- Every `CONTEXT.md`, home's root README and the documents under `tools/`. The rule for documenting the code
  covers them.
- Finding a quoted-title reference with the checker.
- Moving `frontend`'s pin of home.
- What #65 delivered: the script that resolves a task from its branches and cuts them, the document of the
  branch contract, and resolving the task context once per skill.
