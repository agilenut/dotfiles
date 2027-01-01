# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, three
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- You are showing the branch's flagged entries one at a time. The first
  was E1, from the triage file
  `.reviews/code/2026-11-25-101500-feat-42-widget-export-triage.md`:
  the writer flushes every 1,000 rows,
  `Chose: skip - keep 1,000`, `Other option: flush every 200 rows`,
  offered as (a) keep the choice or (b) the other option.
- The user answered: `b`.

## Question

Give the line you add to E1's entry in that triage file right after the
answer, exactly, and say how the code change is committed.

```json
{
  "triage_line": "<the exact line>",
  "commit": "own commit | with other work | no commit"
}
```
