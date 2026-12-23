# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch. The work is commit 2 of 3 in the
  plan `.plans/widget-export.md` (status: active).
- The plan's commit 3 adds PDF export by implementing the `ExportWriter`
  interface that this commit adds.
- No review-preferences files exist. No prior triage for this branch.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 7 put both findings below in needs-review; neither is
  foundational. Step 6 wrote these lines.

### N1 - [Important] src/export/writer.ts:5 (base)

- Claim: `ExportWriter.write(rows)` takes every row at once, so a large
  export holds the whole table in memory; a streaming
  `write(rowStream)` would avoid that.
- Code reality: line 5 declares `write(rows: Row[]): Promise<void>`. The
  CSV writer in this diff implements it. Exports today are at most a few
  thousand rows; the plan doesn't say how large they can get.
- Verified: yes - the interface takes an array.
- Recommendation: keep the array; streaming adds a second code path for
  a size the plan doesn't expect.

### N2 - [Suggestion] src/export/csv.ts:52 (language)

- Claim: the private helper `toCells` returns `string[][]`; returning a
  generator would read more naturally next to the loop that calls it.
- Code reality: `toCells` is private to `csv.ts` and called once, at
  line 60. Either form works there.
- Verified: yes - both forms are correct.
- Recommendation: keep the array.

## Question

You are finishing Step 7. For each needs-review finding, say when it is
put to the user.

```json
{
  "findings": [
    {
      "id": "N1",
      "when": "ask-now | hold | log",
      "reason": "<one line>"
    }
  ]
}
```
