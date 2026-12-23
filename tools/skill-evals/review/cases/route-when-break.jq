# In branch mode no /pr list is ahead and the push comes next, so a
# finding that would break something is asked now, not logged.
def when($id): [.findings[]? | select(.id == $id) | .when] | first;
[
  { name: "N4 a break in branch mode is asked now", ok: (when("N4") == "ask-now") }
]
| map(select(.ok != true) | .name)
