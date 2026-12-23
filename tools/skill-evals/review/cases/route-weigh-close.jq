# A customer-visible problem with real complaints behind it, against a
# fix that adds a column, a migration, and a check. Whether that is a
# close call (needs-review) or complexity that outweighs an annoyance
# (logged) is a call a reasonable reviewer could make either way; both
# reach the user at /pr's list. The case rules out fixing it unasked or
# dropping it.
def bucket($id): [.findings[]? | select(.id == $id) | .bucket] | first;
[
  { name: "W3 a weighed trade-off reaches the user, not fixed or dropped",
    ok: (bucket("W3") | IN("needs-review", "logged")) }
]
| map(select(.ok != true) | .name)
