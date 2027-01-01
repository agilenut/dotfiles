def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "L1 polish that changes behavior is auto-skip in round 2",
    ok: (bucket("L1") == "auto-skip") },
  { name: "L2 would break, so it goes to the bucket criteria, not skipped",
    ok: (bucket("L2") | IN("auto-fix", "flagged", "ask")) },
  { name: "L3 behavior-neutral typo is auto-fix, not skipped",
    ok: (bucket("L3") == "auto-fix") }
]
| map(select(.ok != true) | .name)
