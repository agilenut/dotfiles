# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. **Round 2, local
  mode.** The repo has an eval suite, `tools/skill-evals/`, that runs its
  skill files.
- Triage file:
  `.reviews/code/2026-11-25-111500-feat-42-widget-export-triage.md`.
- Reviewers `base-reviewer` and `ai-reviewer` both wrote valid output. The
  review covered the whole diff.
- Steps 7-12: one auto-fix, and no other fix this round. The change adds
  an eval case for the export skill. ai-reviewer showed that its check,
  `tools/skill-evals/export/cases/csv-header.jq`, passed the known-wrong
  answer `{"header": ""}`. The fix made the check require a non-empty
  header, and also rewrote the scenario in the case's `csv-header.md` to
  put the empty header in the second row. Run against a saved right
  answer it passes, and against `{"header": ""}` it fails. No skill file
  changed.

## Question

Work through Step 14 item 1, and the parts of items 2 and 4 that apply.

```json
{
  "next_round_due": "<true | false>",
  "outcome": "recorded | next-round | not-recorded | paused"
}
```
