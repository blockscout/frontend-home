# 01 — The doc-link checker resolves in-page anchors

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 01 of #74 |
| Repository | frontend-home |
| Blocked by | none |

## What to build

A link whose target is only an anchor, such as `[the pause](#the-pause)`, is checked against the headings of
the file it is written in. A link that matches no heading there is reported, as a link to a missing heading of
another file already is. Today the checker skips such a link.

This is requirement 13 of the spec. The audit tickets rely on it: an anchor link they write inside a file is
then proven by `pnpm lint:doc-links`.

## Acceptance criteria

- [x] An in-page anchor link that matches a heading of its own file gives no finding.
- [x] An in-page anchor link that matches no heading of its own file gives one finding. Its message tells an
      in-page anchor from an anchor in another file.
- [x] A file reached through a symlink is checked against its own headings.
- [x] The specs of `tools/doc-links/` cover the three cases above.
- [x] `pnpm lint:doc-links` passes in home. An in-page anchor of home that the new check reports is fixed in
      the file that holds it.
- [x] `pnpm lint:tsc`, `pnpm test tools/doc-links`, `pnpm test:code-complexity` and
      `pnpm test:mutation-testing` pass.

## Details

- The skip is in `checkLink` of `tools/doc-links/check.ts`. The headings of a file come from `headingSlugs`
  of `tools/doc-links/resolve.ts`.
- `tools/doc-links/CONTEXT.md` is edited only if a line of it becomes false.
- An in-page anchor that the check reports in a file of a child is not fixed here. Record it in this ticket's
  `notes.md`, with the file and the line.

## Leaf worklist

- [x] 1 `[agent]` Check an in-page anchor link in the checker, with its specs
- [x] 2 `[agent]` Fix the in-page anchors of home that the check reports
- [x] 3 `[agent]` Run the complexity gate and the mutation gate, and strengthen the specs they fail
