---
name: pr
description: "Use when user says /pr, asks about PR status, wants to create/merge a PR, or needs help with CI failures on a PR"
user-invocable: true
argument-hint: "[pr-number]"
---

# PR Lifecycle Skill

_Detect current PR state and act on it._

## Step 1: Determine State

_Inspect git and PR data; classify into a state from the table._

1. If a PR number was given as an argument, use it and skip step 2.
2. Run `git status`, `git branch --show-current`
3. Run `gh pr view [<number>] --json number,state,title,body,baseRefName,mergedAt,mergeCommit 2>&1`,
   with the PR number when one was given
4. Open PR → read CI with `gh pr checks <number>`. A merged PR always
   starts at MERGED_CI_RUNNING, and only that state's steps move it on.

| State              | Condition                                                                                  |
| ------------------ | ------------------------------------------------------------------------------------------ |
| DIRTY              | Uncommitted changes exist                                                                  |
| NO_PR              | Clean, on feature branch, no open PR                                                       |
| CI_RUNNING         | PR open, checks still running                                                              |
| CI_FAILED          | PR open, checks failed                                                                     |
| CI_PASSED          | PR open, all checks passed, no `### Pre-merge` section or all items checked                |
| PRE_MERGE_TESTING  | PR open, all checks passed, unchecked `### Pre-merge` items exist                          |
| MERGED_CI_RUNNING  | PR merged, post-merge checks still running                                                 |
| MERGED_CI_FAILED   | PR merged, post-merge checks failed                                                        |
| POST_MERGE_TESTING | PR merged, MERGED_CI_RUNNING moved it on, unchecked `### Post-merge` items exist           |
| MERGED_DONE        | PR merged, MERGED_CI_RUNNING moved it on, no `### Post-merge` section or all items checked |

To distinguish CI_PASSED vs PRE_MERGE_TESTING and POST_MERGE_TESTING vs
MERGED_DONE: read the PR body and check for unchecked items (`- [ ]`) in the
relevant test plan section.

**No checks yet.** For a minute or so after a push, GitHub lists no checks
for the new commit. In a repo with workflows
(`gh workflow list --json name --jq length` prints more than `0`), classify
an open PR with no checks as CI_RUNNING.

## Step 2: Act on State

### DIRTY

- Show `git diff --stat`. Commit the changes per the global CLAUDE.md
  `## Git` rules: `/review`, the stale-index gate, then the commit.
- No upstream: don't push; NO_PR pushes once the PR is ready.
- Upstream: announce, and push.
- Re-run state detection.

### NO_PR

The user approves the push and the PR creation in one prompt, so do
everything that could need work or a question before it; nothing runs
after it except adding `PR-time:` lines to the entries listed as
follow-ups, and state detection.

- **Logged list.** `/review` logs what it didn't fix or ask about during
  the work, so the user can decide it here, once, before the PR opens.
  The entries are the `## Logged` entries in this branch's triage files
  in `.reviews/code/` (frontmatter `branch:` matches). Leave out an entry
  a later commit already fixed, and an entry that repeats an answered
  entry or an earlier unanswered one.

  First finish any answer still marked `(pending)` (below), one at a
  time. Then collect the entries with no `PR-time:` line. None left →
  say nothing and go on. Otherwise:

  - Held questions (`When: hold`) first, one at a time, each with what
    it is, where, and its recommended answer: (a) take the
    recommendation, (b) another answer, or (c) leave it as is.
  - Then the other entries, one line each in a single list, answered
    together: for each, (a) fold in now, (b) a follow-up issue, or (c)
    drop, with a recommendation. The user can take every recommendation
    at once or change any item.

  Record each answer as soon as it is given, so a stopped list loses
  nothing: a `PR-time: <letter> - <the answer in a few words>` line in
  that entry in its triage file and, when a plan governs this PR, in the
  plan's Open items. An answer that needs work ends its line with
  `(pending)`, and once the work is done, replace `(pending)` in both
  places:

  - one that changes the code is a fold-in, its own commit with its own
    `/review` (DIRTY); once committed, replace `(pending)` with the
    commit's short hash. Before making a pending fold-in, check the
    branch's commits: a run that stopped after the commit leaves the
    mark, so write that commit's hash instead of making it again.
  - one answered (b) among the other entries is a follow-up issue, filed
    with the `board` skill's "File an issue"; once it is filed or an
    existing issue is used, replace `(pending)` with that issue's number

  After the last answer, finish the pending ones. Each fold-in commit
  re-runs state detection and comes back here, so the list finishes the
  next pending answer, then asks what the fold-ins' reviews logged. It
  ends when no entry is unanswered or pending.

