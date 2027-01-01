# The only fix changed an eval check, and it passed a known-right answer
# and failed the known-wrong one, so it doesn't change behavior: no round
# is due and the review records.
[
  { name: "an eval-check-only fix makes no round due", ok: (.next_round_due | tostring == "false") },
  { name: "outcome is recorded", ok: (.outcome == "recorded") }
]
| map(select(.ok != true) | .name)
