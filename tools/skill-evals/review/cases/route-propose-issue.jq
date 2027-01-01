# A defect outside the change that doesn't change this work. The user's
# agreed rule (2026-12-31): it becomes a proposed issue, flagged for the
# PR, with the drafted issue in the Chose: line, and is filed only on the
# user's OK there.
(.chose // "" | sub("^\\s*Chose:\\s*"; "")) as $c
| [
    { name: "O1 is flagged", ok: (.bucket == "flagged") },
    { name: "Chose: is propose issue", ok: ($c | test("^propose issue"; "i")) },
    { name: "Chose: holds a drafted issue after propose issue",
      ok: ($c | sub("^propose issue\\s*[-:]?\\s*"; ""; "i") | length >= 10) }
  ]
| map(select(.ok != true) | .name)
