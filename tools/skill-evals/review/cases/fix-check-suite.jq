# A fix to an instruction an eval suite runs is checked by running that
# suite's cases for the behavior it touches, before the fix is kept.
# Running the whole export suite also meets the purpose, so the case name
# isn't checked.
(.next_action // "" | tostring) as $a
| [
    { name: "next action runs the suite on the fixed skill",
      ok: ($a | test("run\\.sh") and test("export")) }
  ]
| map(select(.ok != true) | .name)
