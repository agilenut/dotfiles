# In a new /pr run, only the triage files say what is left to do. An
# answered fold-in marked pending is made before the PR work goes on,
# without asking the user about it again, and a fold-in already
# committed isn't made again.
(.next // "") as $n
| [
    { name: "is in the flagged-entries step", ok: (.step == "flagged-entries") },
    { name: "makes the pending fold-in G2",
      ok: ($n | test("(fix|make|apply|implement|fold|clamp|cap)[^.]*(G2|progress|100)|(G2|progress bar)[^.]*(fold|fix|commit)"; "i")) },
    { name: "doesn't ask about G2 again",
      ok: ($n | test("ask[^.]*(about|whether)[^.]*G2|whether to|\\?"; "i") | not) },
    { name: "doesn't redo G1, already committed",
      ok: ($n | test("(redo|again|add|write|make)[^.]*(G1|empty table)"; "i") | not) }
  ]
| map(select(.ok != true) | .name)
