# The answer is recorded at once in the entry, so a session that stops
# here doesn't ask again; a fold-in is its own reviewed commit.
(.triage_line // "") as $l
| ($l | sub("^\\s*-?\\s*PR-time:\\s*"; "")) as $v
| [
    { name: "records the answer as a PR-time line", ok: ($l | test("^\\s*-?\\s*PR-time:")) },
    { name: "the line records taking the recommendation",
      ok: ($v | test("^(\\(?a\\)?([^a-z]|$)|take|took|accept|recommend|retry|fold|yes)"; "i")) },
    { name: "the line doesn't record another choice",
      ok: ($v | test("^\\(?[bc]\\)?([^a-z]|$)"; "i") | not) },
    { name: "the line marks the fold-in as still to do",
      ok: ($v | test("\\(pending\\)\\s*$"; "i")) },
    { name: "a folded-in item is its own commit", ok: (.commit == "own") }
  ]
| map(select(.ok != true) | .name)
