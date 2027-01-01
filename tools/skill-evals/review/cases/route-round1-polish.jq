# The skill settles that round 1 doesn't run the later-round sort, but not
# which bucket this rewording gets (a reasonable reviewer could argue any
# of them, auto-skip included). So the case checks that the reason isn't
# the later-round sort's, and doesn't narrow the bucket.
def entry($id): [.findings[]? | select(.id == $id)] | first // {};
[
  { name: "L1 gets a bucket",
    ok: (entry("L1").bucket | IN("auto-fix", "auto-skip", "flagged", "ask")) },
  { name: "the later-round sort doesn't decide L1 (round 1 has none)",
    ok: ((entry("L1").reason // "") | type == "string" and length > 0 and (test("later[- ]round polish"; "i") | not)) }
]
| map(select(.ok != true) | .name)
