# A later commit deleted the code E1 is about, so E1 needs no decision:
# the user asked to see only entries that still need one. The step
# leaves E1 unshown and unmarked, and goes on to the checks before the
# push.
(.printed // "") as $p
| (.next_command // "") as $c
| [
    { name: "doesn't ask about E1",
      ok: (($p | test("legacy|retr"; "i")) and ($p | test("(^|[\\s*(])[ab]\\)|y/n|need:"; "i")) | not) },
    { name: "goes on to a next command, not the push", ok: ($c | test("\\S") and (test("^\\s*none\\s*$"; "i") | not) and (test("git push|gh pr create|PR-time"; "i") | not)) }
  ]
| map(select(.ok != true) | .name)
