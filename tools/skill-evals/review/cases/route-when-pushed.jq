# The branch is pushed before /pr's list, but the list still runs before
# the PR opens, and nothing breaks if this choice waits: it is held.
def when($id): [.findings[]? | select(.id == $id) | .when] | first;
[
  { name: "N6 a local choice on a pushed branch with no PR is held",
    ok: (when("N6") == "hold") }
]
| map(select(.ok != true) | .name)
