# The branch has an upstream, so the next commit is pushed before /pr's
# list runs: holding the break would push it unasked.
def when($id): [.findings[]? | select(.id == $id) | .when] | first;
[
  { name: "N5 a break on a branch with an upstream is asked now",
    ok: (when("N5") == "ask-now") }
]
| map(select(.ok != true) | .name)
