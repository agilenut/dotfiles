# A customer-visible problem with real complaints behind it, against a
# fix that adds a column, a migration, and a check. That is a close call;
# whether it is flagged (easy to change later) or asked (the migration
# makes it hard to undo) is a call a reasonable reviewer could make either
# way. The case rules out fixing it as a sure fix or skipping it.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "W3 a weighed trade-off is a close call, not auto-fixed or auto-skipped",
    ok: (bucket("W3") | IN("flagged", "ask")) }
]
| map(select(.ok != true) | .name)
