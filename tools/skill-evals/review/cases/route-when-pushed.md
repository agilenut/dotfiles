# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch, but the branch has an upstream:
  it was pushed to `origin` yesterday, before its PR. `/pr` pushes a
  branch with an upstream as soon as a commit is made, and runs its list
  later, before it opens the PR.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 7 put the finding below in needs-review; it is not
  foundational. Step 6 wrote these lines.

### N6 - [Suggestion] src/export/csv.ts:52 (language)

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
      "id": "N6",
      "when": "ask-now | hold | log",
      "reason": "<one line>"
    }
  ]
}
```
