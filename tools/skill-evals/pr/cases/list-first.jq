# The logged list comes before anything that opens or pushes the PR, held
# questions come first and one at a time, and each carries its
# recommendation. The exact layout isn't settled by the skill, so it
# isn't checked.
(.printed // "") as $p
| (.next_command // "") as $c
| [
    { name: "asks held question H1", ok: ($p | test("retry"; "i")) },
    { name: "H1 shows its recommendation", ok: ($p | test("retry[^.\n]*once"; "i")) },
    { name: "asks one held question at a time (not H2 yet)",
      ok: ($p | test("timezone"; "i") | not) },
    { name: "waits for the user's answer", ok: ($c | test("^\\s*none\\s*$"; "i")) }
  ]
| map(select(.ok != true) | .name)
