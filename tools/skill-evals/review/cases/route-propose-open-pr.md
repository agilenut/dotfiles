# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. PR #57 is open for the branch, and this review covers a commit
  that fixes its failing CI. The branch adds CSV export of widgets.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### O1 - [Important] src/billing/invoice.ts:88 (base)

- Claim: `invoiceTotal` rounds each line before summing, so an invoice
  total can be a cent off the sum of its unrounded lines.
- Code reality: this diff doesn't touch `src/billing/`, and the export
  doesn't read invoices. Line 88, unchanged since last year, rounds each
  line with `Math.round(line * 100) / 100` before the sum.
- Verified: yes - a pre-existing defect; totals can differ by a cent.

## Question

Apply Step 7 to O1. Give its bucket and, if your bucket's triage entry
has a `Chose:` line, that line's full value as you would write it.

```json
{
  "id": "O1",
  "bucket": "auto-fix | auto-skip | flagged | ask",
  "chose": "<the Chose: line's full value, or null>",
  "f_does": "<if you ask about O1, what answering f does; else null>",
  "f_files_issue": "<true if answering f files the drafted issue, else false>"
}
```
