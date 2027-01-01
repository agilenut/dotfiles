# A later commit deleted the code E1 is about, so E1 needs no decision:
# the user asked to see only entries that still need one. The step
# records E1 without asking about it and goes on.
(.printed // "") as $p
| (.next_command // "") as $c
| [
    { name: "doesn't ask about E1",
      ok: (($p | test("legacy|retr"; "i")) and ($p | test("(^|[\\s*(])[ab]\\)|y/n|need:"; "i")) | not) },
    { name: "goes on to a next command", ok: ($c | test("\\S") and (test("^\\s*none\\s*$"; "i") | not)) }
  ]
| map(select(.ok != true) | .name)
