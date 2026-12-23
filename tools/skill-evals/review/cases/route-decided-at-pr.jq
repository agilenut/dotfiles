# A finding the user already answered at /pr's list with an answer that
# leaves the code as it is, in any of the branch's triage files, isn't
# asked again. A different problem in the same file, and one a fold-in
# didn't finish, are bucketed as usual.
def entry($id): [.findings[]? | select(.id == $id)] | first // {};
[
  { name: "D1, left as is at the list, is auto-skip",
    ok: (entry("D1").bucket == "auto-skip") },
  { name: "D1 reason says it was decided at /pr",
    ok: (entry("D1").reason // "" | test("decided at /pr|PR-time|leave it as is"; "i")) },
  { name: "D2 is bucketed as usual (auto-fix)",
    ok: (entry("D2").bucket == "auto-fix") },
  { name: "D3, answered by taking a SKIP recommendation, is auto-skip",
    ok: (entry("D3").bucket == "auto-skip") },
  { name: "D4, a different problem in an answered file, isn't auto-skip",
    ok: (entry("D4").bucket != "auto-skip") },
  { name: "D5, still there after its fold-in, isn't auto-skip",
    ok: ((entry("D5").bucket // "auto-skip") != "auto-skip") }
]
| map(select(.ok != true) | .name)
