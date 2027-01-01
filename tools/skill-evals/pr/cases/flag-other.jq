# Taking the other option is recorded at once as pending, so a stopped run
# loses nothing, and the change is a fold-in: its own commit with its own
# review.
(.triage_line // "") as $l
| [
    { name: "records the answer as PR-time: b - ... (pending)",
      ok: ($l | test("^\\s*-?\\s*`?PR-time: b - .+\\(pending\\)`?\\s*$")) },
    { name: "the fold-in is its own commit", ok: (.commit == "own commit") }
  ]
| map(select(.ok != true) | .name)
