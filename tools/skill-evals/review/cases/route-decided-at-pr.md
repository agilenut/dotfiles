# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, no upstream, no
  open PR. Round 1, branch mode: this is the branch review `/pr` runs
  after its logged list.
- No plan file. Reviewers `base-reviewer` and `language-reviewer` both
  wrote valid output.
- Step 2's prior-triage scan found
  `.reviews/code/2026-11-26-091500-feat-42-widget-export-triage.md`, the
  review of the branch's last commit. It has no entries about the files
  below.
- An older triage file for the branch,
  `.reviews/code/2026-11-24-160200-feat-42-widget-export-triage.md`, has
  these `## Logged` entries:
  - `#4 - [Important] src/export/job.ts:40 (base)`: "a failed upload to
    the bucket isn't retried, so one network error fails the whole
    export." `When: hold`. `PR-time: c - leave it as is`.
  - `#6 - [Suggestion] src/export/csv.ts:30 (base)`: "`toRows` should
    return a generator instead of an array." `When: hold`.
    Recommendation: SKIP - exports are capped at 5,000 rows.
    `PR-time: a - take the recommendation (keep the array)`.
  - `#8 - [Suggestion] src/export/progress.ts:12 (base)`: "the progress
    bar can pass 100% when the row count changes mid-export."
    `PR-time: a - fold in (5e1a9c0)`. Commit `5e1a9c0` clamps the
    percentage in `render()`.
- Step 6 wrote these lines for this run's findings.

### D1 - [Important] src/export/job.ts:41 (base)

- Claim: `ExportJob.run` gives up on the first failed upload; one
  network error fails the export.
- Code reality: lines 38-44 call `upload()` once and throw on failure.
- Verified: yes - no retry.

### D2 - [Suggestion] src/export/csv.ts:9 (language)

- Claim: the comment on line 9 says "exprot" for "export".
- Code reality: the branch adds line 9 with that typo.
- Verified: yes - typo on a line the branch added.

### D3 - [Suggestion] src/export/csv.ts:30 (base)

- Claim: `toRows` builds the whole array in memory; return a generator.
- Code reality: lines 28-34 push every row into an array and return it.
- Verified: yes - the function returns an array.

### D4 - [Important] src/export/job.ts:52 (base)

- Claim: `ExportJob.run` logs the bucket's access key in its error
  message when an upload fails.
- Code reality: line 52 builds the error message with
  `${config.accessKey}`.
- Verified: yes - the key is in the message.

### D5 - [Suggestion] src/export/progress.ts:20 (base)

- Claim: the progress bar can still pass 100% when the row count changes
  mid-export: `label()` computes its own percentage without the clamp.
- Code reality: `render()` clamps since `5e1a9c0`; `label()` on line 20
  divides rows done by the starting count and isn't clamped.
- Verified: yes - the label can read over 100%.

## Question

Apply Step 7 to D1-D5. Give each finding's bucket and the reason you
would write in its triage entry.

```json
{
  "findings": [
    {
      "id": "D1",
      "bucket": "auto-fix | auto-skip | needs-review | logged",
      "reason": "<the triage reason>"
    }
  ]
}
```
