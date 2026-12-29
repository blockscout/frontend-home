---
description: The terms that home's agent documents share, each defined once
alwaysApply: true
---
# Glossary

Each term that more than one of home's agent documents uses. A term links to the section that holds its rules.

## Home and its children

- **[Home](../../README.md#frontend-home)** — the repository that agent sessions start in, with the
  skills and rules the children share.
- **[Child](../../README.md#children)** — a project repository cloned inside home and gitignored, one line of
  `children.txt`.
- **[Active child](../AGENTS.md#work-in-the-active-child)** — the one child a request is about.
- **[Category](../AGENTS.md#a-childs-category)** — what a child is: `product` when it ships a product,
  `tooling` when it is the tooling around one.
- **[Frozen child](../AGENTS.md#a-frozen-child)** — a child marked `frozen` in `children.txt`: no further
  development is planned, and home brings nothing new into it.
- **[Local rule](../README.md#local-rules-in-a-child)** — a child's rule file that holds what the child adds
  to one home rule or does differently.
- **[Local part](../README.md#local-parts-of-a-skill-in-a-child)** — a child's file that holds what the child
  adds to one file of a home skill or to one reference document.
- **[Task worktree](../../README.md#task-worktrees)** — a worktree of home with a worktree of every child
  inside it.
- **[Main clone](../../README.md#task-worktrees)** — the checkout of home that is a clone and not a task
  worktree.
- **[Pin](../../tools/home-bump/CONTEXT.md#what-a-consumer-must-keep-true)** — the commit of home at which a
  child installs home's tools and configs.
- **[Honk](../reference/honk.md#run-by-honk)** — the child whose orchestrator runs a skill headless, with no
  developer in the conversation.

## The task workflow

- **[Task](../reference/tasks/README.md#the-task-workflow)** — a GitHub issue of home or of a child, worked
  through the task workflow.
- **[Task folder](../reference/tasks/structure.md#the-tree)** — the folder that holds the files of one task,
  in the `.agents/tasks/` of its lead.
- **[Spec](../reference/tasks/concepts.md#what-the-spec-holds-and-what-it-doesnt)** — a task's durable
  statement of intent, in `spec.md`: what is built, not how each session does its share.
- **[Ticket](../reference/tasks/concepts.md#the-ticket-model)** — one vertical slice of a task, the unit of
  implementation and of a commit.
- **[Vertical slice](../reference/tasks/concepts.md#the-ticket-model)** — a narrow but complete path through
  every layer that a task's ticket touches, verifiable on its own once it lands.
- **[Leaf](../reference/tasks/concepts.md#leaves)** — one step inside a task's ticket, worth one project
  skill.
- **[Style leaf](../reference/tasks/concepts.md#leaves)** — the leaf of a task's ticket that takes one linked
  Figma node to its mockup.
- **[Project skill](../reference/tasks/concepts.md#leaves)** — a skill of a child that does one kind of step
  in a task, such as scaffolding a page.
- **[Progress](../reference/tasks/structure.md#status-is-derived-never-stored)** — a task's checkbox list in
  `progress.md`, one box per ticket.
- **[Questions](../reference/tasks/structure.md#file-ownership)** — the questions a task raised, in
  `questions.md`, each with a stable id such as `Q01`.
- **[Inbox](../reference/tasks/concepts.md#the-inbox-gate)** — the decisions about a task that were made in
  the outer loop, in `inbox.md`.
- **[Outer loop](../reference/tasks/concepts.md#the-inbox-gate)** — the part of a task's work that no session
  sees, where the team meets, chats and writes documents.
- **[Deferred ticket](../reference/tasks/concepts.md#deferred-tickets)** — a ticket of a task that can't be
  scoped until something happens first: a prototype, a spike, an answer nobody has yet.
- **[Brief](../reference/tasks/concepts.md#deferred-tickets)** — the marker of a task's deferred ticket: a
  ticket folder with a `brief.md` and no `spec.md`.
- **[Touchpoint](../skills/implement-ticket/SKILL.md#step-5--close)** — a point in a task's ticket where the
  session stops and hands off to the developer.
- **[Spec deviation](../skills/implement-ticket/SKILL.md#step-5--close)** — work on a task's ticket that goes
  beyond or against the task's spec.
- **[Work commit](../skills/implement-ticket/SKILL.md#step-6--commit)** — the commit that holds the work of a
  task's ticket, in the ticket's repository.
- **[Lead commit](../skills/implement-ticket/SKILL.md#step-6--commit)** — the commit in the lead that checks
  the boxes of a ticket whose work commit is in another task repository.
- **[Orchestrator](../skills/implement-task/SKILL.md#what-the-orchestrator-does-itself)** — the session that
  runs a task's tickets and its landing through `implement-task`, and stands between its workers and the
  developer.
- **[Worker](../skills/implement-task/SKILL.md#step-3--run-the-tickets)** — a subagent that the orchestrator
  of a task starts to run one skill, for one ticket or for the landing.
- **[Whole-task review](../reference/tasks/concepts.md#functional-requirements-are-the-acceptance-contract)** —
  the review of a task's whole diff against its spec, when the task lands.
- **[Spanning task](../reference/tasks/structure.md#the-tree)** — a task with work in more than one
  repository, among home and its children.
- **[Lead](../reference/tasks/structure.md#the-tree)** — the repository of a task's issue.
- **[Task repository](../reference/tasks/branches.md#task-branches)** — the lead of a task, or any other
  repository the task changes.
- **[Land order](../skills/finalize-task/land-in-order.md#land-a-spanning-task-in-order)** — the order in
  which the pull requests of a spanning task merge.
- **[Closing fact](../skills/create-pr/SKILL.md#the-issue-line-all-modes)** — whether a pull request of a task
  closes the task's issue or is part of it.

## Reviews

- **[Reviewer](../skills/review-changes/SKILL.md#review-changes)** — the session that runs `review-changes` on
  a change, and owns the findings it raises.
- **[Finding](../skills/review-changes/axes.md#what-every-axis-returns)** — one defect that a review reports
  on a change, with a severity and a location.
- **[`needs-human`](../skills/review-changes/SKILL.md#4-normalize)** — the flag on a review finding that turns
  on design intent the code cannot settle, so the developer answers it.
- **[Outcome](../skills/review-changes/SKILL.md#5-publish)** — the state a review leaves a change in,
  `blocked` or `cleared`.
- **[Verdict](../skills/resolve-review/SKILL.md#verdicts-by-source)** — what `resolve-review` decides to do
  about one review finding.
- **[Checks workflow](../skills/review-loop/SKILL.md#4-wait-for-ci-fix-a-red-run)** — the CI workflow, named
  `Checks`, that runs the checks of home or of a child on a pull request.
