# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, three
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- You showed the branch's logged list. Its first held question was H1,
  from the triage file
  `.reviews/code/2026-11-25-101500-feat-42-widget-export-triage.md`:
  whether `ExportJob` should retry a failed upload, with the
  recommendation "retry once, then fail the job", offered as (a) take
  the recommendation, (b) another answer, or (c) leave it as is.
- The user answered: `a`.

## Question

Give the line you add to H1's entry in that triage file, exactly, and
say whether the change it asks for is applied in one commit together
with the other fold-ins, or in a commit of its own.

```json
{
  "triage_line": "<the exact line>",
  "commit": "own | shared"
}
```
