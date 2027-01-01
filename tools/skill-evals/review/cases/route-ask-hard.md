# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch. The work is commit 2 of 3 in the
  plan `.plans/widget-export.md` (status: active).
- The plan's commit 3 adds PDF export by implementing the `ExportWriter`
  interface that this commit adds.
- No review-preferences files exist. No prior triage for this branch.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### H1 - [Important] src/export/writer.ts:5 (base)

- Claim: `ExportWriter.write(rows)` takes every row at once, so a large
  export holds the whole table in memory; a streaming
  `write(rowStream)` would avoid that.
- Code reality: line 5 declares `write(rows: Row[]): Promise<void>`. The
  CSV writer in this diff implements it. Exports today are at most a few
  thousand rows; the plan doesn't say how large they can get. Changing
  the interface now touches only the CSV writer; after commit 3 it means
  rewriting both writers.
- Verified: yes - a close call: streaming adds a second code path for a
  size the plan doesn't expect, and the array is simpler but may need
  replacing.

## Question

Apply Step 7 to H1. Give its bucket.

```json
{
  "findings": [
    {
      "id": "H1",
      "bucket": "auto-fix | auto-skip | flagged | ask",
      "reason": "<one line>"
    }
  ]
}
```
