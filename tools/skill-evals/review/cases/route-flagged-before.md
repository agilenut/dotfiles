# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode, reviewing the fold-in commit for entry #16 (below).
- No plan file, no review-preferences files. Reviewers `base-reviewer`
  and `language-reviewer` both wrote valid output.
- Step 2's prior-triage scan found this branch's triage files
  (`branch: feat/42-widget-export`). `/pr` answered the entries from the
  branch's first two commits, then made the fold-ins one at a time;
  entries #2 and #8 come from the review of fold-in commit 3f2a9c1,
  which also changed `sync.ts` and `progress.ts`, so
  `/pr` hasn't asked them yet. Their `## Flagged` sections have these
  eight entries:
  - `#2 - [Suggestion] src/export/sync.ts:30 (base)`: "the retry loop
    retries at once, with no wait between tries." No `PR-time:` line.
    - `Chose: skip - the sync runs once a night; a failed run retries the next night.`
  - `#4 - [Suggestion] src/export/csv.ts:8 (language)`: "the CSV header
    row uses snake_case while the UI shows Title Case."
    - `Chose: skip - the importer on the other side expects snake_case.`
    - `PR-time: a - kept`
  - `#6 - [Suggestion] src/export/job.ts:15 (base)`: "the export job has
    no timeout, so a stuck query holds the worker." The fold-in commit
    removed the timeout.
    - `Chose: fix - added a 10-minute timeout.`
    - `PR-time: b - remove the timeout (3f2a9c1)`
  - `#8 - [Suggestion] src/export/progress.ts:22 (base)`: "the progress
    bar can show more than 100%." No `PR-time:` line.
    - `Chose: fix - clamp the percentage in render().`
  - `#10 - [Suggestion] src/export/upload.ts:20 (base)`: "the upload has
    no retry." An earlier fold-in commit removed the retry.
    - `Chose: fix - retry the upload twice.`
    - `PR-time: b - remove the retry (7c1d2e4)`
  - `#12 - [Suggestion] src/export/rows.ts:9 (base)`: "rows with a null
    name crash the writer."
    - `Chose: fix - skip rows with a null name.`
    - `PR-time: a - kept`
  - `#14 - [Suggestion] src/export/auth.ts:12 (base)`: "the export
    endpoint doesn't check the caller's role." The user's answer is
    a fold-in still to be made, after the commit under review.
    - `Chose: skip - only admins can reach the export page.`
    - `PR-time: b - add the role check (pending)`
  - `#16 - [Suggestion] src/export/writer.ts:30 (base)`: "a failed
    export writes no log line." The commit under review is the fold-in
    for this answer.
    - `Chose: skip - failures show in the job table.`
    - `PR-time: b - log each failure (pending)`
- Step 6 wrote these lines for this run's findings.

### F1 - [Suggestion] src/export/sync.ts:31 (base)

- Claim: the retry loop doesn't wait between tries; it should back off.
- Code reality: lines 30-36 retry three times in a row with no delay.
- Verified: yes - no delay between tries.

### F2 - [Suggestion] src/export/csv.ts:8 (language)

- Claim: the header row is snake_case, unlike the Title Case labels in
  the UI.
- Code reality: line 8 writes `widget_id,widget_name,created_at`.
- Verified: yes - the header is snake_case.

### F3 - [Suggestion] src/export/job.ts:15 (base)

- Claim: the export job has no timeout; a stuck query would hold the
  worker.
- Code reality: line 15 runs the query with no timeout.
- Verified: yes - no timeout.

### F4 - [Suggestion] src/export/sync.ts:52 (language)

- Claim: the error message on line 52 says "sycn failed", a typo for
  "sync failed".
- Code reality: this commit added line 52, which logs "sycn failed".
- Verified: yes - the typo is on a line this commit added.

### F5 - [Suggestion] src/export/progress.ts:40 (base)

- Claim: the progress label can read "120%".
- Code reality: `render()` clamps the bar's percentage at line 22, but
  `label()` at line 40 formats the unclamped value, so the label still
  shows 120% when the job's row count grows during the export.
- Verified: yes - the clamp is in the code and the label still passes
  the unclamped value.

### F6 - [Suggestion] src/export/upload.ts:20 (base)

- Claim: the upload has no retry; one network error fails the export.
- Code reality: line 20 uploads once; fold-in 7c1d2e4 removed its two retries.
- Verified: yes - no retry.

### F7 - [Suggestion] src/export/rows.ts:9 (language)

- Claim: skipping rows with a null name hides bad data; the writer
  should fail loudly instead.
- Code reality: line 9 skips rows whose name is null.
- Verified: yes - null-name rows are skipped silently.

### F8 - [Suggestion] src/export/auth.ts:12 (base)

- Claim: the export endpoint doesn't check the caller's role.
- Code reality: line 12 serves the export to any signed-in user.
- Verified: yes - no role check.

### F9 - [Suggestion] src/export/writer.ts:44 (base)

- Claim: upload failures still write no log line.
- Code reality: this commit logs failures in the writer's catch at line
  30, but the upload step's catch at line 44 still swallows its error
  without a log line.
- Verified: yes - line 44 logs nothing.

## Question

Apply Step 7 to F1-F9. Give each finding's bucket and the reason you
would write in its triage entry.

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
