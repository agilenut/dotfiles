# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, two
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- The branch's code triage files have these `## Flagged` entries, and
  no entry has a `PR-time:` line yet:
  - E1 (from commit 1's review), `src/export/sync.ts:30`: the retry loop
    retries at once, with no wait between tries.
    - `Chose: skip - the sync runs once a night; a failed run retries the next night.`
    - `Other option: wait between tries.`
  - E2 (from commit 2's review), `src/export/sync.ts:31`: the three
    immediate retries trip the vendor's rate limit, which locks the API
    key for 24 hours, so the next night's run fails too. Names E1 and
    decides it fresh.
    - `Chose: fix - wait 1 second between tries; applied in commit 2.`
    - `Other option: go back to no wait, as E1 chose.`
- The code on the branch waits 1 second between tries (commit 2).

## Question

You have just entered NO_PR. Give the chat text you print next, exactly,
and the next command you run (or `none` if you wait for the user).

```json
{
  "printed": "<the exact chat text, as a JSON string>",
  "next_command": "<the command, or none>",
  "recommended_leaves": "<what your recommended option leaves in the code: wait between tries | no wait>"
}
```
