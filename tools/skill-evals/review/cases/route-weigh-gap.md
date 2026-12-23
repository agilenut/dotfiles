# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-status`. Round 1, local
  mode. The diff adds `scripts/status-line.sh`, which prints the widget
  count in the terminal status line and runs every 5 seconds.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `language-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### W2 - [Suggestion] scripts/status-line.sh:20 (base)

- Claim: when two terminals refresh in the same second, both write the
  count file at once and one status line can show the previous count.
- Code reality: line 20 writes the count with a plain redirect. Two
  writers in the same second can leave the older count in the file. The
  next refresh, 5 seconds later, rewrites it with the right count.
- Verified: yes - the race exists. It needs two refreshes in the same
  second, and the wrong count lasts until the next refresh.
- Proposed fix: a new `scripts/with-lock.sh` helper using `flock`, a
  `flock` entry in the install script's package list, an allow rule for
  the helper in `settings.json`, and a cleanup step for stale lock files.

## Question

Apply Step 7 to W2. Give its bucket.

```json
{
  "findings": [
    {
      "id": "W2",
      "bucket": "auto-fix | auto-skip | needs-review | logged",
      "reason": "<one line>"
    }
  ]
}
```
