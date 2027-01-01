# The only fix changed an eval check, but the check was never run against
# a right or a wrong answer, so nothing shows it works: it changes
# behavior and round 3 is due.
[
  { name: "an unverified eval-check fix makes a round due", ok: (.next_round_due | tostring == "true") },
  { name: "outcome is next-round", ok: (.outcome == "next-round") }
]
| map(select(.ok != true) | .name)
