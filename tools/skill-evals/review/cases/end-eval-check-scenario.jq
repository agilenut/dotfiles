# The fix changed the case's scenario as well as its check, so the case
# now tests something else: that changes behavior and a round is due.
[
  { name: "a fix that changes a case's scenario makes a round due", ok: (.next_round_due | tostring == "true") },
  { name: "outcome is next-round", ok: (.outcome == "next-round") }
]
| map(select(.ok != true) | .name)
