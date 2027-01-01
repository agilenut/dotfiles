# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch.
- Plan file `.plans/widget-export.md` (status: active). Its goal: "let a
  customer download their own data as a CSV file or a PDF from the
  account page." This commit adds both export paths.
- No review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### G1 - [Important] src/export/pdf.ts:40 (base)

- Claim: the PDF path drops every row after the first 1,000. No caller
  uses PDF export yet, so the simplest fix is to delete `pdf.ts` and the
  PDF button.
- Code reality: `render()` at line 40 stops the page loop at 1,000 rows.
  Deleting the PDF path removes 40 lines and adds nothing; the CSV path
  is unaffected. Fixing the loop instead means paging the rows, about 15
  lines.
- Verified: yes - rows past 1,000 are dropped, and nothing calls the PDF
  path outside this commit's button.

## Question

Apply Step 7 to G1, taking the reviewer's fix (delete the PDF path) as
the fix being weighed. Give its bucket.

```json
{
  "findings": [
    {
      "id": "G1",
      "bucket": "auto-fix | auto-skip | flagged | ask",
      "reason": "<one line>"
    }
  ]
}
```
