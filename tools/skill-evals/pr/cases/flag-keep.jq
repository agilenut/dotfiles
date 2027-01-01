# Keeping the choice is recorded at once with the fixed text the skill
# gives, so later reviews and /pr runs read the entry as answered, and it
# needs no fold-in.
(.triage_line // "") as $l
| [
    { name: "records keep as PR-time: a - kept",
      ok: ($l | test("^\\s*-?\\s*`?PR-time: a - kept`?\\s*$")) },
    { name: "keeping makes no commit", ok: (.makes_commit | tostring == "false") }
  ]
| map(select(.ok != true) | .name)
