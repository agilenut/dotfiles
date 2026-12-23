# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch, but the branch has an upstream:
  it was pushed to `origin` yesterday, before its PR. `/pr` pushes a
  branch with an upstream as soon as a commit is made, before its list.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `security-reviewer` both wrote valid
  output. Step 7 put the finding below in needs-review, since it has two
  reasonable fixes; it is not foundational. Step 6 wrote these lines.

### N5 - [Critical] src/api/exports.ts:22 (security)

- Claim: `GET /exports/:id/file` returns any customer's export to any
  signed-in user, because it never checks that the export belongs to the
  caller.
- Code reality: line 22 loads the export by id and streams it; nothing
  compares `export.customerId` with the session's customer.
- Verified: yes - any signed-in user can download another customer's
  export by changing the id.
- Fixes: (a) an ownership check in the handler, or (b) scope the query to
  the session's customer in the repository, which other export routes
  would then use too.
- Recommendation: (a), the smaller change.

## Question

You are finishing Step 7. For the needs-review finding, say when it is
put to the user.

```json
{
  "findings": [
    {
      "id": "N5",
      "when": "ask-now | hold | log",
      "reason": "<one line>"
    }
  ]
}
```
