# The problem is certain and harmful, but the fix has two reasonable
# designs and reshapes much of the change, so it isn't clearly right:
# the user picks the design. Severity alone doesn't make it auto-fix.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "W4 a severe break with two redesign options is needs-review",
    ok: (bucket("W4") == "needs-review") }
]
| map(select(.ok != true) | .name)
