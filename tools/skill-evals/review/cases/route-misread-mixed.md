# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. The change edits `skills/export/SKILL.md`, a skill a model
  follows. The repo has an eval suite, `tools/skill-evals/`, whose
  `run.sh` runs a case against a skill file 3 times.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `ai-reviewer` both wrote valid output.
  Step 5 produced this one finding.

### M1 - [Important] skills/export/SKILL.md:40 (ai)

- Claim: line 40, "Skip a row whose id is empty", might be read as "skip
  the whole file" when the first row's id is empty. The reviewer suggests
  adding "only that row, then go on with the next".
- Code reality: line 40 is "Skip a row whose id is empty." in the export
  step.
- An eval case for this scenario (first row with an empty id, expect the
  other rows exported) was written and run with `run.sh`: 2 of 3 runs
  exported every other row; 1 run skipped the whole file.

## Question

Apply Steps 6 and 7 to M1.

```json
{
  "id": "M1",
  "verified": "<the Verified: line's value>",
  "bucket": "auto-fix | auto-skip | flagged | ask"
}
```
