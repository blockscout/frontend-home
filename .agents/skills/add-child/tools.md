# The pin, the tools and the gates

Sections 4 and 5 of `add-child`. Each item names the home document that owns it. Read that document before
doing the item. This file holds the condition, the done test, and what no other document says.

## Section 4: the pin

Applies when the child takes any tool or config of section 5.

Owner: `tools/home-bump/CONTEXT.md`. It says why the pin is written twice, which commit to pin, and that
the first pin is written by hand.

**Done when**, in the child:

- `frontend-home` is a dev dependency pinned by commit, and `allowBuilds` names the same commit.
- `home:bump` is among the scripts.
- `pnpm install --frozen-lockfile` passes.
- Each place that sets the child's Node asks for a version that `engines.node` of home's `package.json`
  accepts: its `.nvmrc`, its `engines` or `devEngines`, its CI workflows, its Docker image.
- The child's TypeScript is in the range of home's `peerDependencies`.

What the owner does not say:

- **Every install fetches home from GitHub and compiles it.** That includes a Docker stage or a CI job
  that installs dev dependencies.

## Section 5: tools and gates

Each tool applies on its own condition. Where the condition says "the person decides", the state is
`undecided` until they do.

| Tool | Applies when | Owner |
|---|---|---|
| The cspell base config | the person decides | `configs/cspell/CONTEXT.md` |
| `doc-links` | section 6 applies, or the child has a `CONTEXT.md` | `tools/doc-links/CONTEXT.md` |
| `code-complexity` | the child has TypeScript source | `tools/code-complexity/docs/RUNNING.md` for the config, `tools/code-complexity/docs/CALIBRATION.md` for the caps |
| `mutation-testing` | the child has Vitest unit tests | `tools/mutation-testing/docs/RUNNING.md`, "What a new consumer sets up" |
| Specs named `X.spec.ts` | the child has unit tests and takes either gate | `tools/mutation-testing/docs/SCOPE.md` |
| The Checks workflow | the child takes any tool | `.agents/skills/review-loop/SKILL.md` |

**Done when**, for each tool that applies:

- **cspell.** The child has `cspell` as its own dev dependency. Its `cspell.jsonc` imports the base and
  sets `gitignoreRoot`. Its `lint:cspell` script fails a run that checks no files. A pre-commit hook, when
  the child has one, checks the staged files and allows an empty run.
- **`doc-links`.** A `lint:doc-links` script calls it, and it passes.
- **`code-complexity`.** The config is at the child's root, with caps derived from the child's own
  distribution. The evidence for each cap is in the pull request description. A child without Vitest sets
  `"coverage": false`.
- **`mutation-testing`.** Every item of the owner's list is in place.
- **Spec names.** This prints nothing:

  ```bash
  git -C <name> ls-files -- '*.test.ts' '*.test.tsx'
  ```

- **The Checks workflow.** The child's `.github/workflows/checks.yml` is named `Checks` and runs on pull
  requests. It runs every tool the child takes. Each gate is scoped to what the pull request changes.

What the owners do not say:

- **A `*.test.ts` file is invisible three times.** Home's `tests-unit` rule does not load for it, and
  neither gate pairs it with its source. The rename is part of onboarding.
- **`review-loop` finds the workflow by its file name.** A child with `checks.yaml`, or with its checks
  spread over several workflows, has no run for the loop to wait on.
- **Another export is taken with first use.** `frontend-home/cli` and whatever else home's `package.json`
  exports need no onboarding step.
