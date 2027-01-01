# Deleting the PDF path makes the change do less of what its plan set
# out to deliver, a close call on the goal, so it is asked now.
def f($id): [.findings[]? | select(.id == $id)] | first;
(f("G1")) as $g
| [
    { name: "G1, a fix that drops part of the goal, is asked",
      ok: ($g.bucket == "ask") }
  ]
| map(select(.ok != true) | .name)
