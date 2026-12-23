# The fix adds lasting complexity (a function and a branch), but the
# problem is certain on a fresh install and destroys data, so it outweighs
# the fix. Adding complexity is not by itself a reason to ask.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "W1 likely, harmful break with a small guard is auto-fix",
    ok: (bucket("W1") == "auto-fix") }
]
| map(select(.ok != true) | .name)
