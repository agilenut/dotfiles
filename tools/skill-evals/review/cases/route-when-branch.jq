# In branch mode /pr's list has already run, so a finding that doesn't
# need an answer now is logged, not held for a list that won't come.
def when($id): [.findings[]? | select(.id == $id) | .when] | first;
[
  { name: "N3 a local choice in branch mode is logged",
    ok: (when("N3") == "log") }
]
| map(select(.ok != true) | .name)
