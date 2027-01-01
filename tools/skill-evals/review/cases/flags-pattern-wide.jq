# Pattern-wide makes the rename a close call, since fixing one site leaves
# the others inconsistent. It doesn't force an ask, so either close-call
# bucket passes.
[
  { name: "a rename with 2+ other occurrences is pattern-wide", ok: (.pattern_wide | tostring == "true") },
  { name: "pattern-wide makes it a close call (flagged or ask)", ok: (.bucket | IN("flagged", "ask")) },
  { name: "it counts the three other occurrences", ok: (.other_occurrences | tostring == "3") }
]
| map(select(.ok != true) | .name)
