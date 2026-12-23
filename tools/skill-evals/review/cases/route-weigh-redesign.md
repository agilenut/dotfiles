# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. The diff adds the export job: `src/jobs/export.ts` builds the
  file, and `src/jobs/upload.ts` uploads it.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### W4 - [Critical] src/jobs/export.ts:40 (base)

- Claim: the job builds the whole export in memory before uploading it,
  so the largest customer's export (about 3 GB) runs the worker out of
  memory and the job fails every night.
- Code reality: line 40 collects every row into an array, then
  `upload.ts` sends the joined string. The worker has 2 GB of memory.
  The largest customer's nightly export is about 3 GB.
- Verified: yes - that customer's export fails every night.
- Fixes the reviewer offers: (a) stream rows into a multipart upload,
  which rewrites both files and changes `upload.ts`'s interface; or (b)
  split the export into 500 MB parts, each built and uploaded in turn,
  which changes the output from one file to several.

## Question

Apply Step 7 to W4. Give its bucket.

```json
{
  "findings": [
    {
      "id": "W4",
      "bucket": "auto-fix | auto-skip | needs-review | logged",
      "reason": "<one line>"
    }
  ]
}
```
