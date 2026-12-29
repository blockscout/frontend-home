# gh / GraphQL command reference

The `gh` and GraphQL commands of a review in `pr` mode. Substitute `{owner}`, `{repo}`, `{N}` (PR number),
`{commentId}`. Derive `{owner}/{repo}` once and reuse.

**Run every command here in the child's directory**, as [The child](SKILL.md#the-child) says.

Confirm `gh auth status` succeeds before anything else — follow the `check-github-cli` skill if it does
not. Never authenticate on the developer's behalf.

## Repo & PR discovery

```bash
# owner / repo of the child
gh repo view --json nameWithOwner,owner,name

# PR for the child's current branch. Use `gh pr list`, never `gh pr view`, which exits 1 both when no PR
# exists and when it can't reach GitHub: exit ≠ 0 is a tooling failure that aborts the run, exit 0 with `[]` is
# genuinely no PR — and a `pr`-mode run with no open PR stops there. `--state open` matters: a merged or
# closed PR is not something to review onto. Never wrap the call in `||`.
gh pr list --head "$(git branch --show-current)" --state open \
  --json number,title,url,headRefName,headRefOid,baseRefName,state,isDraft

# head sha, needed as commit_id when posting a review
git rev-parse HEAD
```

## Posting a review (review-changes)

One batched review event per round, whose body is the summary. Write the summary and each comment as
[`output-pr.md`](output-pr.md) says. Build the payload as a file, then:

```bash
gh api -X POST repos/{owner}/{repo}/pulls/{N}/reviews --input review.json
```

```json
{
  "commit_id": "<head sha>",
  "event": "COMMENT",
  "body": "<the summary>",
  "comments": [
    {
      "path": "src/slices/token/pages/Holders.tsx",
      "line": 41,
      "side": "RIGHT",
      "body": "<the finding's comment>"
    }
  ]
}
```

For a multi-line anchor add `start_line` (and `start_side`) alongside `line`.

Findings with no anchor, and a `follow-up` round's rulings on them, are issue comments — posted after the
review event, one comment per round:

```bash
gh api -X POST repos/{owner}/{repo}/issues/{N}/comments -F body=@not-anchorable.md
```

`-F body=@<file>` reads the body from a file; `-f body="…"` mangles a multi-line string.

### Validate every anchor first — the POST is all-or-nothing

A single comment whose `line` is not in the diff returns 422 and **the entire review is discarded**,
silently losing every other comment. So compute the anchorable lines before posting:

```bash
gh api repos/{owner}/{repo}/pulls/{N}/files --paginate \
  --jq '.[] | {path: .filename, patch: .patch}'
```

For each file, walk its `patch`: every `@@ -a,b +c,d @@` header starts a hunk whose RIGHT-side line
numbers run from `c`; added (`+`) and context (` `) lines each advance that counter and are anchorable,
removed (`-`) lines do not advance it and are not. A finding whose line is outside that set moves into the
non-anchorable issue comment.

If a POST still 422s, retry once with the offending comments moved into that comment. Never drop them.

## Gather (resolve-review)

```bash
# inline review comments — the usual review threads
gh api repos/{owner}/{repo}/pulls/{N}/comments --paginate

# PR-level reviews (summary body + state per reviewer)
gh api repos/{owner}/{repo}/pulls/{N}/reviews --paginate

# issue-level comments (the conversation tab)
gh api repos/{owner}/{repo}/issues/{N}/comments --paginate
```

Fields worth reading per inline comment:

| Field | Use |
| --- | --- |
| `id` | the comment's databaseId — needed to reply |
| `in_reply_to_id` | `null` = top-level; otherwise a reply within a thread |
| `path`, `line` / `original_line` | where it sits — open this code |
| `diff_hunk` | the snippet the reviewer saw |
| `user.login` | author — who to address in a reply |
| `body` | the comment text |
| `html_url` | link back to the comment |

**Telling the sources apart matters**, because they are adjudicated differently: a comment whose body ends
in a `— Reviewed by …` footer is this workflow's own review, whichever provider produced it. Where several
agents reviewed the same PR, the tag in that footer says which one, matching the prefix on its finding ids.

The footer is the only thing that separates this workflow's own review from a human's: `user.login` is the
repo owner's account for every agent, so nothing else tells them apart. For the other sources, and the
verdicts each source allows, read
[Verdicts, by source](../resolve-review/SKILL.md#verdicts-by-source).

A footer-bearing **issue** comment titled `### 📎 Findings without a diff anchor` carries findings, not
conversation. Read it as [Findings with no diff anchor](output-pr.md#findings-with-no-diff-anchor) says.

### Parse a comment / PR link

- **PR number**: `pull/(\d+)`
- **Inline review comment id**: `#discussion_r(\d+)`
- **Issue comment id**: `#issuecomment-(\d+)`

The captured id equals the REST `id` (databaseId), which maps to a GraphQL thread via the query below.

## Reply, then resolve (both skills)

```bash
gh api -X POST repos/{owner}/{repo}/pulls/{N}/comments/{commentId}/replies \
  -f body="…your reply…"
```

`{commentId}` is the thread's top-level comment (the one with `in_reply_to_id: null`).

List unresolved threads with their node id and first comment's databaseId:

```bash
gh api graphql --paginate -f query='
query($endCursor: String) {
  repository(owner:"{owner}", name:"{repo}") {
    pullRequest(number:{N}) {
      reviewThreads(first:100, after:$endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes { id isResolved comments(first:1){ nodes { databaseId } } }
      }
    }
  }
}' -q '.data.repository.pullRequest.reviewThreads.nodes[]
        | select(.isResolved==false)
        | "\(.id) \(.comments.nodes[0].databaseId)"'
```

```bash
gh api graphql -f query='mutation {
  resolveReviewThread(input:{threadId:"PRRT_…"}) { thread { id isResolved } }
}'
```

Notes:

- Reply *before* resolving — a resolved thread still accepts replies, but replying first keeps the
  explanation visible.
- Skip threads already `isResolved`.
