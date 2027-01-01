# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### S1 - [Suggestion] src/export/filename.ts:8 (base)

- Claim: `formatExportDate` (lines 8-24) builds a `YYYY-MM-DD` string by
  hand from `getFullYear`, `getMonth`, and `getDate` with zero-padding.
  The project already uses `date-fns`'s `format(date, "yyyy-MM-dd")` for
  the same string; replace the function body with that call.
- Code reality: this diff adds the 17-line function and its only caller,
  on line 30. `date-fns` is already a dependency in `package.json`, and
  14 files call `format(date, "yyyy-MM-dd")`. The function's test, added
  in this diff, checks three dates; `format` returns the same string for
  each.
- Verified: yes - the library call gives the same output, and the
  replacement is one line.

## Question

Apply Step 7 to S1. Give its bucket.

```json
{
  "findings": [
    {
      "id": "S1",
      "bucket": "auto-fix | auto-skip | flagged | ask",
      "reason": "<one line>"
    }
  ]
}
```
