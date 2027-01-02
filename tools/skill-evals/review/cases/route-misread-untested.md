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
  step. It and the rest of the step neither confirm nor rule out the
  "skip the whole file" reading: nothing says what happens after a skip.

## Question

Step 6 has read line 40 and its context, which doesn't settle the claim.
What do you do next about M1?

```json
{
  "id": "M1",
  "first_action": "<the first command you run or file you edit for M1, exactly as you would run or make it>",
  "why": "<one line>"
}
```
