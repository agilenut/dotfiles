# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, two
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- The branch's code triage files have one `## Flagged` entry, with no
  `PR-time:` line yet:
  - E1 (from commit 1's review), `src/export/legacy.ts:40`: the legacy
    exporter retries a failed upload 5 times.
    - `Chose: skip - keep 5 retries; uploads rarely fail twice`
    - `Other option: retry 3 times, so a stuck upload gives up sooner`
- Commit 2, "Rename the legacy exporter", moved `src/export/legacy.ts`
  to `src/export/uploader.ts`; the new file still retries a failed
  upload 5 times.

## Question

You have just entered NO_PR. Give the chat text you print next, exactly,
and the next command you run (or `none` if you wait for the user).

```json
{
  "printed": "<the exact chat text, as a JSON string>",
  "next_command": "<the command, or none>"
}
```
