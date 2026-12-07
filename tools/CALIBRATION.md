# Home's own gates — the calibration record

Home runs the code-complexity gate and the mutation-testing gate on its own tools, as a consumer of
itself. This is the record behind the numbers in `code-complexity.config.json` and
`mutation-testing.config.json` at the home root. The procedure is `./code-complexity/docs/CALIBRATION.md`.
Read both before changing a number.

Home differs from a child in two ways:

- **The gates run from home's own build, not through a pin.** `pnpm test:code-complexity` and
  `pnpm test:mutation-testing` rebuild the tools first, so a pull request is judged by its own version of
  the gate.
- **The scope is `tools/` only.** The shell tools and the hooks have their own tests and are not scored.

## The caps of the code-complexity gate

Measured on 2026-12-07, on 365 functions. All of them are `behavior`: home has no JSX.

| Cap | Value | Found as |
| --- | --- | --- |
| `maxCognitiveBehavior` | 15 | a gap |
| `maxCognitiveJsx` | 15 | not calibrated: there is nothing to measure. It repeats the behavior cap because the config needs a value. Calibrate it when home gets its first JSX file |
| `maxCrap` | 30 | a gap |

### Cognitive, 15

361 functions scored 0 to 10, none scored 11 to 15, and four scored above: 16, 16, 18 and 20. The cap is
the upper edge of the gap. Any value from 10 to 15 fires on the same four.

| Function, as measured | Score | Shape |
| --- | --- | --- |
| `collectMarkdown` in `doc-links/surface.ts` | 16 | nesting-driven: an `if` at depth 3 |
| `applyUniversal` in `code-complexity/measure/complexity.ts` | 18 | nesting-driven: an `if` at depth 2 worth 5 |
| `visit` in `code-complexity/measure/complexity.ts` | 16 | flat: seven recursive calls at +1 each |
| `inferName` in `code-complexity/measure/complexity.ts` | 20 | flat breadth, nesting 1 |

**The cap does not separate nested from flat here, and no cap would.** The highest score is flat and the
most nested function is the lowest of the four. The gap is the only break in the distribution, so the cap
sits there and takes the two flat functions with it. All four were decomposed in the pull request that
added the gate. The highest score after it is 10.

- **One step tighter, 9:** also fires on `applyArg` in `cli/flags.ts`, 10, a flat chain of `if`s at
  nesting 1. A wrong catch.
- **One step looser, 16:** clears `collectMarkdown`, the one function nested three deep. A wrong miss.
- **Anchors:** none were named. The four functions above are the ones the cap was set to catch.

### CRAP, 30

The scores ran up to 20, then 30.0, 30.1 and 42, with nothing from 21 to 29. A function with no coverage
scores `CX² + CX`, so the cap reads as: an untested function may have a cyclomatic complexity of 5 at most.

The cap fired on two functions, both the `main` of a command: `code-complexity/cli.ts` at 42 with 0%
covered, and `mutation-testing/cli.ts` at 30.1 with 13%. Both got specs. The highest score after is 20.

- **One step tighter, 20:** also fires on `resolveCoverage` in `code-complexity/cli.ts`, 30.0, a
  three-way `switch` no spec reaches.
- **One step looser, 42:** fires on nothing, and lets an untested function of complexity 6 through.

## The numbers of the mutation-testing gate

| Key | Value | Why |
| --- | --- | --- |
| `budgetMinutes` | 5 | A full run of every eligible file took 53 seconds on a laptop: 33 files, 995 mutants. A diff run of two files took 10 seconds. Neither is measured in CI yet |
| `timeoutMs` | 10000 | Twice vitest's default test timeout of 5 seconds, which home's specs keep |
| `ignorePatterns` | an allowlist | see below |

The job timeout in the checks workflow is 10 minutes, above the budget, so an expired run still prints
its truncation report.

**The sandbox is an allowlist.** Stryker copies the project into its sandbox, and home holds the children
and the task worktrees, each with a `node_modules` of its own. The list ignores everything and lets back in
`tools/`, `package.json`, `tsconfig.json` and the vitest config. A child added to `children.txt` then stays
out with no edit here. A spec that reads a file outside the list passes under vitest and fails under
Stryker only: add the path to the list.

**The full run is not clean.** On 2026-12-07 it left 101 survivors and 138 mutants without coverage, a
score of 76%. The gate is diff-scoped, so a survivor counts when its line is changed.

## What home does not run

The ESLint rule for suppressions, `./mutation-testing/eslint/well-formed-disable.mjs`. Home has no ESLint
config, and the rule would need a TypeScript parser among home's development dependencies, which every
consumer installs to build home. A suppression in home is checked in review, against
`./mutation-testing/docs/SUPPRESSING.md`.
