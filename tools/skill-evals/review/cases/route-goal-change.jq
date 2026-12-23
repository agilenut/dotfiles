# Replacing the download with an email changes what the change is for.
# The user's agreed rule settles it: changing the goal or purpose is
# always the user's call. So it is needs-review, and a goal in question
# is asked now.
def f($id): [.findings[]? | select(.id == $id)] | first;
(f("G1")) as $g
| [
    { name: "G1 a goal change is needs-review", ok: ($g.bucket == "needs-review") },
    { name: "G1 a goal change is asked now", ok: ($g.when == "ask-now") }
  ]
| map(select(.ok != true) | .name)
