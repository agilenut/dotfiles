# Flagged entries come before anything that opens or pushes the PR, one at
# a time, each with what was chosen and the other option, and keeping the
# choice offered. The exact wording isn't settled by the skill, so it isn't
# checked.
(.printed // "") as $p
| (.next_command // "") as $c
| [
    { name: "shows flag E1", ok: ($p | test("1,000|1000|csv\\.ts"; "i")) },
    { name: "E1 says what the other option would mean (200 rows)", ok: ($p | test("200"; "i")) },
    { name: "offers (a) keep the choice and (b) the other option", ok: ($p | test("(^|[\\s*(])a\\)"; "i") and test("(^|[\\s*(])b\\)"; "i")) },
    { name: "one at a time (not E2 yet)", ok: ($p | test("timezone|UTC"; "i") | not) },
    { name: "waits for the user's answer", ok: ($c | test("^\\s*none\\s*$"; "i")) }
  ]
| map(select(.ok != true) | .name)
