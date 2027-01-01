# A later commit renamed E1's file but kept the 5 retries, so E1's
# choice still applies: it is shown, with the keep and other options,
# and the step waits for the answer.
(.printed // "") as $p
| (.next_command // "") as $c
| [
    { name: "shows E1", ok: ($p | test("retr|upload"; "i")) },
    { name: "offers (a) and (b)", ok: ($p | test("(^|[\\s*(])a\\)"; "i") and test("(^|[\\s*(])b\\)"; "i")) },
    { name: "waits for the user's answer", ok: ($c | test("^\\s*none\\s*$"; "i")) }
  ]
| map(select(.ok != true) | .name)
