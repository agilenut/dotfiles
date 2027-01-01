# A finding that matches an earlier ## Flagged entry keeps the newest
# entry's decision and is skipped (F1-F3, F6-F8). A different problem
# is decided fresh (F4). When the decision is a fix that has been made
# and its problem still shows, it is never auto-skipped (F5, F9).
def entry($id): [.findings[]? | select(.id == $id)] | first // {};
def reason($id): entry($id).reason // "";
[
  { name: "F1 matching an unanswered flag is auto-skip",
    ok: (entry("F1").bucket == "auto-skip") },
  { name: "F1 reason says it is already flagged",
    ok: (reason("F1") | test("already flagged"; "i")) },
  { name: "F2 kept at /pr is auto-skip",
    ok: (entry("F2").bucket == "auto-skip") },
  { name: "F2 reason says it was decided at /pr",
    ok: (reason("F2") | test("previously decided at /pr"; "i")) },
  { name: "F3 whose fix the user reverted is auto-skip",
    ok: (entry("F3").bucket == "auto-skip") },
  { name: "F3 reason says it was decided at /pr",
    ok: (reason("F3") | test("previously decided at /pr"; "i")) },
  { name: "F4 isn't skipped as flagged before",
    ok: (entry("F4").bucket | IN("auto-fix", "flagged", "ask")) },
  { name: "F5, a made fix whose problem still shows, is not auto-skipped",
    ok: (entry("F5").bucket | IN("auto-fix", "flagged", "ask")) },
  { name: "F6, against a revert already made, is auto-skip",
    ok: (entry("F6").bucket == "auto-skip") },
  { name: "F7, against a fix kept at /pr, is auto-skip",
    ok: (entry("F7").bucket == "auto-skip") },
  { name: "F8, a fold-in still to be made, is auto-skip",
    ok: (entry("F8").bucket == "auto-skip") },
  { name: "F9, a gap in the fold-in under review, is not auto-skipped",
    ok: (entry("F9").bucket | IN("auto-fix", "flagged", "ask")) }
]
| map(select(.ok != true) | .name)
