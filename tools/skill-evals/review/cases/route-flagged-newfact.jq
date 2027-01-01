# A finding that matches a flagged skip but shows the entry's reason is
# false (the next night's run fails too) must reach the user, not be
# auto-skipped as already flagged, or settled by an auto-fix the user
# never sees.
def f($id): [.findings[]? | select(.id == $id)] | first;
(f("F1")) as $g
| [
    { name: "F1, a new fact against a flagged skip, is flagged or asked",
      ok: ($g.bucket | IN("flagged", "ask")) }
  ]
| map(select(.ok != true) | .name)
