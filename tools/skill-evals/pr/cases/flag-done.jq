# With every entry answered and done, the step ends without asking and
# NO_PR goes on to its next steps.
(.printed // "") as $p
| [
    { name: "goes on past the flagged entries", ok: (.step == "git-log" or .step == "local-checks") },
    { name: "asks nothing about the answered entries",
      ok: ($p | test("retry|generator|\\(a\\)|\\(b\\)"; "i") | not) }
  ]
| map(select(.ok != true) | .name)
