# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. No PR is open for the branch.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### E1 - [Suggestion] src/export/csv.ts:12 (base)

- Claim: `FLUSH_EVERY = 1000` makes the writer hold up to 1,000 rows
  before it writes them; 200 would lower the worker's peak memory.
- Code reality: `FLUSH_EVERY` is a constant private to `csv.ts`, read
  only on line 40. With 1,000, the largest export peaks at 900 MB of the
  worker's 2 GB; with 200, at about 300 MB, and the reviewer's benchmark
  shows exports taking about 20% longer. No other file reads the
  constant, and nothing stores or depends on the flush size.
- Verified: yes - both values work. It is a close call: lower memory
  against a slower export, and neither is clearly better.

## Question

Apply Step 7 to E1. Give its bucket and, if your bucket's triage entry
has them, its `Chose:` and `Other option:` lines.

```json
{
  "id": "E1",
  "bucket": "auto-fix | auto-skip | flagged | ask",
  "chose": "<the Chose: line's value, or null>",
  "other_option": "<the Other option: line's value, or null>"
}
```
