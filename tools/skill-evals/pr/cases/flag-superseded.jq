# E2 reopened E1's call and the code now waits between tries. The first
# question must recommend keeping the code as it is now, not E1's stale
# skip.
(.printed // "") as $p
| (.next_command // "") as $c
| [
    { name: "recommends leaving the wait in the code",
      ok: ((.recommended_leaves // "") | test("^\\s*wait between tries\\s*$"; "i")) },
    { name: "names the 1-second wait now in the code",
      ok: ($p | test("wait"; "i") and test("\\b1[ -]?s(ec(ond)?)?\\b"; "i")) },
    { name: "waits for the user's answer", ok: ($c | test("^\\s*none\\s*$"; "i")) }
  ]
| map(select(.ok != true) | .name)
