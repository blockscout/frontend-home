# Mutation testing — context

A gate on **assertion strength**. It changes a line of code, reruns the specs, and checks whether any test notices. Coverage shows that a line executed; a surviving mutant shows that no test asserted its behavior.

A consumer installs home as a pinned git dependency and gets the `mutation-testing` command, wired to a package script (`pnpm test:mutation-testing`). The budget and the Stryker settings are the consumer's, in `mutation-testing.config.json` at its root. The scope and the base ref are the complexity gate's, in `code-complexity.config.json` beside it.

## Where to look

| Question | Answer |
| --- | --- |
| The gate failed. What do I change? | the next section |
| How do I run it? What do the flags do? | `pnpm test:mutation-testing --help` |
| What goes in the config file? What does a new consumer set up? | `./docs/RUNNING.md` |
| Why was my file or line never mutated? | `./docs/SCOPE.md` |
| Why only five mutator classes? Why no score threshold? | `./docs/SCOPE.md` |
| May I suppress a mutant? | `./docs/SUPPRESSING.md` |
| Why is a run slow or truncated? | `./docs/RUNNING.md` |
| Why did my run refuse to start? | `./docs/RUNNING.md` |
| Where does the run write its output? | `./docs/RUNNING.md` |
| Why does a test pass under vitest and fail under Stryker? | `./docs/RUNNING.md` |
| Why one home package for every tool? | `.agents/adr/0002-one-home-package-for-every-tool.md` |
| Which file implements each part? | the file map below |

## The gate failed — what now

Reproduce the failure for your file:

```bash
pnpm test:mutation-testing path/to/your/file.ts
```

This mutates the entire file, while CI mutates only changed lines. A focused run may therefore find survivors that do not affect the gate. Only mutants on your diff are gating.

**`SURVIVED` — the failure.** The mutator name describes the change, such as forcing a condition to a constant, changing `<` to `<=`, `&&` to `||`, or `+` to `-`. Ask what behavior the change affects and assert on it.

Valid outcomes:

- the test checks the wrong thing — **add the missing assertion**;
- the branch is dead and deleting it costs nothing — **delete the redundant branch, guard, or operand**;
- the branch has a job besides the one the mutant changed — **suppress the mutant** according to `./docs/SUPPRESSING.md`.

The last two both mean "no observable difference", so ask what else the code is doing. Narrowing a type,
satisfying a lint rule, and holding an invariant the runtime already guarantees all count as a job. Code
with one stays and gets a suppression. Only code with none gets deleted.

A test that only executes the line does not kill the mutant. Mutation testing checks assertions, not just coverage.

**A survivor is not a reason to restructure working code.** If satisfying the gate means moving a hook,
splitting a component, or reshaping a signature, the wrong outcome was chosen. Go back and pick again.
Watch for the fix that drops the file to zero mutants: `behavior` code moved into a `jsx` render body
stops being mutated at all (`./docs/SCOPE.md`), so the survivor disappears without anything being tested.

**`NO COVERAGE` — not this gate's finding.** No test reached the line. The CRAP gate (`../code-complexity/CONTEXT.md`) already reports this as insufficient coverage. It appears here as a count and never fails the run.

**`Run TRUNCATED`** — the wall-clock budget expired, so the results cover only part of the selection. A green result is not a pass, and a run that tested nothing at all fails. See `./docs/RUNNING.md`.

## What an editor here must keep true

- **Nothing tuned on one consumer sits in the engine.** The budget and the per-mutant timeout have no default. A default added for them would bound a second consumer's run by the first one's numbers.
- **The engine writes the Stryker configuration, and the consumer never does.** The reporters, the output paths and the sandbox are read back by the engine's own code. The mutator set and `ignoreStatic` define what the gate measures (`./docs/SCOPE.md`, `./docs/RUNNING.md`). A consumer key for any of them would let one repository run a different gate under the same name.
- **The scope and the base ref come from `code-complexity.config.json`.** The two gates of a consumer then select alike, and `KIND` in a complexity report agrees with what is mutable here. A consumer has no mutation-testing gate without that file.
- **Stryker is the consumer's.** The three `@stryker-mutator` packages are optional peer dependencies, so a consumer without the gate installs none. The reporter plugin is loaded from home's build and imports `@stryker-mutator/api`, which resolves only because that package is a declared peer.
- **The vitest config of the run is the consumer's**, named in `vitestConfig`. Home ships none.
- **The ESLint rule is a library export**, `frontend-home/mutation-testing/eslint`. It ships as written, with no build step, so it stays plain JavaScript with a hand-written declaration file beside it.
- **Every consumer install runs the build**, the Docker image's too. A measurable addition to `prepare` is checked against the budget in `.agents/adr/0002-one-home-package-for-every-tool.md`.

## File map

The process has four stages: **select** files and lines → **run** Stryker → **read** the results → **render** the output.

### Root

- `./index.ts` — the `bin` entry of the command
- `./cli.ts` — CLI flags over the two configs, stage order, and exit code; the flag mechanics live in `../cli/flags.ts`
- `./config.ts` — reads and validates the consumer's config file; the paths of everything a run writes
- `./tsconfig.json` — the build into `dist`, which is git-ignored

### `select/`

- `./select/files.ts` — selection modes, eligibility, and empty-run exits
- `./select/ranges.ts` — eligible lines and exclusions

These reuse the Git plumbing of `../cli/diff.ts`, and the scope rule, the co-located spec test and the function classification of `../code-complexity/`.

### `stryker/`

- `./stryker/config.ts` — the Stryker configuration of a run: the fixed settings, and the consumer's passed through
- `./stryker/invoke.ts` — runs, limits, and stops Stryker without orphaned processes
- `./stryker/lock.ts` — one run per checkout
- `./stryker/streaming-reporter.mts` — preserves results from interrupted runs
- `./stryker/stream.ts` — reads streamed results
- `./stryker/results.ts` — selects complete or truncated results
- `./stryker/report.ts` — report structure, scores, findings, and failure conditions

### `render/`

- `./render/table.ts` — per-file score table
- `./render/findings.ts` — survivors and no-coverage findings
- `./render/truncation.ts` — partial-run warning
- `./render/github.ts` — PR diff annotations

### `eslint/`

- `./eslint/well-formed-disable.mjs` — enforces the suppression policy defined in `./docs/SUPPRESSING.md`
