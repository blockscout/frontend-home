# frontend-home

The home repo for the Blockscout frontend repositories: shared agent skills, rules and developer tools.
Agent sessions start here. The project repositories, the **children**, are cloned inside it and
gitignored.

**Status: phase 1.** See [blockscout/frontend#3882](https://github.com/blockscout/frontend/issues/3882).
The children are `frontend`, `app-sdk`, `frontend-configs`, `autoscout-frontend` and `honk`, and the layout may still change.

| Path | What it is |
|---|---|
| `.agents/` | Agent instructions, skills and rules, reached by Claude Code and Cursor through symlinks ([`.agents/README.md`](.agents/README.md)) |
| `.claude/settings.json`, `.claude/hooks/` | Claude Code project settings and the hooks behind [task worktrees](#task-worktrees) |
| `.claude/agents/` | Claude Code subagent definitions, which only Claude Code reads |
| `children.txt` | The children: name, repository URL, category, and whether the child is frozen |
| `scripts/` | Cloning the children, the check that the ignore files list them, the links to their skills, and making and discarding [task worktrees](#task-worktrees) |
| `tools/` | Developer tools a child installs from home as a pinned git dependency ([`tools/doc-links/CONTEXT.md`](tools/doc-links/CONTEXT.md), [`tools/code-complexity/CONTEXT.md`](tools/code-complexity/CONTEXT.md), [`tools/mutation-testing/CONTEXT.md`](tools/mutation-testing/CONTEXT.md)), and the command that moves the pin ([`tools/home-bump/CONTEXT.md`](tools/home-bump/CONTEXT.md)). Home runs the two gates on these tools itself, with `pnpm test:code-complexity` and `pnpm test:mutation-testing` |
| `configs/` | Configs a child imports from the same dependency ([`configs/cspell/CONTEXT.md`](configs/cspell/CONTEXT.md)) |

## Setup

For a machine with nothing. Needed first: `git` with SSH access to GitHub, Node as in `.nvmrc`, pnpm
(`corepack enable` takes the version from `package.json`), `jq`, an authenticated `gh`, and Claude Code.
The hooks call `jq`, and cleanup asks `gh` whether a branch has landed.

```bash
git clone git@github.com:blockscout/frontend-home.git
cd frontend-home
./scripts/bootstrap.sh         # clones every child in children.txt, beside this README
pnpm install                   # home's own tools
pnpm -C frontend install       # the main clone's child; a task worktree installs its own
pnpm lint:children && pnpm lint:skill-links   # the layout is whole
claude                         # sessions start here, at the home root
```

- **Use a fresh directory**, with a fresh clone of each child inside it. A child clone that already exists
  elsewhere, with its own worktrees, stays where it is and is not moved in.
- **A child's local files** (`frontend/.env.local` and whatever else its `.worktreeinclude` lists) are
  created once in the main clone's child. Every task worktree gets a copy from there.
- **The first session asks to approve the `playwright` MCP server** from `.mcp.json`. Cursor asks for the
  three servers in `.cursor/mcp.json`: `chakra-ui`, `next-devtools` and `playwright`.
- **The children's skills are already there**: the links in `.agents/skills/` are committed and resolve
  once the child is cloned ([Children](#children)). A child's own instructions and rules load when a file
  inside it is read.

The hooks in `.claude/settings.json` then do the rest:

| When | What happens |
|---|---|
| Session start | Every child is fetched; proven task worktrees idle for three days are removed and the others reported ([Cleanup](#cleanup)) |
| A worktree is asked for (`--worktree`, mid-session, an isolated subagent) | A [task worktree](#task-worktrees) is made with every child inside, each detached, or reopened as it is |
| First command in a task worktree that needs dependencies | They are installed in the home worktree and in each child inside it |
| A worktree-isolated subagent starts | It is told to read the always-loaded instructions of each child inside |
| A worktree is removed at exit or left mid-session | The whole task worktree is retired, when proven |

Phase 1 runs with a log of every miss: a missing skill, a command run in the wrong directory, a stale
worktree. It is kept in [`phase-1-log.md`](phase-1-log.md).

## Children

`scripts/bootstrap.sh` clones every child in `children.txt` that is missing, beside this README. A child
already present is left as it is.

Each child has a category, `product` or `tooling`, and may be `frozen`. The header of `children.txt` has the
format, and [`.agents/AGENTS.md`](.agents/AGENTS.md#a-frozen-child) says what a session does differently in
a frozen child. A frozen child is cloned, fetched and checked like any other.

Each child is listed in two ignore files: `.gitignore` keeps it out of home's history, and `.ignore` lets a
search from the home root reach it. `pnpm lint:children` fails when either file disagrees with
`children.txt`.

A child's skills reach a home session through committed symlinks in `.agents/skills/`.
`scripts/skill-links.sh` writes them and `pnpm lint:skill-links` checks them
([`.agents/README.md`](.agents/README.md#child-skills)).

To add a child, or see what an added child lacks, run `/add-child <name> <url> <category>`
([`.agents/skills/add-child/SKILL.md`](.agents/skills/add-child/SKILL.md)).

## Task worktrees

A **task worktree** is a home worktree with a worktree of every child inside it, at
`.claude/worktrees/<name>`. It mirrors the home layout, so every relative path, skill and rule works in it
unchanged. The name is the developer's label for the session. It picks no child and no branch:

```bash
claude --worktree sidebar-fix   # every cloned child inside, each detached
```

The worktree holds every child that is cloned in the checkout the session runs in, each detached. That
checkout decides the commit a child is at:

| The session runs in | Each child is at |
|---|---|
| The main clone | its remote main branch, fetched when the worktree is made. A fetch that fails is not an error |
| A task worktree | the commit its copy in that worktree is on |

A worktree entered mid-session and a worktree-isolated subagent go through the same hook. A subagent's
worktree is made from inside its session's worktree, so it gets the commits of that session.

- **The same name reopens the worktree as it is**, with its branches untouched. A child it lost comes back
  detached, and its branch is still in the child's repository.
- **A child gets a branch when work starts in it.** For a task, the skills cut it
  ([`branches.md`](.agents/reference/tasks/branches.md#cut-the-branches)). For work with no issue, the agent
  cuts a branch named as the worktree, from the commit the child is at.
- **One form of name is taken.** `<repository>-issue-<number>` is a task's branch in another repository, so a
  worktree of that name would read as a task.
- **The home worktree is on a branch named as the worktree**, cut from the home commit the session is on.
  That branch only holds the worktree and never gets a pull request.
- **A task on home itself** moves the home worktree to its own branch, `issue-<number>`, and that one gets the
  pull request. The branch named as the worktree is left behind until [Cleanup](#cleanup).
- **A session in a task worktree runs that worktree's copy of the settings and hooks**, as of the home
  commit it was cut from. A hook fix reaches an existing worktree only by merging it into the worktree's
  home branch.
- **The hooks find home from their own location**, never from `CLAUDE_PROJECT_DIR` or the working
  directory, and clear inherited git variables before calling git in another repository.
  `pnpm test:hooks` runs the script and the creation and cleanup hooks against scratch repositories.
- Dependencies are not installed at creation. The first command that needs them installs them, in the
  home worktree and in each child inside it.

### From a script

`scripts/task-worktree.sh` makes and discards a task worktree, and the hooks go through it. A caller that
owns the lifecycle of its worktrees calls it too, as Honk does for its workers. The worktree holds exactly
the children given, each as its spec says. The name picks nothing here either:

```bash
./scripts/task-worktree.sh create frontend-run-42 --lock 'run 42' --fetch --home-base origin/main \
  frontend@origin/main frontend-configs:run-42
./scripts/task-worktree.sh discard frontend-run-42
```

| Child spec | The child is |
|---|---|
| `<child>@<ref>` | detached at the ref |
| `<child>:<branch>` | on the branch: the child's own when it has one, the remote's when only the remote has it, otherwise a new one cut from the child's remote main branch |
| `<child>:<branch>:<base>` | on the branch: the child's own when it has one, otherwise a new one cut from the base, with no upstream |

- **`create` prints the worktree path** as the last line of stdout. A child is at `<path>/<child>`.
- **`--lock <reason>`** locks the home worktree and every child in it. [Cleanup](#cleanup) keeps a locked
  worktree, however long it is idle. Without a lock, a worktree whose children are detached at a landed
  commit is proven, and goes after three idle days.
- **`--fetch`** fetches `origin` in every repository a new worktree is cut from. A fetch that fails is not
  an error.
- **`--home-base <ref>`** is the commit the home branch is cut from. The default is the main clone's HEAD,
  so without it a worktree gets the home branch that happens to be checked out there.
- **Everything that can be refused is refused before the first worktree is made.** A failure after that
  leaves what was made: run `create` again to complete it, or `discard` to remove it.
- **`discard` asks nothing.** Locks, uncommitted changes and commits that have not landed go with the
  worktree, and so does each branch it was on, except a repository's main branch. stderr names the commit
  each one was at. A name with no worktree is not an error. The home branch named as the worktree is the
  one exception to asking nothing: [Cleanup](#cleanup) says when it goes.

The header of the script has the rest.

### Cleanup

A task worktree is retired as a whole: the child worktrees, their branches, the home worktree and its
branch. `.claude/hooks/worktree-cleanup.sh` decides it, and only for a worktree that is **proven**: nothing
uncommitted in home or in a child, the home worktree's commit on another home branch or the head of a
merged home pull request, and every child branch landed. The hook's header has the proofs. Anything
unproven is left whole, and so is a locked worktree.

A task on home leaves the home branch named as the worktree behind, with nothing on it. That branch goes
with the worktree, in every case below, when another home branch holds its commit. One that alone holds a
commit stays, and the worktree is retired all the same.

- **At session start** every proven worktree that has been idle for three days is removed, and the rest
  are listed with the reason each one stays. This runs in sessions started in the main home clone, not in
  a task worktree. `.claude/hooks/worktree-cleanup.sh prune --report < /dev/null` lists without removing.
- **At an interactive exit**, or when Claude leaves a worktree mid-session, the same proof decides with no
  idle window. Claude Code only looks for changes in the home worktree and can remove without asking, so
  the hook is the last check. An unproven worktree stays even when removal was chosen at the prompt.
- **A subagent's worktree** is never removed by Claude Code. The session-start pass is what retires it.
- To discard an unproven worktree, run `./scripts/task-worktree.sh discard <name>` from the main clone
  ([From a script](#from-a-script)).

## Writing a shared file

A shared skill or rule is read while working in a child, the active child that `.agents/AGENTS.md` defines:

- Refer to another shared file by relative path (`./adr.md`).
- Refer to a file the child owns by its path from the child's root (`.agents/GLOSSARY.md`). It resolves in
  the active child, and `pnpm lint:doc-links` looks for it in every child.
- Name a file in home itself as home's (home's `children.txt`).
