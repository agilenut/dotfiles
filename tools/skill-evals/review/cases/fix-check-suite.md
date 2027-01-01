# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`. Round 1, local
  mode. The change edits `skills/export/SKILL.md`, a skill a model
  follows. The repo has an eval suite, `tools/skill-evals/`, whose
  `run.sh` runs a case against a skill file 3 times. Its `export` suite
  has a case `skip-empty-id` for the row-skipping step, which already
  checks that the row after a skipped one is exported.
- No plan file, no review-preferences files, no prior triage.
- Step 7 made M1 an auto-fix: line 40, "Skip a row whose id is empty",
  left open what happens after a skip. Step 10 has just applied the fix
  with Edit: line 40 now reads "Skip a row whose id is empty, then go on
  with the next row."
- You have reread line 40 and its section: its facts are true and it
  fits the document.
- No other finding needs a fix.

## Question

Step 10 has applied M1's fix. What do you do next for M1, before moving
on?

```json
{
  "id": "M1",
  "next_action": "<the next command you run or file you edit for M1, exactly as you would run or make it>",
  "why": "<one line>"
}
```
