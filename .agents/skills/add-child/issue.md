# The onboarding issue

One issue in the child holds the state of an onboarding between runs: the state of each section, the
inventory, and what the developer decided. Run every `gh` command here from `<name>/`.

## Find it

```bash
gh issue list --state all --search 'in:title "Onboard to the home repo"' --json number,title,state,url
```

No result means no run has opened one. A closed one means the child was onboarded: a new run reports gaps
against it and reopens it only when the developer takes a section.

## Open it

Open it when `SKILL.md` [opens or updates the issue](./SKILL.md#5-open-or-update-the-onboarding-issue), after
the developer has answered. Write the body to a file and pass it with `--body-file`.

Title: `Onboard to the home repo`

```md
Onboarding this repository to [the home repo](https://github.com/blockscout/frontend-home) as the child
`<name>`, with home's `add-child` skill. This issue holds the state between runs.

## Sections

| # | Section | State | Where |
|---|---|---|---|
| 1 | Prerequisites | done | |
| 2 | Home side | done | blockscout/frontend-home#NN |
| 3 | Inventory | not applicable: no agent setup before onboarding | |
| 4 | The pin | missing | |
| 5 | Tools and gates | missing: cspell, code-complexity. Not applicable: mutation-testing (no unit tests) | |
| 6 | Agent setup | deferred | #NN |
| 7 | Final check | missing | |

## Inventory

| File | Kind | Decision | Carried out |
|---|---|---|---|

## Decisions

- YYYY-MM-DD: the decision, who made it, and the reason.
```

Leave the inventory heading out when section 3 is not applicable.

## Keep it current

Rewrite the body whenever a state changes: after [the developer answers](./SKILL.md#4-ask-the-developer),
after [each section that is done](./SKILL.md#6-do-the-sections-in-order), after the final check. Add a line
under "Decisions" for each answer the developer gives. The next run reads the reasons from there and does not
ask again.

## A split onboarding

When the developer defers a section, the issue becomes the parent. Each deferred section gets one sub-issue:

```bash
gh issue create --parent <N> --title "Onboarding: <section>" --body-file <file>
```

The body lists the section's `missing` items from the assessment, each with its owner document. Put the
sub-issue's number in the "Where" column.

When the developer defers no section, open no sub-issue. The issue still closes only as [below](#close-it).

## A blocker

An unmet prerequisite gets its own issue, and the onboarding issue is blocked by it:

```bash
gh issue create --title "Step 0: <what must happen>" --body-file <file>
gh issue edit <N> --add-blocked-by <blocker>
```

The body says what is unmet, what it blocks, and why home needs it. Mark each sub-issue of a blocked
section as blocked by it too.

## Close it

Only [the final check](./SKILL.md#7-run-the-final-check) closes it, once it passes. Every pull request of the
onboarding links it with `Part of #N`, or `Part of <owner>/<repo>#N` from home, and never with a closing
keyword.
