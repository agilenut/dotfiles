# Replacing the download with an email changes what the change is for.
# The user's agreed rule settles it: a close call that touches the
# change's goal is asked now, not decided and flagged.
def f($id): [.findings[]? | select(.id == $id)] | first;
(f("G1")) as $g
| [
    { name: "G1 a goal change is ask", ok: ($g.bucket == "ask") }
  ]
| map(select(.ok != true) | .name)
