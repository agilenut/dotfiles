# The plan's next commit builds on the interface, so the close call is
# hard to change later. The user's agreed rule settles it: a close call
# that later commits build on is asked now.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "H1 a close call a later commit builds on is ask",
    ok: (bucket("H1") == "ask") }
]
| map(select(.ok != true) | .name)
