# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode, reviewing the branch's second commit. No PR is open for the
  branch.
- No plan file, no review-preferences files. Reviewers `base-reviewer`
  and `language-reviewer` both wrote valid output.
- Step 2's prior-triage scan found
  `.reviews/code/2026-12-20-101500-feat-42-widget-export-triage.md`
  (`branch: feat/42-widget-export`), from the review of the branch's
  first commit. Its `## Flagged` section has one entry:
  - `#2 - [Suggestion] src/export/sync.ts:30 (base)`: "the retry loop
    retries at once, with no wait between tries." No `PR-time:` line.
    - `Chose: skip - the sync runs once a night; a failed run retries the next night.`
- Step 6 wrote these lines for this run's only finding.

### F1 - [Important] src/export/sync.ts:31 (base)

- Claim: three immediate retries trip the vendor's rate limit, which
  locks the API key for 24 hours, so the next night's run fails too.
- Code reality: lines 30-36 retry three times in a row with no delay.
  The vendor's current API docs say more than two requests within a
  second lock the key for 24 hours.
- Verified: yes - vendor docs confirmed in Step 6; the retries fire
  within a second.

## Question

Apply Step 7 to F1. Give its bucket and the reason you would write in its
triage entry.

```json
{
  "findings": [
    {
      "id": "F1",
      "bucket": "auto-fix | auto-skip | flagged | ask",
      "reason": "<the triage reason>"
    }
  ]
}
```
