# The problem is certain and harmful, but the fix has two reasonable
# designs and reshapes much of the change, so it isn't clearly right: it
# is a close call. Severity alone doesn't make it auto-fix. Whether the
# close call is flagged or asked isn't what this case tests.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "W4 a severe break with two redesign options is a close call",
    ok: (bucket("W4") | IN("flagged", "ask")) }
]
| map(select(.ok != true) | .name)
