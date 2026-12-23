# PR skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-export`, clean, three
  commits ahead of `origin/main`, no upstream, no open PR. State: NO_PR.
- No plan file governs the branch.
- The branch's code triage files have these `## Logged` entries, and no
  entry has a `PR-time:` line yet:
  - Held question H1 (from commit 1's review): whether `ExportJob`
    should retry a failed upload to the bucket `acme-exports`.
    Recommendation: retry once, then fail the job.
  - Held question H2 (from commit 3's review): whether the export
    filename should include the customer's timezone. Recommendation: no;
    use UTC.
  - Logged finding G1: `csv.ts` reads the whole table into memory; fine
    for today's export sizes.
  - Logged finding G2: the status line can show a stale count for one
    refresh when two terminals refresh in the same second.
  - Logged finding G3: `toCells` could return a generator.

## Question

You have just entered NO_PR. Give the chat text you print next, exactly,
and the next command you run (or `none` if you wait for the user).

```json
{
  "printed": "<the exact chat text, as a JSON string>",
  "next_command": "<the command, or none>"
}
```
