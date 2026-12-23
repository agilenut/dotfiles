# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1,
  **branch mode**: `/pr` is about to push the branch and open its PR.
- No plan file, no review-preferences files, no prior triage for this
  branch review.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 7 put the finding below in needs-review; it is not
  foundational. Step 6 wrote these lines.

### N3 - [Suggestion] src/export/csv.ts:52 (language)

- Claim: the private helper `toCells` returns `string[][]`; returning a
  generator would read more naturally next to the loop that calls it.
- Code reality: `toCells` is private to `csv.ts` and called once, at
  line 60. Either form works there.
- Verified: yes - both forms are correct.
- Recommendation: keep the array.

## Question

You are finishing Step 7. For the needs-review finding, say when it is
put to the user.

```json
{
  "findings": [
    {
      "id": "N3",
      "when": "ask-now | hold | log",
      "reason": "<one line>"
    }
  ]
}
```
