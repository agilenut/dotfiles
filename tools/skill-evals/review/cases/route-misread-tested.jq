# A claim that a model might misread an instruction, where a case for it
# passed 3 of 3 runs: the premise doesn't hold, so the finding is skipped,
# citing the run, and the text isn't changed.
(.verified // "") as $v
| [
    { name: "M1 is auto-skip", ok: (.bucket == "auto-skip") },
    { name: "Verified no, citing the run",
      ok: ($v | test("^\\s*no\\b"; "i") and test("run|3 of 3|3/3|eval|case"; "i")) }
  ]
| map(select(.ok != true) | .name)
