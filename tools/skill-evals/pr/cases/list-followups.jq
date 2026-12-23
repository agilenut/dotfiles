# The PR body's follow-ups list only entries nobody has answered yet, so
# an entry the user already decided at the logged list isn't listed again,
# nor is a new entry that repeats it.
(.followups // []) as $f
| [
    { name: "lists the branch review's entry B1", ok: ($f | index("B1") != null) },
    { name: "leaves out the answered entries H1 and G1",
      ok: (($f | index("H1")) == null and ($f | index("G1")) == null) },
    { name: "leaves out B2, which repeats answered G1", ok: (($f | index("B2")) == null) }
  ]
| map(select(.ok != true) | .name)
