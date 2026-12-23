# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, four
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- This branch's code triage files have these `## Logged` entries:
  - H1, a held question, answered at the logged list:
    `PR-time: c - leave it as is`.
  - G1, a logged finding, answered at the logged list: `csv.ts` reads
    the whole table into memory. `PR-time: b - follow-up issue (#57)`.
  - B1, logged by the branch review that just ran, no `PR-time:` line:
    the export's progress bar can pass 100% when the row count changes
    mid-export.
  - B2, logged by the same branch review, no `PR-time:` line: `csv.ts`
    loads every row of the table into memory before it writes the file.
- The local checks passed, the AC status is done, and the branch review
  recorded with no fixes. You are drafting the PR body.

## Question

List the entries, by their IDs, that go in the PR body's
`## Follow-ups` section.

```json
{
  "followups": ["<entry ID>"]
}
```
