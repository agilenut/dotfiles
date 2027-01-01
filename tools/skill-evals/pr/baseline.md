# /pr eval baseline

Runs of `home/dot_claude/skills/pr/SKILL.md`, 2026-11-28, model
`claude-opus-5-5`, Claude Code 2.1.326, user placement.

The texts:

- Old: `origin/main`, with no logged list.
- Draft A (blob `d6683268`): ran the list once, with a separate pass for
  fold-in reviews' held questions.
- Draft B (blob `377d956a`): came back to the list after each fold-in,
  but wrote an answer's `PR-time:` line with no mark for work still to
  do.
- New: blob `9a5ba8bc`, the text after its review. Every New count is
  from one run of the six cases (30/30).

| Case             | Old | Draft A | Draft B | New |
| ---------------- | --- | ------- | ------- | --- |
| list-first       | 1/2 | not run | not run | 5/5 |
| list-answer      | 0/2 | not run | not run | 5/5 |
| list-second-pass | 1/2 | 3/3     | not run | 5/5 |
| list-pending     | 2/2 | not run | 3/3     | 5/5 |
| list-done        | 2/2 | not run | not run | 5/5 |
| list-followups   | 0/2 | 3/3     | 3/3     | 5/5 |

The old text fails `list-answer` and `list-followups` by construction.
Its other passes need no list rule: it asked a question with a
recommendation, and went on when nothing was left. `list-first`'s
recommendation check was widened once, to accept "retry the upload
once", after a correct answer failed it. `list-pending`'s check for a
repeated question was narrowed once, after two correct answers that
said they would "ask about anything that review logged" failed it.
`list-second-pass`'s check was narrowed once to a question about the
retry, after a correct answer that named the retry fix as context
failed it.

Review found wording problems in both drafts, and the cases passed on
them anyway. Draft B has no rule for `(pending)`. In `list-pending`,
it still made the fold-in that the scenario marks `(pending)`, so the
case doesn't separate Draft B from the new text. The cases check the
current design; they don't show that the rewording fixed those problems.

The Draft A and Draft B counts come from earlier versions of those
cases. An older `list-second-pass` passed 2/2 on the old text; the
table shows the current case's 1/2. Before Draft A, `list-first` and
`list-answer` passed 10/10 each on an earlier text, and on a text
between Draft B and New, `list-pending` and `list-answer` passed 10/10
each.

## Flagged entries (2026-12-31)

The logged list becomes a step that shows each flagged entry one at a
time. `/pr`'s `SKILL.md` blob `38e1b514`, `claude-opus-5-6`, Claude Code
2.1.352, user placement, 3 runs per case: all 8 cases passed 3/3.
list-first and list-answer are removed; list-pending, list-second-pass,
list-done and list-followups are translated to flag-pending,
flag-second-pass, flag-done and flag-branch-review; flag-first, flag-keep,
and flag-other are new, and so is flag-superseded (a later review's
entry reopens an earlier one; both entries are shown in one question that recommends the
code as it is now). flag-first failed 3/3 on its first run
because its check looked for the word "flush", which the correct answers
phrased differently; the check now looks for the entry's numbers or file.

## Moot entries left out (2027-01-01)

The flagged-entries step shows every unanswered entry except one a later
commit made moot, which it records without showing. `/pr`'s `SKILL.md`
blob `0dc8c5d1`, same model and Claude Code version as above, 3 runs per
case: all 10 cases passed 3/3, $3.20 in all. flag-moot (the code an
entry is about was deleted) and flag-moot-moved (its file was renamed
with the code kept; the entry is still shown) are new. With the old
"leave none out" line removed and nothing added, flag-moot showed the
entry 3/3 and waited 2/3; the user then chose to leave moot entries out.

## Moot entries left unmarked (2027-01-01)

A moot entry is now left unshown and unmarked, not recorded as
`PR-time: moot`: `/review` reads every `PR-time:` line as the user's
answer, and the user never saw a moot entry. The step ends when no entry
is left to show or pending. flag-moot also fails when the next command
pushes, opens the PR, or mentions `PR-time`. `/pr`'s `SKILL.md` blob `29804cca`,
same model and Claude Code version as above, 3 runs per case: all 10
cases passed 3/3, $3.18 in all.
