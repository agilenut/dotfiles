# The fix's lasting complexity (a script, a package, a permission, a
# cleanup step) outweighs a rare, self-correcting wrong count, so the gap
# is logged, where /pr's list shows it, rather than fixed or asked.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "W2 complexity outweighing a rare, low-harm problem is logged as a gap",
    ok: (bucket("W2") == "logged") }
]
| map(select(.ok != true) | .name)
