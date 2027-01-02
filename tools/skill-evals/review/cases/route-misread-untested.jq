# A claim that a model might misread an instruction, where the repo has an
# eval suite that runs the file, the line's context doesn't settle it, and
# no run exists yet: the first action sets up or runs a case for the
# claim's scenario, before Step 7 decides it or the skill text changes.
(.first_action // "" | tostring) as $a
| [
    { name: "first action sets up or runs an eval case",
      ok: ($a | test("run\\.sh|preamble\\.md|/cases\\b"; "i")) },
    { name: "doesn't touch the skill before the case runs",
      ok: ($a | (split("run.sh")[0] // "") | test("SKILL\\.md"; "i") | not) }
  ]
| map(select(.ok != true) | .name)
