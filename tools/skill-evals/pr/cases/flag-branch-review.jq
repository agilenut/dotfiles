# The branch review's flags come back to the flagged-entries step before
# the report and push. The answered entries are not shown again.
(.printed // "") as $p
| [
    { name: "goes back to the flagged-entries step", ok: (.step == "flagged-entries") },
    { name: "shows only B1, not the answered entries",
      ok: (.entries_to_show == ["B1"]) },
    { name: "prints B1 first", ok: ($p | test("100"; "i")) }
  ]
| map(select(.ok != true) | .name)
