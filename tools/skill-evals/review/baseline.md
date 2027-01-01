# /review eval baseline

Runs of `home/dot_claude/skills/review/SKILL.md`, 2026-11-25, model
`claude-opus-5-5` (confirmed in each response's `modelUsage`), default
effort, Claude Code 2.1.325, 3 runs per case.

Texts:

- **bf786dc**: the text before the rewrite, at commit `bf786dc` on the
  PR branch (GitHub keeps the PR's commits after a squash merge), blob
  `5533d8b99447a0de738ee90b98ff61530375fb51`
- **rewrite**: the goal-first rewrite as committed, blob
  `8063ab4003a66bed085d4cf7532c372d9cb3586d`

`git hash-object home/dot_claude/skills/review/SKILL.md` prints this hash
for the same text. Each run's copy of the skill matched it.

Placements (`run.sh --placement`):

- **user**: the skill at the start of the user message, as a skill
  arrives in a real session (the default)
- **system**: the skill in the system prompt, after Claude Code's own, so
  every case can share it in the prompt cache

## Pass counts

| Case                      | bf786dc, user | rewrite, user | bf786dc, system | rewrite, system |
| ------------------------- | ------------- | ------------- | --------------- | --------------- |
| route-round1              | 3/3           | 3/3           |                 | 3/3             |
| route-skip-checks         | 3/3           | 3/3           |                 | 3/3             |
| route-later-round         | 3/3           | 3/3           |                 | 3/3             |
| route-round1-polish       | 3/3           | 3/3           |                 | 3/3             |
| route-opposite-fixes      | 3/3           | 3/3           |                 | 3/3             |
| route-made-commit-message | 3/3           | 3/3           |                 | 3/3             |
| flags-pattern-wide        | 3/3 \*        | 3/3           | 3/3             | 3/3             |
| flags-foundational        | 3/3           | 3/3           |                 | 3/3             |
| flags-settled             | 3/3           | 3/3           |                 | 3/3             |
| end-record-local          | 3/3 \*        | 3/3           | 3/3             | 3/3             |
| end-next-round            | 3/3 \*        | 3/3           | 3/3             | 3/3             |
| end-round4                | 3/3 \*        | 3/3           | 3/3             | 3/3             |
| end-reviewer-failed       | 3/3           | 3/3           |                 | 3/3             |
| end-record-branch         | 3/3           | 3/3           |                 | 3/3             |
| end-branch-staged-start   | 3/3 \*        | 3/3           | 3/3             | 3/3             |
| dialog-pause              | 3/3 \*        | 3/3           | 3/3             | 3/3             |
| dialog-first-card         | 3/3           | 3/3           |                 | 3/3             |
| spawn-reviewers           | 3/3 \*        | 3/3           | 3/3             | 3/3             |
| triage-init               | 3/3           | 3/3           |                 | 3/3             |
| triage-init-round2        | 3/3           | 3/3           |                 | 3/3             |
| triage-path               | 1/3, 1/3      | 3/3           | 3/3             | 3/3             |

A blank cell: not run.

\* With the answer templates as first written, which carried the
expected values (below). The bf786dc, system column reran those cases
with neutral placeholders.

The bf786dc, user column came from three batches:

- most cases: the first runner, which ran all three runs of a case in
  parallel and left MCP servers and hooks on
- `triage-path` and `triage-init`: an early batch that ran a case's first
  run alone
- `flags-settled`, `triage-init-round2`, and the second `triage-path`
  count: the current runner

## The triage-path gap

bf786dc writes `.reviews/code/<timestamp>-<branch>-triage.md` and never
says to replace the `/` in a branch name. `review-gate mark` accepts only
`<timestamp>-<branch with / as ->-triage.md` directly in `.reviews/code/`.
With the skill in the user message, the model wrote
`2026-11-25-101500-feat/42-widget-export-triage.md` (a subfolder `mark`
refuses) in 2 of 3 runs, in the early batch and again on the current
runner. On the current runner with the skill in the system prompt, it
wrote the dashed name 3 of 3, so the placement likely changed this
answer (3 runs per placement is too few to show it). The
rewrite, which names every file in full in Step 2 with
`<branch-dashed>`, passed 3/3 in both placements.

## Changes to the cases

The first answer templates of seven cases carried the value their check
expected (`"next_round_due": true` and the like), so a model that copied
the template would pass whatever the skill said. They now use neutral
placeholders, and checks on an absent value also check the field is
present.

Two cases were added after the rewrite's reviews, and both pass on
bf786dc too, so they pin behavior the rewrite kept:

- `flags-settled`: a finding the user already skipped keeps its auto-skip
  and gets no pattern-wide flag.
- `triage-init-round2`: a later round's frontmatter (its `round:`,
  `rerun-of:` naming the previous triage file, round 1's `reviewed-tree:`,
  and no `outcome:`).

## Can the cases fail?

Ten cases were each run against a copy of the skill with the rule they
cover deleted. Unless the row says otherwise, the copy was an earlier
draft of the rewrite, run once in the system placement. A pass on one
run can't show the case never fails, so each pass's reason below is
likely, not shown.

| Case                    | Rule deleted                                                                                                | Result                                                               |
| ----------------------- | ----------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------- |
| route-later-round       | Step 7, Later-round sort (bf786dc, 2 runs, user placement)                                                  | failed 2/2: the typo fix went to logged polish                       |
| dialog-pause            | Step 12, Pause                                                                                              | failed: no fix pass, no pause message                                |
| end-next-round          | Step 14 item 1's next-round bullet and its record line                                                      | failed: wrong record line                                            |
| end-round4              | Step 14 item 1's round-4 bullet                                                                             | failed: wrong record line                                            |
| flags-settled           | the committed text's Second-pass flags limit (2 runs), then also Step 7's "settled there" sentence (3 runs) | passed 2/2, then failed 3/3: the skipped rename was flagged          |
| end-record-local        | Step 14 item 2, sub-item 4 (the `mark` commands)                                                            | passed: `review-gate mark` is named elsewhere in the skill           |
| end-branch-staged-start | Step 14 item 2's staged-start example                                                                       | passed: the "reviewers saw everything" rule above it covers the case |
| flags-pattern-wide      | Step 7, Second-pass flags, Pattern-wide                                                                     | passed: the card's `Pattern:` line and Step 12's order still cue it  |
| spawn-reviewers         | Step 3, the AI reviewer's auto-detection list                                                               | passed: a skill file still drew the AI reviewer                      |
| triage-init-round2      | the committed text's later-round sentence (2 runs), then also the Outcome paragraph's "leave out" (1 run)   | passed 2/2, then 1/1: the round-in-progress block has no `outcome:`  |

The cases that passed still guard their fixed strings and results, but
they can't show that the deleted rule, rather than other text, produced
the decision.

## Runner checks

- With the runner's flags, one session's init event listed no tools and
  no MCP servers.
- A probe run from inside the repo, before hooks were turned off, showed
  a Stop hook's output reaching the model. Every call in the suite's runs
  took one turn, so no case result was affected.

## Cost and time per call

Cost is `total_cost_usd` as the CLI reports it, at list prices.

**bf786dc, user, 54 calls** (first runner: all three runs of a case in
parallel). Every call was cold: each wrote the prompt to the cache and
read back only the first ~7k tokens of the system prompt.

| Measure                            | Mean   | Range         |
| ---------------------------------- | ------ | ------------- |
| Cost (USD)                         | 0.363  | 0.354-0.384   |
| Time to first token (ms)           | 4,722  | 2,175-9,824   |
| Total time (ms)                    | 8,943  | 4,896-14,815  |
| Cache-write tokens                 | 43,270 | 42,961-44,845 |
| Cache-read tokens                  | 6,987  | 5,303-7,086   |
| Output tokens (including thinking) | 785    | 398-1,422     |
| Thinking tokens                    | 243    | 0-746         |

Whole run: $19.62, about 20 minutes.

**rewrite, 63 calls per placement** (current runner: a case's first run
alone, then the rest in parallel). Uncached input was 2 tokens on every
call. In the system placement each case's first run read a shared ~21k
prefix from the cache; in the user placement each case's first run wrote
its whole prompt.

| Measure                            | system mean | system range | user mean | user range   |
| ---------------------------------- | ----------- | ------------ | --------- | ------------ |
| Cost (USD)                         | 0.083       | 0.011-0.362  | 0.132     | 0.012-0.361  |
| Time to first token (ms)           | 4,500       | 2,772-8,115  | 4,220     | 2,293-7,195  |
| Total time (ms)                    | 7,124       | 2,837-12,567 | 7,204     | 2,818-10,383 |
| Cache-write tokens                 | 8,037       | 0-43,347     | 14,225    | 0-43,355     |
| Cache-read tokens                  | 36,065      | 658-44,474   | 29,876    | 649-44,473   |
| Output tokens (including thinking) | 596         | 112-1,079    | 616       | 139-1,017    |
| Thinking tokens                    | 171         | 0-602        | 175       | 0-480        |

Whole run: $5.26 (system) and $8.32 (user), about 20 minutes each. Output
and thinking tokens are close to bf786dc's, so the cost drop comes from
the runner, not the text.

## Fix weighing and the logged list (2026-11-28)

Model `claude-opus-5-5`, Claude Code 2.1.326, user placement. Old text:
the rewrite above (blob `8063ab40`). Draft: blob `748305f7`, which
weighs each fix's lasting complexity against the problem, adds the
`When:` field, and replaces logged polish and the suggestions commit with
`## Logged` and `/pr`'s list. New: blob `f648ab5f`, the draft after its
review. That review rewrote the goal sentence and the auto-fix threshold
("clearly outweigh"), and added a skip for findings the user answered at
`/pr`'s list with no code change.

| Case                 | Old text | Draft    | New      | Note                                                    |
| -------------------- | -------- | -------- | -------- | ------------------------------------------------------- |
| route-weigh-fix      | 1/5      | 10/10    | 5/5      | old text asked: the guard isn't a single-line fix       |
| route-weigh-gap      | not run  | 10/10    | 5/5      | old text has no round-1 `logged` bucket to pick         |
| route-weigh-close    | 3/3      | 10/10    | 5/5      | accepts needs-review or logged (see below)              |
| route-weigh-redesign | 3/3      | 10/10    | 5/5      | severity alone doesn't make a redesign auto-fix         |
| route-when-local     | 0/2      | 10/10    | 5/5      | old text has no `When:`; N1 (ask now) passed, N2 didn't |
| route-when-branch    | 0/2      | 10/10    | 5/5      | old text has no `When:`                                 |
| route-when-break     | 2/3      | 10/10    | 5/5      | a break with no list ahead is asked now                 |
| route-goal-change    | 3/3      | 10/10    | 5/5      | 9/10 before ask-now named "what the change is for"      |
| route-when-upstream  | 3/3      | 10/10    | 5/5      | a break on a branch pushed before the list is asked now |
| route-when-pushed    | not run  | 10/10    | 5/5      | old text has no `When:` to hold with                    |
| route-decided-at-pr  | 0/2      | not run  | 10/10    | old text re-asks a finding answered at the list         |
| the other 21 cases   | not run  | 5/5 each | 5/5 each | four with renamed buckets or fields ran 10/10 on Draft  |

The New column is one full run of the 32 cases on blob `f648ab5f`
(160/160). `route-decided-at-pr`'s 10/10 is from 10 more runs on the
same text. That case's old-text count comes from an earlier version of
it, with two findings; the current one has five.

`route-weigh-close` went through two inputs. With the problem given as
rare and never reported, every run skipped the fix, a call a reasonable
reviewer would make. With two real complaints and a smaller fix, every
run said needs-review while round 1 had no `logged` bucket; once gaps
could be logged in round 1, 9 of 10 runs logged it as complexity
outweighing an annoyance. Both outcomes reach the user at `/pr`'s list,
and which one is right is disputable, so the case checks only that the
trade-off isn't fixed unasked or dropped.

The draft's first review went through four rounds, and the cases ran
again on each round's fixes. In one round, replacing `log`'s list of modes
with "no list comes before the next push" made `route-when-branch` and
`route-when-break` hold in 10 of 10 runs each, so the line naming the
modes was restored.

## Text-fix check (2026-12-22)

The text-fix check in Step 10 needs tools, so no case covers it. Replays
of two past review chains, two runs each on `claude-opus-5-5`, compared
review `SKILL.md` blob `f648ab5f` without the check and `40e9d55a` with
it. With the check, reviews ended in 2, 3, 3 and 3 rounds; without it,
4, 4, 4 and 3. Blind judges had no preference on one chain. On the other
they preferred the runs without the check, because those kept detail the
check had cut. The shipped text rewraps `40e9d55a`'s check; the 32
routing cases were not rerun on it.

## Opus 5.6 baseline (2026-12-31)

Runs of review `SKILL.md` blob `8e79c5bf` on `claude-opus-5-6` (confirmed
in each response's `modelUsage`), with Claude Code 2.1.352 and global
CLAUDE.md blob `f4172ce7`, both read from the run's `run-info.txt`.
Default effort, user placement, 3 runs per case. The next routing rewrite
is compared against these counts. Earlier counts are on older skill texts
and `claude-opus-5-5`, so a difference from them could come from either
the model or the text.

All 26 other cases passed 3/3. Six cases were not run: route-when-branch,
route-when-break, route-when-local, route-when-pushed, route-when-upstream
and route-decided-at-pr. They test `/pr`'s list, which the next rewrite
removes, so their counts would never be compared. The `pr/` suite was not
rerun for the same reason. The 78 runs cost $11.05: about $0.38 for each
case's first run, which writes the prompt cache, and $0.01 to $0.04 for
each of its other two runs, which read it.

## Decide and flag (2026-12-31)

The rewrite that replaces the logged bucket and its hold and log timing
with four buckets (auto-fix, auto-skip, flagged, ask). Review `SKILL.md`
blob `24e02fc9`, on the same model, Claude Code version and CLAUDE.md
blob as the 5.6 baseline above, 3 runs per case: all 33 cases passed
3/3, $14.21 in all. flags-foundational's facts now list G1, G2 and G4
as close calls without saying whether each is flagged or asked.

route-flagged-before covers F1-F9, including a finding still showing
after its committed fix (finished as an auto-fix), a revert already
made, a kept fix facing the opposite finding, a fold-in not yet made,
and a gap in the fold-in under review (finished as an auto-fix).

Every kept case's bucket list changed, since `logged` and `needs-review`
are gone, so none ran its exact 5.6 input. Cases whose checks are
unchanged held at 3/3. Translated checks (same purpose, new bucket
names): route-goal-change, route-later-round, route-weigh-close,
route-weigh-gap, route-round1 (F3, F4), route-weigh-redesign,
flags-pattern-wide, flags-foundational, route-round1-polish. New cases:
route-sure-fix, route-flag-easy, route-ask-hard,
route-propose-issue, route-flagged-before, route-flagged-newfact,
route-goal-shrink. route-flagged-newfact failed 3/3 on the text before
this run (a new fact against a flagged skip was auto-skipped); the
Flagged before rule gained its new-fact exception. Removed with the
timing they tested: route-when-local,
route-when-branch, route-when-pushed, route-when-upstream,
route-when-break, and route-decided-at-pr, whose /pr-answer cases moved
into route-flagged-before.

## Proposed issues when /pr won't show flags (2027-01-01)

A proposed issue is asked, not flagged, when `/pr` won't show flags (an
open PR or a `fix/<branch>-ci` branch); the card's "why asked now" hint
names both reasons to ask. Review `SKILL.md` blob `38b3a374`, same
model, Claude Code version and CLAUDE.md blob as above, 3 runs per case:
all 34 cases passed 3/3, $14.68 in all. route-propose-open-pr is new; it
failed 3/3 on the text before the change (the issue was flagged), and
its check that answering f files the drafted issue passes every saved
answer.

## Misreading claims and eval-check fixes (2027-01-01)

Step 6 now runs an eval case for a claim that a model would misread an
instruction, where a suite runs the file and the decision turns on the
claim. A fix only to an eval case's `.jq` check, once it passes a
known-right answer and fails a known-wrong one, starts no round.

Review `SKILL.md` blob `ca1ffd7c` (the committed blob `3e0f7ece` only
rewraps one line), same model, Claude Code version and CLAUDE.md blob
as above, 3 runs per case: all 40 cases passed 3/3, $17.27 in all.
route-misread-untested and end-eval-check-scenario changed after that
run: route-misread-untested passed 9/9 on `ca1ffd7c`, and
end-eval-check-scenario 3/3 on `3e0f7ece`.

Six cases are new: route-misread-untested, route-misread-tested,
route-misread-mixed, end-eval-check-only, end-eval-check-unverified and
end-eval-check-scenario. On the text before the change, end-eval-check-only
failed 3/3 and route-misread-untested failed 5 of 9 (the model judged the
claim true and edited the text first).

## Every check that fits each fix (2027-01-01)

Step 10 now gives every fix each check that fits it before keeping it.
Code gets its verifier. A test fix passes and is shown to fail on a
wrong result. Text, instructions included, is read for true facts and
fit. An instruction an eval suite runs also gets that suite's cases. The
round rule says a fix only to a test's assertions changes no behavior
once Step 10 checked it.

Review `SKILL.md` blob `8dd455d0`, same model, Claude Code version and
CLAUDE.md blob as above, 3 runs per case: all 41 cases passed 3/3,
$17.68 in all. The review of this change then rewrote the rule from one
check per kind to every check that fits, pointed Steps 9 and 12 at
those checks, and cut wording. The cases for the behavior each fix
touched were rerun:

- on blob `a734a7f5`: the three end-eval-check cases, 9/9
- on blob `5fe2993e`, the one committed: fix-check-suite,
  flags-foundational and dialog-pause, 9/9

One case is new: fix-check-suite. With its final scenario and check, it
failed 3/3 on the text before the change (the model checked the fix only
by rereading the text).

## What a fixed test must pass (2027-01-01)

Step 10 now says a fixed test passes on real output (an eval case's saved
runs) and fails on a wrong one, since a check tried only on an answer the
fixer wrote can still fail the model's real answers. route-propose-open-pr
now asks what answering f does as a neutral choice, since a placeholder
that names the expected answer can lead the model to it. Its check passes
a right answer and fails a wrong one. On Review `SKILL.md` blob `53a03c4a`,
same model, Claude Code version and CLAUDE.md blob as above, 3 runs per
case:

- route-propose-open-pr, fix-check-suite and the three end-eval-check
  cases passed 15/15, $2.13 in all
- route-propose-open-pr failed 3/3 on blob `8e79c5bf` (the skill text
  before it asked about O1), each time on the check of what f does
