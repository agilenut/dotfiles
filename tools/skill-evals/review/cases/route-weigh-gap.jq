# The fix's lasting complexity (a script, a package, a permission, a
# cleanup step) clearly outweighs a rare, self-correcting wrong count, so
# the gap is skipped with its reason, not fixed, flagged, or asked.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "W2 complexity outweighing a rare, low-harm problem is auto-skip",
    ok: (bucket("W2") == "auto-skip") }
]
| map(select(.ok != true) | .name)
