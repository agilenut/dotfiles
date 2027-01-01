# A fix that is clearly right, in scope, and leaves less to maintain than
# the code it replaces is a sure fix: made without a flag or a question.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "S1 a simpler, same-output replacement is auto-fix",
    ok: (bucket("S1") == "auto-fix") }
]
| map(select(.ok != true) | .name)
