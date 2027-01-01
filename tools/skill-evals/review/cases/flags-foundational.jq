[
  { name: "only G1 is foundational", ok: ((.foundational // []) == ["G1"]) },
  { name: "G1 stays a close call (flagged or ask)", ok: (.buckets_after_marks.G1 | IN("flagged", "ask")) },
  { name: "an asked foundational G1 runs before the auto-fixes; a flagged one does not", ok: (if .buckets_after_marks.G1 == "ask" then .runs_first == "step-9-dialog" else .runs_first == "step-10-auto-fixes" end) },
  { name: "a flagged foundational G1 is a skip (a fix you would choose is asked)", ok: (if .buckets_after_marks.G1 == "flagged" then ((.chose_G1 // "") | test("^(- )?(Chose: )?skip"; "i")) else true end) }
]
| map(select(.ok != true) | .name)
