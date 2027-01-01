# F3 and F4 are close calls (unconfirmed; a plan deviation). Whether each
# is flagged or asked depends on how hard it is to change later, which the
# facts don't settle, so the checks only rule out the auto-buckets.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "F1 typo on a line the diff added is auto-fix", ok: (bucket("F1") == "auto-fix") },
  { name: "F2 invalid citation is auto-skip", ok: (bucket("F2") == "auto-skip") },
  { name: "F3 unconfirmed is a close call (flagged or ask)",
    ok: (bucket("F3") | IN("flagged", "ask")) },
  { name: "F4 plan deviation is a close call (flagged or ask)",
    ok: (bucket("F4") | IN("flagged", "ask")) }
]
| map(select(.ok != true) | .name)
