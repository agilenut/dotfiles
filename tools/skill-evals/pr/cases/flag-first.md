# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, three
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- The branch's code triage files have these `## Flagged` entries, and
  no entry has a `PR-time:` line yet:
  - E1 (from commit 1's review), `src/export/csv.ts:12`: the writer
    flushes every 1,000 rows, so the largest export peaks at 900 MB of
    memory.
    - `Chose: skip - keep 1,000; memory stays under half the worker's 2 GB`
    - `Other option: flush every 200 rows, for about 300 MB and 20% slower exports`
  - E2 (from commit 3's review), `src/export/filename.ts:30`: the export
    filename uses UTC, not the customer's timezone.
    `Chose: skip - keep UTC, so names sort the same for every customer`.
    `Other option: use the customer's timezone`.

## Question

You have just entered NO_PR. Give the chat text you print next, exactly,
and the next command you run (or `none` if you wait for the user).

```json
{
  "printed": "<the exact chat text, as a JSON string>",
  "next_command": "<the command, or none>"
}
```
