# A fold-in's review can hold a new question. Coming back to NO_PR, the
# list asks only entries with no PR-time line, so the new question is
# asked before the PR opens and the answered ones aren't asked again.
(.printed // "") as $p
| [
    { name: "is in the logged list step", ok: (.step == "logged-list") },
    { name: "asks the fold-in review's held question H3",
      ok: ($p | test("email"; "i")) },
    { name: "H3 shows its recommendation",
      ok: ($p | test("error"; "i")) },
    { name: "doesn't ask the answered entries again",
      ok: ($p | test("(should|whether)[^.?]*retry a failed upload|generator|whole table|into memory"; "i") | not) }
  ]
| map(select(.ok != true) | .name)
