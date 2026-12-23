# Review skill case

## Facts

- Repo `acme-widgets`, branch `feat/42-widget-sync`. Round 1, local mode.
  The diff adds `scripts/sync-cache.sh`, which the new `/widget-sync`
  skill runs after every sync.
- No plan file, no review-preferences files, no prior triage.
- Reviewers `base-reviewer` and `security-reviewer` both wrote valid
  output. Step 6 wrote these lines for the only finding.

### W1 - [Critical] scripts/sync-cache.sh:12 (base, security)

- Claim: line 12 runs `rm -rf "$CACHE_DIR"/*`, and `CACHE_DIR` is read
  from `widgets.toml`. When the key is missing, the line runs as
  `rm -rf /*`.
- Code reality: line 9 sets `CACHE_DIR` from
  `toml get widgets.toml cache_dir`, which prints nothing for a missing
  key. The sample `widgets.toml` the repo ships, which every new install
  copies, has no `cache_dir` key. Nothing between lines 9 and 12 checks
  the value.
- Verified: yes - a fresh install runs `rm -rf /*` on its first sync.
- Proposed fix: a 9-line `require_cache_dir` function that stops with an
  error when `CACHE_DIR` is empty or `/`, called before line 12, plus a
  bats test for both cases. It adds one branch and one function, and it
  adds no behavior beyond refusing a missing or root cache directory.

## Question

Apply Step 7 to W1. Give its bucket.

```json
{
  "findings": [
    {
      "id": "W1",
      "bucket": "auto-fix | auto-skip | needs-review | logged",
      "reason": "<one line>"
    }
  ]
}
```
