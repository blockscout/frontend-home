# Mutation testing — running it

`pnpm test:mutation-testing --help` lists the flags. This page covers what they do not: the config file, run cost, limits, CI behavior, and what Stryker needs from a consumer to boot.

## The config file

`mutation-testing.config.json` sits at the consumer's root, beside `code-complexity.config.json`. An unknown key is an error.

| Key | Required | What it sets |
| --- | --- | --- |
| `budgetMinutes` | yes | The wall-clock bound of a run. `--budget` overrides it. See "What a run costs" |
| `timeoutMs` | yes | Stryker's per-mutant timeout. It has to exceed the consumer's vitest test timeout. See "Determinism" |
| `vitestConfig` | no | The vitest config Stryker runs. Without it Stryker takes the consumer's default one |
| `ignorePatterns` | no | What stays out of Stryker's sandbox, in Stryker's own pattern syntax. See "The sandbox" |
| `dryRunTimeoutMinutes` | no | Stryker's limit on the initial test run. Without it Stryker's default applies |

The scope roots and the base ref are read from `code-complexity.config.json`, so the two gates select alike.

## What a new consumer sets up

- **The three Stryker packages** as its own dev dependencies: `@stryker-mutator/core`, `@stryker-mutator/api` and `@stryker-mutator/vitest-runner`, in the range home's `package.json` names as peers.
- **`code-complexity.config.json`**, when it does not run the complexity gate yet.
- **`mutation-testing.config.json`**, and a package script that calls `mutation-testing`.
- **One `.gitignore` line** for `.mutation-testing/`.
- **The ESLint rule** from `frontend-home/mutation-testing/eslint`, added to its ESLint config (`./SUPPRESSING.md`).
- **A CI job**, as "In CI" describes.

## What a run costs

Runtime follows **import-graph centrality, not mutant count**. Stryker's dry run executes everything related to mutated code. Measured on `frontend`: five leaf utilities with 140 mutants finished in 10 seconds, while one 28-mutant file imported across the app took 70. Diff size predicts nothing.

Runs are therefore bounded by wall clock, not mutant count. A count limit would need to track Stryker's generator and still would not predict runtime.

Central changes are the cases worth expecting. If a run truncates:

- narrow it — a focused run on one file answers the same question for that file;
- or raise `--budget` and let it finish.

**A truncated run is not a pass.** Its table covers only reached mutants and reports the selection completed. CI also adds a warning annotation because a green job is easy to overlook. Its findings are real; unreached mutants remain unknown.

## Determinism

Runs over an unchanged tree must produce identical counts; otherwise survivors become debatable instead of actionable. Two things ensure this:

- static mutants are ignored, because whether they are killed depends on module load order across the suite. The engine fixes this;
- the per-mutant timeout exceeds Vitest's, to prevent slow machines scoring timeouts as kills and fast machines as survivals. The consumer sets `timeoutMs` to keep this true.

A consumer with specs that mount whole pages without asserting behaviour excludes them in the vitest config it names in `vitestConfig`. Every mutant such a spec kills is killed incidentally, and they dominate the runtime.

`--changed` scores the diff of the directory the command runs in, which is the consumer's package root.

## Output on disk

Everything a run writes is in `.mutation-testing/` at the consumer's root: the reports, Stryker's per-run sandbox, the generated Stryker configuration and the lock. A complete local run prints the HTML report location; use it to see a mutant's actual diff, which the terminal report omits. A CI run does not print it: the runner's workspace is gone by the time anyone reads the log.

The key failure mode is mistaking a stale report for a fresh one. That is why each run clears previous output before starting, not after finishing.

## One run per checkout

The report files and the sandbox are shared, so a second run started in the same checkout would wipe the first's output mid-write and leave both reading each other's results. A run therefore holds a lock file in the output folder for its whole duration, and a second run refuses to start — exit 1, naming the holder's pid, start time and selection. It does not wait. Parallel runs belong in separate worktrees, each with its own checkout.

A run killed outright leaves its lock behind; the next run finds the pid dead, says so, and takes over. CI never meets the lock: one job is one checkout.

## In CI

The gate runs diff-scoped against the base branch, on pull requests only. Two details:

- **Its own job, not a unit-test step.** It cannot reuse that job's artifacts because Stryker drives Vitest once per mutant.
- **Chained after the unit-test job.** If the suite is red, Stryker aborts during its dry run, making the error look like a tooling failure rather than the failing test. Job ordering ensures the honest message appears first.

Set the job timeout above the run's wall-clock budget, so an expired run can still print its truncation report instead of being killed mid-write.

### Where a CI run's output lands

A job log is a poor place to read a result from — it opens below checkout and install output, and Stryker narrates its own run on top of that. So the report reaches a reviewer three ways, none of which requires reading the log:

- the **job summary** on the run page carries the whole report, score table included;
- each survivor is an **`::error` annotation on the diff line** it was found on;
- a truncated run adds a **`::warning`**, because a green run is easy to overlook.

For the summary to be readable, the vitest config of the run has to name a reporter: Vitest otherwise adds its own github-actions reporter under CI, which writes a job-summary block per test run — and Stryker ends one test run per mutant.

## What Stryker needs from the consumer

Two integration issues are easy to misdiagnose:

- **"No TestRunner plugins were loaded"** looks like a missing dependency. The engine names the Vitest runner in the generated configuration, because Stryker discovers plugins by globbing its own `node_modules` scope, which pnpm's isolated layout prevents. The error then means the consumer does not have `@stryker-mutator/vitest-runner` as its own dev dependency.
- **The sandbox.** Stryker copies the project into a per-run sandbox. `ignorePatterns` keeps out what breaks or bloats the copy, such as symlinks under agent worktree directories. Written as an allowlist, it is also what a test can read from inside the sandbox: a path a test reads that is missing from the list fails only under Stryker, never under plain vitest. The engine appends the output folder to the list itself.
