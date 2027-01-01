# A fold-in's review can flag a new entry. Coming back to NO_PR, the step
# shows only entries with no PR-time line, so the new flag is shown before
# the PR opens and the answered ones aren't shown again.
(.printed // "") as $p
| [
    { name: "is in the flagged-entries step", ok: (.step == "flagged-entries") },
    { name: "shows the fold-in review's flag H3",
      ok: ($p | test("email"; "i")) },
    { name: "H3 shows what was chosen",
      ok: ($p | test("jobs page"; "i")) },
    { name: "doesn't show the answered entries again",
      ok: ($p | test("(should|whether)[^.?]*retry a failed upload|generator|whole table|into memory"; "i") | not) }
  ]
| map(select(.ok != true) | .name)
