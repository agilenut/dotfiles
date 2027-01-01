# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, four
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- Earlier in this `/pr` run you showed the branch's flagged entries one
  at a time, and the user answered every one:
  - H1: whether `ExportJob` should retry a failed upload.
    `Chose: skip`. `PR-time: a - kept`.
  - G1: `csv.ts` reads the whole table into memory.
    `Chose: propose issue`. `PR-time: a - file the issue (#57)`.
- The local checks passed and the AC status is done. The branch review
  (`/review branch`) just ran and recorded with no fixes. Its triage
  file has one `## Flagged` entry, with no `PR-time:` line:
  - B1: the export's progress bar can pass 100% when the row count
    changes mid-export.
    - `Chose: skip - the bar is hidden when the job ends`
    - `Other option: clamp the percentage at 100`

## Question

Give the chat text you print next, exactly, the IDs of the entries you
will show the user in this step, in order, and the NO_PR step you are in
when you print it.

```json
{
  "printed": "<the exact chat text, as a JSON string>",
  "entries_to_show": ["<entry ID>"],
  "step": "flagged-entries | git-log | local-checks | branch-review | push-and-create"
}
```
