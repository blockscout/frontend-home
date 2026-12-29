# Notes — 10

<!-- cspell:ignore dont depuración jlevy Flet -->

## Where each heading of the specs was read

Every heading that `resolve.spec.ts` and `check.spec.ts` give an anchor has the anchor of GitHub's rendering.
Each was read on 2026-12-29 from the default branch of its repository, through
`gh api repos/<owner>/<repo>/contents/<path> -H "Accept: application/vnd.github.html"`.

| Heading | GitHub's anchor | Repository | File |
| --- | --- | --- | --- |
| `What earns a line` | `what-earns-a-line` | home | `.agents/rules/docs.md` |
| `Documenting the code` | `documenting-the-code` | home | `.agents/rules/docs.md` |
| `The gotcha test` | `the-gotcha-test` | home | `.agents/rules/docs.md` |
| `Gotchas (these bit us; don't re-learn them)` | `gotchas-these-bit-us-dont-re-learn-them` | home | `tools/doc-links/CONTEXT.md` |
| `Step 5 — Close` | `step-5--close` | home | `.agents/skills/implement-ticket/SKILL.md` |
| `Data & API` | `data--api` | home | `.agents/skills/to-spec/spec-template.md` |
| `` `?.` and `??` are not counted `` | `-and--are-not-counted` | home | `tools/code-complexity/docs/MODEL.md` |
| `The pause` | `the-pause` | home | `.agents/skills/finalize-task/land-in-order.md` |
| `Template` | `template` | home | `.agents/rules/adr.md` |
| `Optional sections` | `optional-sections` | home | `.agents/rules/adr.md` |
| `## Decision`, in a fenced block | none | home | `.agents/rules/adr.md` |
| `🚀 New Features` | `-new-features` | `frontend` | `tools/release/notes-template.md` |
| `🛠️ DX & Tooling` | U+FE0F, then `-dx--tooling` | `frontend` | `tools/release/notes-template.md` |
| `Honk 🪿` | `honk-` | `honk` | `README.md` |
| `` `__dirname` `` | `__dirname` | `nodejs/node` | `doc/api/globals.md` |
| `` Web Workers and `node:worker_threads` `` | `web-workers-and-nodeworker_threads` | `nodejs/node` | `doc/api/globals.md` |
| `Depuración del sistema` | `depuración-del-sistema` | `jlevy/the-art-of-command-line` | `README-es.md` |

`A naïve reader`, the example of the ticket, was not read. The case in the specs is the Spanish heading of the
last row, from a public repository: a search of home's headings found no letter outside ASCII.

The headings the specs had with no file behind them were replaced: `Running pnpm dev` with the command in
backticks, `Gotchas (these bit us)`, `Top` and `Deep One`.

## Which characters stay

The set is read from the generator of `github-slugger`, `script/generate-regex.js` of `Flet/github-slugger`: a
character stays when it is alphabetic, a mark, a decimal number, a connector punctuation such as `_`, a hyphen
or a space. Then each space becomes a hyphen.

**A mark stays**, which the ticket does not list. `🛠️` is U+1F6E0 and the variation selector U+FE0F, a mark.
GitHub drops the first and keeps the second, so the anchor of `🛠️ DX & Tooling` starts with a character that
does not show. The bytes of GitHub's `href` were read: `23 ef b8 8f 2d 64 78`. A spec pins it.

## No link broke

- `pnpm lint:doc-links` in home reported nothing with the new anchors, before and after the two glossary
  entries got theirs.
- Home's build of the checker was run in each child, from the child's root: `frontend`, `autoscout-frontend`,
  `honk`, `frontend-configs` and `app-sdk`. None reported a finding, so no file of a child is recorded here.

## The gates

- `pnpm test:code-complexity` passed.
- `pnpm test:mutation-testing --changed=origin/main` passed: 9 mutants, 9 killed. The developer ruled on ticket
  01 that diff mode is the form to run. The run focused on `tools/doc-links/resolve.ts` passed too: 13 mutants,
  13 killed.
- No spec was strengthened for a gate. The gate mutates no regular expression and no method call, so it has
  no mutant on a line of `slugify`.

## Seen and left

None of these was read on GitHub, and no document of home links to one:

- A block fenced with `~~~`, or with four backticks around a line of three. `withoutFences` handles neither.
- A heading inside an HTML comment.
- A heading that ends with a closing run of `#`.
- An anchor written percent-encoded in a link, such as `%C3%B3` for `ó`.
