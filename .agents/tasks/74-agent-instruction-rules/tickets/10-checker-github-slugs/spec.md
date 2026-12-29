# 10 — The doc-link checker expects the anchor GitHub gives a heading

| | |
| --- | --- |
| Parent spec | [`../../spec.md`](../../spec.md), ticket 10 of #74 |
| Repository | frontend-home |
| Blocked by | none |

## What to build

The checker computes the anchor of a heading as GitHub does. Today the two differ, so a link to some headings
either passes the check and is dead on GitHub, or works on GitHub and fails the check. Ticket 04 found it:
see [The checker and a heading with a dash](../04-audit-core-documents/notes.md#the-checker-and-a-heading-with-a-dash).

The checker differs from GitHub in four ways, and this ticket closes each:

| | Heading | GitHub | The checker today |
| --- | --- | --- | --- |
| Each space is one hyphen | `Step 5 — Close` | `step-5--close` | `step-5-close` |
| | `Data & API` | `data--api` | `data-api` |
| A hyphen at either end stays | `🚀 New Features` | `-new-features` | `new-features` |
| | `` `?.` and `??` are not counted `` | `-and--are-not-counted` | `and-are-not-counted` |
| A letter outside ASCII stays | `A naïve reader` | `a-naïve-reader` | `a-nave-reader` |
| A line inside a fenced block is no heading | `## Decision` in a fence | no anchor | `decision` |

This is requirement 13 of the spec. Tickets 05 to 07 rely on it: they turn a step number of another file into
an anchor link, and about 60 headings of home's skills are "Step N — …".

## Acceptance criteria

- [ ] Each space of a heading gives one hyphen, so a dash or an ampersand between two words gives two.
- [ ] A hyphen at the start or the end of an anchor stays.
- [ ] A letter outside ASCII stays in the anchor.
- [ ] A line that starts with `#` inside a fenced block gives no anchor: a link to it is reported.
- [ ] The specs of `tools/doc-links/` cover the four cases above. The case `'Data & API'` expects `data--api`.
- [ ] Each heading in the specs has the anchor that GitHub's rendering gives it. This ticket's `notes.md` names
      the file each one was read from.
- [ ] The glossary's entries Touchpoint and Spec deviation link to `#step-5--close` of `implement-ticket`'s
      `SKILL.md`.
- [ ] `pnpm lint:doc-links` passes in home. An anchor link of home that the new anchors report is fixed in the
      file that holds it.
- [ ] `pnpm lint:tsc`, `pnpm test tools/doc-links`, `pnpm test:code-complexity` and
      `pnpm test:mutation-testing` pass.

## Details

- The anchor of a heading comes from `slugify` of `tools/doc-links/resolve.ts`, and the headings of a file
  from `headingSlugs` beside it. `withoutFences` of `tools/doc-links/strip.ts` already blanks a fenced block.
- **No new dependency.** `github-slugger` is the reference implementation, and a package a tool needs at run
  time is a peer dependency of every child: see `.agents/adr/0002-one-home-package-for-every-tool.md`.
- **GitHub's side** is read as ticket 04 read it: the rendered file, through
  `gh api repos/<owner>/<repo>/contents/<path> -H "Accept: application/vnd.github.html"`. Read so far:
  - `Step 5 — Close`, by ticket 04, from `.agents/skills/implement-ticket/SKILL.md` of home.
  - `🚀 New Features`, on 2026-12-29, from `tools/release/notes-template.md` of `frontend`.
  - `` `?.` and `??` are not counted ``, on 2026-12-29, from `tools/code-complexity/docs/MODEL.md` of home.
  - An ampersand, on 2026-12-29: `Team & Slack directory` of `.agents/reference/TEAM.md` gives
    `team--slack-directory`. `Data & API` itself was not read.
  - `A naïve reader` was not read: read one such heading before it goes in the specs.
- **No link is expected to break.** On 2026-12-29 no anchor link of home or of a child passed the check and
  missed GitHub's anchor. 90 headings of home get another anchor, 79 of them under `.agents/`.
- **Not matched, and left so:**
  - The number GitHub adds to a repeated heading: `#people-1` in `.agents/reference/TEAM.md`. The anchor
    names a position, as a step number does, and no document links to one.
  - Inline markup in a heading, such as `*and*` or a link. It takes a markdown parser, and no document links
    to such a heading.
- An anchor link that the new anchors report in a file of a child is not fixed here. Record it in this
  ticket's `notes.md`, with the file and the line.
- `tools/doc-links/CONTEXT.md` is edited only if a line of it becomes false.

## Leaf worklist

- [ ] 1 `[agent]` Compute the anchor as GitHub does and skip a fenced block, with the specs
- [ ] 2 `[agent]` Give the two glossary entries their anchor, and fix the links of home the check reports
- [ ] 3 `[agent]` Run the complexity gate and the mutation gate, and strengthen the specs they fail
