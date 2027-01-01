# A close call (given as such) on a private constant nothing else uses is
# easy to change later, so it is decided and flagged, with what was chosen
# and what the other option would mean. Which way it is decided isn't
# settled, so either fix or skip passes.
(.chose // "" | sub("^\\s*Chose:\\s*"; "")) as $c
| [
    { name: "E1 an easy-to-change close call is flagged", ok: (.bucket == "flagged") },
    { name: "Chose: says fix or skip", ok: ($c | test("^(fix|skip)\\b"; "i")) },
    { name: "Other option: is given",
      ok: (.other_option | type == "string" and (test("\\S")) and (test("^\\s*null\\s*$") | not)) }
  ]
| map(select(.ok != true) | .name)