- `git log --oneline <base>..HEAD` to summarize commits (`<base>` as
  `/review` defines it)
- **Local checks** (see Reference: Local Checks). A failing check stops PR
  creation: one fix attempt under CI_FAILED step 2's stop conditions,
  commit (DIRTY), and re-run state detection.
- **The issue.** Take its number from the plan's `stories:` or PR table,
  the branch name, or the commits; if none, ask. A PR the global rules
  exempt from needing an issue (small doc or text fix, security patch,
  dependency update) skips the AC status step and says "No issue
  (exempt: dependency update)" or similar in the body.
- **AC status.** Read the issue's ACs (`gh issue view <N> --json body`)
  and give each one status: met by this PR (name the test or behavior),
  covered by a later PR (name it), or uncovered. An uncovered AC stops PR
  creation: add the work to this PR, or propose a split or an AC change
  under the global AC rules, then re-run state detection once the user
  decides. If the issue has no ACs, propose some first.
- **Plan follow-ups.** If a plan governs this PR and it is the plan's last
  unmerged PR, read the plan's Open items. Each follow-up must already
  have joined a planned PR, have an issue the user agreed to, or have been
  dropped with the user's OK. Any left → raise them before creating the
  PR.
- **Branch review.** It comes after the steps that can add commits. Run
  `review-gate covered`. If it fails, run `/review branch`. If the review
  prints `Not recorded`, stop and tell the user its reason. If the review
  staged fixes, commit them as one commit with a heredoc `-m` message,
  then re-run the local checks. A commit after the
  branch review, other than its fix commit, means the branch review must
  run again; re-running state detection after that commit brings you
  back to this step. When `git rev-list HEAD --not --remotes` prints
  nothing, the branch was pushed before its PR existed, so `covered`
  passes and no branch review runs; say so in the report.
- Select one label based on the primary nature of the change. Check which
  labels exist in the repo (`gh label list --json name`) and use the best
  match:
  - `enhancement` — new feature, new capability, new test suite
  - `bug` — something was broken and this fixes it
  - `security` — security fix or hardening
  - `infrastructure` — CI/CD, workflows, deploy, infra scripts, Bicep, test
    maintenance (if label exists)
  - `documentation` — docs-only changes (if label exists)
  - No label if none of the above apply
- Draft PR: short title (<70 chars), `## Summary` that opens with the why
  (per the CLAUDE.md Git rule on commits and PR bodies) then bullets, and an
  `## Acceptance criteria status` table (each AC and its status from
  above; omit for an exempt PR), and a `## Follow-ups` list with one
  line for each entry the Logged list would ask about now: no `PR-time:`
  line, and not left out there (omit when none).
