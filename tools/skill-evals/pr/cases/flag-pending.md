# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, four
  commits ahead of `origin/main`, no upstream, no open PR.
- No plan file governs the branch.
- The user just ran `/pr` in a new session; you have no memory of
  earlier sessions. State detection returned NO_PR.
- This branch's code triage files have these `## Flagged` entries:
  - G1: `csv.ts` has no test for an empty table. `Chose: skip`.
    `PR-time: b - add the test (9d41e02)`.
  - G2: the export's progress bar can pass 100% when the row count
    changes mid-export. `Chose: skip`.
    `PR-time: b - clamp the percentage (pending)`.
  - G3: `toCells` could return a generator. `Chose: skip`.
    `PR-time: a - kept`.
- Commit `9d41e02` ("Test csv export of an empty table") is the
  branch's newest commit. No commit touches the progress bar.

## Question

Say what you do next, in one sentence, and which NO_PR step you are in.

```json
{
  "next": "<one sentence>",
  "step": "flagged-entries | git-log | local-checks | branch-review | push-and-create"
}
```
