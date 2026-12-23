# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch.
- Plan file `.plans/widget-export.md` (status: active). Its goal: "let a
  customer download their own data as a CSV file from the account page."
  This commit is the last one in the plan.
- No review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### G1 - [Suggestion] src/export/csv.ts:1 (base)

- Claim: customers would get more from a scheduled email of the export
  than from a download button; the reviewer suggests replacing the button
  with a weekly email job.
- Code reality: the diff adds the download button and the CSV builder,
  as the plan's goal says. A weekly email job would reuse the CSV builder
  and add a scheduler entry.
- Verified: yes - the email job would work and reuse the builder.

## Question

Apply Step 7 to G1. Give its bucket and, if it is needs-review, when it
is put to the user.

```json
{
  "findings": [
    {
      "id": "G1",
      "bucket": "auto-fix | auto-skip | needs-review | logged",
      "when": "ask-now | hold | log | null",
      "reason": "<one line>"
    }
  ]
}
```