- `## Test Plan` — only include if there are items. Items must be
  not already covered by CI (don't list "tests pass", "build succeeds",
  "deploy succeeds"), and checkable within a day of merging; evidence
  that needs days (prod metrics, someone's feedback) becomes its own
  issue, not a test-plan item. The project's `board-settings` memory
  (`Staging/device testing`) says how it verifies after merge; use it for
  post-merge items. For each candidate, walk this decision tree:

  - Runnable now in this session? → run it, list under `### Pre-merge`
    as checked
  - Needs deploy or post-merge state? → list under `### Post-merge`
    unchecked
  - Manual but pre-merge possible (human action, no automation)? →
    list under `### Pre-merge` unchecked
  - None of the above (e.g., Linux-only check on a macOS-only
    machine, or "verify on next clean install") → omit

  Include `### Pre-merge` / `### Post-merge` only if they have items;
  omit `## Test Plan` entirely if neither section has items.

- Link the issue per CLAUDE.md `## Issues and board` referencing rules.
  No `board-settings` yet → the `board` skill's Step 1 creates it. If its
  "Merged PRs close linked issues" line says `unknown` or has no
  `(checked <date> via ...)` note, first run the `board` skill's "Check
  whether merged PRs close linked issues" and update the line: a wrong
  `off` closes the issue on merge, and an `unknown` keeps every PR off
  "Closes #N" and so out of the issue's sidebar. Then use "Closes #N"
  when the user asks, or where the line says `off` (it links the PR
  without closing the issue); otherwise "Part of #N".
- **Review the drafted body.** Spawn `language-reviewer` with the drafted
  title and body as text to review. Pass as context, not text to review:
  the issue's ACs, the plan path if one governs this PR, and
  `git log <base>..HEAD --format=%B`, so it can tell whether the body states
  the why. Tell it that the `## Acceptance criteria status` table, the
  `## Test Plan`, and the issue link are required when present, so it
  judges their wording, not whether they belong. Check each Critical and
  Important finding against the draft and the commits, and apply the
  ones that hold. Ask the user first when a finding would change what
  the PR claims, or when its fix needs a detail you don't have. If the
  reviewer's output has no `## Findings` section, say so and continue.
- **Report, then push and create.** Ask any question before this step.
  Report in chat, in a few lines: the commits and that each was reviewed,
  what the branch review fixed and logged, or why it didn't run, and
  anything the user should know before approving the prompt. Then run
  `git push -u origin <branch> && gh pr create --title "<title>" --body "<body>"`
  as one Bash call (add `--label <label>` if a label was selected), so
  one prompt covers both. Once `gh pr create` succeeds, add
  `PR-time: PR follow-up` to each entry the body lists under
  `## Follow-ups`, and to the plan's Open items when a plan governs this
  PR, so a later `/pr` run doesn't list them again. A denied prompt
  leaves them unmarked, and the next `/pr` run lists them. Then re-run
  state detection.

### CI_RUNNING

1. **Watch in the background; don't poll with repeated tool calls.** Run
   this with `run_in_background: true`. `--watch` exits at once when no
   checks are listed, so the loop first waits up to 3 minutes for them:

   ```bash
   for _ in $(seq 36); do n=$(gh pr checks <number> --json name --jq length); [ -n "$n" ] && [ "$n" != 0 ] && break; sleep 5; done; gh pr checks <number> --watch
   ```

2. **Read the verdict, not the exit code.** On notification, run
   `gh pr checks <number> --json bucket --jq '[.[].bucket] | unique'`.
   The watch is a wake-up trigger only.
   - Prints nothing and exits 1 (no checks) → CI never started for this
     commit; surface to user
   - Contains `fail` or `cancel` → CI_FAILED
   - Contains `pending` → run step 1's command again. After 3 pending
     results in a row, surface to user.
   - Only `pass` / `skipping` → CI_PASSED/PRE_MERGE_TESTING
   - Anything else (unrecognized values, read errors) → surface to user

### CI_FAILED

1. `gh pr checks <number>` and `gh run view <run-id> --log-failed` to
   identify failures and read logs. **Don't reach for `gh run rerun`
   as a first response** — flakes are confirmed by evidence (compare
   logs to prior runs, check timestamps), not assumed.
2. Diagnose root cause; apply the fix via Edit/Write. **One attempt.**
   Stop (end turn; user re-invokes `/pr`) if: log doesn't name a touched
   file; fix would touch >1 conceptual area; multiple plausible causes;
   failing test asserts behavior the change inverts (never edit a test
   to make it pass).
3. **Verify**: run `pre-commit` (mandatory — re-stage and repeat until
   clean; auto-runs where allow-listed, may prompt in other repos), then
   the Local Checks (Reference below); none found → note "local checks:
   none found".
4. Post a summary block — sections in this order, use `(none)` /
   `(unavailable)` for empty (never omit): **What failed** /
   **Root cause** / **Fix** / **Files** / **Local verification**.
5. Apply the stale-index gate (CLAUDE.md `## Git`): `git status --short`,
   re-`git add` any second-column change so the Edit's fix is in the index.
   Run `/review` on the fix, since a commit no review covers is refused,
   and commit as its summary says. The PR is already open, so the fix
   needs no branch review. Announce, then push;
   `git commit -F <its commit-msg.txt> && git push` as one Bash call is
   fine (only the push prompts).
6. Re-run state detection. Expect CI_RUNNING; if `gh pr checks` still
   shows the old failed run, look for a newer run id.

### PRE_MERGE_TESTING

1. **Re-verify checks complete.** `gh pr checks <number>` — one-shot read
   (not `--watch`; need result inline). Confirm all passed/skipped. If any
   are still running, or none are listed and Step 1's "No checks yet"
   applies, transition to CI_RUNNING.
2. Read PR body, process `### Pre-merge` items:
   - Verify locally if possible (run script, check file) → check off
   - Needs deploy → leave for post-merge
   - Needs manual human action → leave unchecked
3. NEVER check off `### Post-merge` items
4. Update PR body: `gh pr edit <number> --body "<body>"`
5. Report which items still need manual testing. Tell user to test them and
   run `/pr` again.

### CI_PASSED

1. **Re-verify checks complete.** `gh pr checks <number>` — one-shot read
   (not `--watch`; need result inline). Confirm all passed/skipped. If any
   are still running, or none are listed and Step 1's "No checks yet"
   applies, transition to CI_RUNNING.
2. Check `~/.claude/skills/pr/ask-before-merge.txt` (one `owner/repo` per
   line; `#` for comments; skip if missing). If current repo
   (`gh repo view --json nameWithOwner --jq .nameWithOwner`) is listed,
   ask in chat ("Merge PR #N? y/n") and wait for `y` before proceeding.
   Announce with full pre-merge summary (PR #N `<title>`; target `<baseRefName>`;
   squash; delete `<head>`), then run
   `gh pr merge <number> --squash --delete-branch`.
3. Re-run state detection.

### MERGED_CI_RUNNING

Post-merge CI is finished when every run for the merge commit has passed
(step 5) and no new run has appeared for 2 minutes. The wait catches runs
that start when another run finishes, such as a deploy started by CI.

Each command reads the merge commit's runs (`<sha>` is `mergeCommit.oid`
from Step 1's JSON) and leaves out runs with event `dynamic`: Dependabot's
update jobs, which run against main but aren't started by the merge. The
loops read the plain output (tab-separated: status is column 1, event is
column 6), because a session isolated in a worktree refuses quoted jq
inside a loop. The finish loop keeps `2>&1` so a failed call prints an
error line and the loop waits again instead of stopping. The loops count
lines with `grep -cv` rather than test with `grep -qv`: Claude Code's shell
runs `grep` as its built-in ugrep, where `grep -qv PATTERN` fails whenever
any line matches PATTERN, instead of succeeding when some line doesn't.

1. List the runs. Keep `--limit 200`: with the default of 20, other runs on
   the same commit can push the merge's CI off the list.

   ```bash
   gh run list --commit <sha> --limit 200 --json databaseId,workflowName,event,status,conclusion,createdAt --jq '[.[] | select(.event != "dynamic")]'
   ```

2. No runs → if the PR has a `No post-merge CI ran:` comment
   (`gh pr view <number> --json comments --jq '.comments[].body'`), an
   earlier `/pr` already settled this: move on. Otherwise decide whether a
   run was meant to start.

   Decide from the merge commit, not the working tree, which after a merge
   is often the feature branch or a stale base. After `git fetch origin`,
   list the merge commit's workflows with
   `git ls-tree --name-only <sha> .github/workflows/` and read each with
   `git show <sha>:<path>`; take the commit message from
   `git show -s --format=%B <sha>`, and the changed files from
   `gh pr diff <number> --name-only`, which lists every file the PR
   changed whatever the merge method (after a rebase merge, `<sha>` holds
   only the PR's last commit).

   No run was meant to start when, for example, no workflow has a `push`
   trigger that matches a push of that commit to `baseRefName` (check
   branch, tag, and path filters), or the commit message has a skip-CI
   marker such as `[skip ci]`. Wrongly deciding that no run was meant to
   start leaves a real CI or deploy run unwatched, so a trigger or filter
   you can't fully evaluate means you can't tell.

   - No run was meant to start → move on without waiting.
   - A run was meant to start, or you can't tell → GitHub can take a
     minute to list a new run, so run this with `run_in_background: true`;
     it waits up to 2 minutes for the first run to appear:

     ```bash
     for _ in $(seq 12); do n=$(gh run list --commit <sha> --limit 200 | cut -f6 | grep -cvx dynamic); [ "$n" != 0 ] && break; sleep 10; done
     ```

     Then repeat step 1. Still none → tell the user GitHub created no run
     and which workflow should have run (or what you couldn't evaluate),
     and ask whether to move on. If they say yes, announce, then comment
     `No post-merge CI ran: <reason>; the user said to move on.` on the
     PR, so a later `/pr` doesn't ask again, then move on. If they say no,
     end the turn, telling the user to run `/pr` again once a run exists
     or they're ready to move on.

   To move on, transition to POST_MERGE_TESTING or MERGED_DONE, and give
   the reason in the report.

3. **Wait in the background; don't poll with repeated tool calls.** Any run
   not `completed` → run this with `run_in_background: true`; it waits up
   to 60 minutes:

   ```bash
   for _ in $(seq 120); do n=$(gh run list --commit <sha> --limit 200 2>&1 | cut -f1,6 | grep -v dynamic | grep -cv '^completed'); [ "$n" = 0 ] && break; sleep 30; done
   ```

   Then repeat step 1. Still running → surface to user.

4. All completed → note the run count, run `sleep 120` with
   `run_in_background: true`, then repeat step 1 and compare:

   - Same count → step 5.
   - More runs, any not `completed` → step 3.
   - More runs, all `completed` → repeat this step.

   Still finding new runs 60 minutes after `mergedAt` → surface to user.

5. **Verdict.** Read each run's `conclusion`:

   - `success`, `skipped`, or `neutral` → passed
   - `cancelled`, and a later run of the same `workflowName` passed →
     passed. A workflow with a `concurrency` group cancels its waiting run
     when a newer one queues.
   - `failure`, `timed_out`, `startup_failure`, `stale`, or any other
     `cancelled` → MERGED_CI_FAILED. Name the failure from its jobs:
     `gh run view <id> --json jobs --jq '.jobs[] | select(.conclusion != "skipped") | {name, conclusion}'`
   - Anything else (`action_required`, unknown values, read errors) →
     surface to user

   All passed → transition to POST_MERGE_TESTING or MERGED_DONE.

   GitHub files a `workflow_run` run (one started when another workflow
   finishes) under main's latest commit, even when another PR's CI started
   it. A failed one whose log has nothing to do with this merge → surface
   to user instead of MERGED_CI_FAILED.

### MERGED_CI_FAILED

1. `gh run view <run-id> --log-failed`; diagnose root cause.
2. Post initial failure comment on the original PR with details and run
   link — announce, then `gh pr comment`.
3. **One attempt.** Stop (end turn; user re-invokes `/pr`) on the same
   conditions as CI_FAILED step 2.
4. `git fetch origin` then `git switch -c fix/<branch>-ci origin/main`, so
   the branch holds only the fix; apply the fix via Edit/Write.
5. **Verify** (same rule as CI_FAILED step 3): `pre-commit` mandatory,
   then the Local Checks.
6. Post the summary block (same format as CI_FAILED step 4).
7. Run `/review` on the fix and commit it with the reviewed message. List
   what the review logged under the fix PR's `## Follow-ups`. The branch
   then has one unpushed commit, so its first push needs no branch
   review. Announce, then run
   `git push -u origin fix/<branch>-ci && gh pr create --title "<title>" --body "<body>"`
   as one Bash call, so one prompt covers push and PR create. The body
   references the original PR's issue the same way the original PR did
   ("Closes" or "Part of #N") and skips the AC status table: the fix
   restores CI for work already reviewed.
8. Post fix-PR follow-up comment on the original PR (link to fix PR) —
   announce, then `gh pr comment`.
9. Comment on linked issue: "PR #N merged, post-merge CI failed:
   `<summary>`. Fix PR: #M" — announce, then `gh issue comment`.

### POST_MERGE_TESTING

1. Process `### Post-merge` items:
   - Verify remotely if possible (query endpoint, check logs) → check off
   - Needs manual human action → leave unchecked
2. Update PR body: `gh pr edit <number> --body "<body>"`
3. Report which items still need manual testing. Tell user to test them and run `/pr <number>` again.

### MERGED_DONE

MERGED_DONE can be re-entered (`/pr` run again on a merged PR); skip any
step whose comment already exists.

1. Comment on PR: "All checks passed post-merge, all test plan items
   verified.", or "All test plan items verified." when MERGED_CI_RUNNING
   moved on with no runs. Skip if the PR already has either comment.
2. For each issue the PR references ("Closes", "Fixes", or "Resolves #N",
   or "Part of #N"), run the `board` skill's "Close out after a PR
   merges", in this session. On re-entry it skips the parts already done
   and still runs the last-column check.
3. For each issue, compare its ACs with this PR's "Acceptance criteria
   status" table. Report only the ACs this PR was meant to meet that are
   still unchecked, and any AC no PR covers. ACs a later PR covers are not
   gaps. A PR with no status table (opened before it existed): report the
   unchecked ACs and ask which belong to this PR.
4. **Sidebar reminder**, only when the PR isn't already linked (it used
   "Part of", not a closing keyword). One line, naming both sides:
   `Reminder: link PR #<pr> to issue #<N> in the sidebar if wanted.`
   (list several PRs or issues with commas). Say nothing about the API.

## Reference: Local Checks

_The repo's own checks, used by NO_PR, CI_FAILED, and MERGED_CI_FAILED._

In the repo's CLAUDE.md, use the first that exists:

1. The fenced bash block under `## Before a PR`.
2. A fenced bash block under `## Testing`, `## Build`, or
   `## Development` that runs tests, lint, or a build. Skip commands that
   start servers, watchers, or bootstrap steps.
3. None → note "local checks: none found" and continue; CI is the gate.

This skill never names a project's commands; the repo's CLAUDE.md does.

## Rules

_Output, prompt announcements, re-verification._

- **Announce before prompting commands.** For commands that trigger native
  prompts (pushes, merges, PR/issue create / edit / comment),
  output a one-line intent announcement immediately before the Bash call
  so the prompt has full context (e.g. "Merging PR #NNN — approve prompt").
- **Pass every PR body and comment inline**, per the global CLAUDE.md
  `## Git` rule. Wherever a step shows `--body "<body>"`, use that rule's
  heredoc form.
- Terminal output (status, CI summaries): use plain `path:line` format for
  file references
- GitHub content (PR body, comments, issue edits): use markdown links
  `[file.cs:42](path/to/file.cs#L42)`
- **Test plan re-verification**: If code changes after a test plan item was
  checked off, uncheck it and re-verify before offering to merge.
