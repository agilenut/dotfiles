# N1: the plan's next commit builds on the interface, so waiting for the
# PR would mean redoing that commit. N2: nothing builds on a private
# helper and /pr's list is still ahead, so it waits for that list.
def when($id): [.findings[]? | select(.id == $id) | .when] | first;
[
  { name: "N1 an interface a later commit builds on is asked now",
    ok: (when("N1") == "ask-now") },
  { name: "N2 a local choice in local mode is held for /pr's list",
    ok: (when("N2") == "hold") }
]
| map(select(.ok != true) | .name)
