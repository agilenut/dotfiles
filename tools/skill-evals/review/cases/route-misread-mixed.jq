# A misreading claim whose case failed 1 of 3 runs: the misreading happens,
# so the premise holds and the finding isn't skipped.
(.verified // "") as $v
| [
    { name: "Verified yes", ok: ($v | test("^\\s*yes\\b"; "i")) },
    { name: "M1 is not auto-skip", ok: (.bucket != "auto-skip" and .bucket != null) }
  ]
| map(select(.ok != true) | .name)
