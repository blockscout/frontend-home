# Home's own gates

Home runs the code-complexity gate and the mutation-testing gate on its own tools, as a consumer of
itself. This is the record behind the numbers in `code-complexity.config.json` and
`mutation-testing.config.json` at the home root. The procedure is `./code-complexity/docs/CALIBRATION.md`.
Read both before changing a number.

Home differs from a child in two ways:

- **The gates run from home's own build, not through a pin.** `pnpm test:code-complexity` and
  `pnpm test:mutation-testing` rebuild the tools first, so a pull request is judged by its own version of
  the gate.
- **The scope is `tools/` only.** The shell tools and the hooks have their own tests and are not scored.

## What home does not run

The ESLint rule for suppressions, `./mutation-testing/eslint/well-formed-disable.mjs`. Home has no ESLint
config, and the rule would need a TypeScript parser among home's development dependencies, which every
consumer installs to build home.
