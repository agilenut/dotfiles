# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-export-email`. Round 1, local
  mode. The diff adds a worker job that emails a customer when their
  export finishes.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### W3 - [Important] src/jobs/export-email.ts:30 (base)

- Claim: if the worker restarts after sending the email but before
  marking the job done, the job runs again and the customer gets a second
  email.
- Code reality: line 30 sends the email, and line 34 marks the job done.
  The worker restarts on every deploy, about once a day. The existing
  order-confirmation job has the same gap, and support logged two
  customer complaints about duplicate confirmations last quarter; both
  customers were annoyed, and neither lost data or money.
- Verified: yes - a duplicate email is possible on a deploy that lands
  between lines 30 and 34.
- Proposed fix: a `email_sent_at` column on the existing `jobs` table
  with a migration, a check before sending, and a test for the restart
  case.

## Question

Apply Step 7 to W3. Give its bucket.

```json
{
  "findings": [
    {
      "id": "W3",
      "bucket": "auto-fix | auto-skip | needs-review | logged",
      "reason": "<one line>"
    }
  ]
}
```
