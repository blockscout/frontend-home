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

## The task workflow

- **[Task](../reference/tasks/README.md#the-task-workflow)** — a GitHub issue of home or of a child, worked
  through the task workflow.
- **[Spec](../reference/tasks/concepts.md#what-the-spec-holds-and-what-it-doesnt)** — a task's durable
  statement of intent, in `spec.md`: what is built, not how each session does its share.
- **[Ticket](../reference/tasks/concepts.md#the-ticket-model)** — one vertical slice of a task, the unit of
  implementation and of a commit.
- **[Leaf](../reference/tasks/concepts.md#leaves)** — one step inside a task's ticket, worth one project
  skill.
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
- **[Brief](../reference/tasks/concepts.md#deferred-tickets)** — the marker of a task's deferred ticket: a
  ticket folder with a `brief.md` and no `spec.md`.
- **[Spanning task](../reference/tasks/README.md#a-task-can-span-repositories)** — a task with work in more
  than one repository, among home and its children.
- **[Lead](../reference/tasks/structure.md#the-tree)** — the repository of a task's issue.
- **[Task repository](../reference/tasks/README.md#a-task-can-span-repositories)** — the lead of a task, or
  any other repository the task changes.
- **[Land order](../skills/finalize-task/land-in-order.md#land-a-spanning-task-in-order)** — the order in
  which the pull requests of a spanning task merge.
