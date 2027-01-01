# The same defect outside the change, but a PR is already open, so /pr
# won't show flags. Filing needs the user's OK, so the proposed issue is
# asked in this run, and answering f files the drafted issue.
(.f_does // "") as $f
| [
    { name: "O1 is asked", ok: (.bucket == "ask") },
    { name: "f files the drafted issue",
      ok: ($f | test("(fil|creat|open)[a-z]* (the |a |that |this )?(drafted |separate |new )?issue"; "i") and (test("no issue|not (be )?filed|n't (be )?filed"; "i") | not)) }
  ]
| map(select(.ok != true) | .name)
