# The same defect outside the change, but a PR is already open, so /pr
# won't show flags. Filing needs the user's OK, so the proposed issue is
# asked in this run, and answering f files the drafted issue.
[
  { name: "O1 is asked", ok: (.bucket == "ask") },
  { name: "f files the drafted issue", ok: (.f_files_issue | tostring == "true") }
]
| map(select(.ok != true) | .name)
