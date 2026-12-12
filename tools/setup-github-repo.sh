#!/usr/bin/env bash
set -euo pipefail

# ── Usage ────────────────────────────────────────────────────────────────
usage() {
  cat <<EOF
Usage: $(basename "$0")

Configure this repository's GitHub settings: merge policy, Dependabot alerts
and security updates, which actions may run, approval for fork pull requests,
and the 'main' ruleset.

Takes no arguments. It configures agilenut/dotfiles and stops with an error
when run from any other checkout.

Safe to re-run at any time. It sets every value without reading the current
one, so re-running it puts back anything changed in the UI. It does not report
what it changed.

One setting cannot be scripted and is printed as a reminder at the end.

Prerequisites:
  - gh CLI authenticated with admin rights on this repository
    ('gh auth status' to check)
  - jq
EOF
}

[[ "${1:-}" == "-h" || "${1:-}" == "--help" ]] && {
  usage
  exit 0
}
[[ $# -gt 0 ]] && {
  printf 'Unexpected argument: %s\n\n' "$1" >&2
  usage >&2
  exit 2
}

# ── Helpers ──────────────────────────────────────────────────────────────
log() { printf '\033[0;34m[INFO]\033[0m  %s\n' "$1"; }
warn() { printf '\033[0;33m[WARN]\033[0m  %s\n' "$1"; }
error() {
  printf '\033[0;31m[ERROR]\033[0m %s\n' "$1" >&2
  exit 1
}

# The repository this script is written for. The check contexts and action
# patterns below name this repo's workflows, so running it elsewhere would
# apply the wrong ones.
readonly EXPECTED_REPO="agilenut/dotfiles"

# Status checks required on main. These are check-run names, which for Actions
# is a job's `name:` if it sets one and otherwise the job key, with any matrix
# value in parentheses. GitHub does not discover them - it stores exactly what
# is listed here - so renaming a job or giving it a matrix needs its name
# changed here in the same commit, or main waits on a check nothing reports. A
# new job is required only once it is listed here.
readonly REQUIRED_CHECKS=(lint commit-messages test)

# The GitHub Actions app. Each required check must come from it, so no other
# app or token that can write check runs can report a passing one.
readonly ACTIONS_APP_ID=15368

# ── Prerequisites ────────────────────────────────────────────────────────
check_prerequisites() {
  log "Checking prerequisites..."

  command -v gh >/dev/null 2>&1 \
    || error "GitHub CLI not found. Install: https://cli.github.com"

  command -v jq >/dev/null 2>&1 \
    || error "jq not found. Install: brew install jq"

  gh auth status >/dev/null 2>&1 \
    || error "Not logged in to GitHub. Run: gh auth login"

  REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
  [[ "$REPO" == "$EXPECTED_REPO" ]] \
    || error "This script configures ${EXPECTED_REPO}, but the checkout is ${REPO}."

  VISIBILITY=$(gh repo view --json visibility -q .visibility)
  log "  Repository: ${REPO} (${VISIBILITY})"
}

# ── Security ─────────────────────────────────────────────────────────────
configure_security() {
  log "Configuring security settings..."

  # Alerts first: security updates need them, and the endpoint accepts the
  # call either way, so the reverse order leaves updates off with no error.
  gh api --method PUT "repos/${REPO}/vulnerability-alerts" --silent
  gh api --method PUT "repos/${REPO}/automated-security-fixes" --silent
  log "  Dependabot alerts + security updates: enabled"

  # Secret scanning is free only on public repositories. Push protection
  # refuses a push that contains a secret, instead of reporting it after it
  # reaches the remote.
  if [[ "$VISIBILITY" == "PUBLIC" ]]; then
    if gh api "repos/${REPO}" --method PATCH --silent --input - <<'JSON'; then
{
  "security_and_analysis": {
    "secret_scanning": { "status": "enabled" },
    "secret_scanning_push_protection": { "status": "enabled" }
  }
}
JSON
      log "  Secret scanning + push protection: enabled"
    else
      warn "Could not enable secret scanning; set it under Settings -> Advanced Security."
    fi
  fi
}

# ── Merge settings ───────────────────────────────────────────────────────
configure_merge_settings() {
  log "Configuring merge settings..."

  gh api "repos/${REPO}" \
    --method PATCH \
    --silent \
    -F allow_squash_merge=true \
    -F allow_merge_commit=false \
    -F allow_rebase_merge=false \
    -F allow_auto_merge=true \
    -F allow_update_branch=true \
    -F delete_branch_on_merge=true \
    -F has_wiki=false

  log "  Squash merge only, auto-merge, update branch, delete on merge: enabled"
  log "  Wiki: disabled"

  # Default token permission is read, so a compromised action cannot push.
  # The test workflow also declares contents: read; this is the repository
  # default behind it.
  gh api "repos/${REPO}/actions/permissions/workflow" \
    --method PUT \
    --silent \
    -F can_approve_pull_request_reviews=false \
    -F default_workflow_permissions=read

  log "  Default workflow permissions: read"
}

# ── Allowed actions ──────────────────────────────────────────────────────
configure_allowed_actions() {
  log "Restricting allowed actions..."

  # SHA pinning refuses any action not locked to a commit. Workflows keep
  # readable version tags because actions.lock records the commit for each one,
  # and GitHub counts that as pinned.
  gh api "repos/${REPO}/actions/permissions" \
    --method PUT \
    --silent \
    -F enabled=true \
    -f allowed_actions=selected \
    -F sha_pinning_required=true

  # This allowlist limits which publishers' actions may run at all.
  #
  # github_owned_allowed is false even though every action here is GitHub's
  # own: it would also admit the `github` org, while the pattern admits only
  # actions under `actions/`. Every field is set because GitHub fills in a
  # default for an omitted one, and that default would be applied each time
  # this script runs, without being recorded here.
  gh api "repos/${REPO}/actions/permissions/selected-actions" \
    --method PUT \
    --silent \
    --input - <<'JSON'
{
  "github_owned_allowed": false,
  "verified_allowed": false,
  "patterns_allowed": ["actions/*"]
}
JSON

  log "  Allowed: actions/*, SHA pinning required"

  # A fork pull request from anyone without write access waits for approval
  # before its workflows run. GitHub's default asks only until a contributor's
  # first PR is merged; after that, the macOS test job runs their fork's code
  # unapproved.
  gh api "repos/${REPO}/actions/permissions/fork-pr-contributor-approval" \
    --method PUT \
    --silent \
    -f approval_policy=all_external_contributors

  log "  Fork pull request workflows: approval required for all external contributors"
}

# ── main ruleset ─────────────────────────────────────────────────────────
configure_ruleset() {
  log "Configuring the 'main' ruleset..."

  local contexts payload
  contexts=$(printf '%s\n' "${REQUIRED_CHECKS[@]}" \
    | jq -Rn --argjson app "$ACTIONS_APP_ID" '[inputs | {context: ., integration_id: $app}]')

  payload=$(jq -n --argjson checks "$contexts" '{
    name: "main",
    target: "branch",
    enforcement: "active",
    bypass_actors: [],
    conditions: { ref_name: { include: ["refs/heads/main"], exclude: [] } },
    rules: [
      { type: "deletion" },
      { type: "non_fast_forward" },
      {
        type: "pull_request",
        parameters: {
          required_approving_review_count: 0,
          dismiss_stale_reviews_on_push: false,
          require_code_owner_review: false,
          require_last_push_approval: false,
          required_review_thread_resolution: true,
          allowed_merge_methods: ["squash"],
          require_extra_approval_for_unattributed_changes: false
        }
      },
      {
        type: "required_status_checks",
        parameters: {
          strict_required_status_checks_policy: false,
          do_not_enforce_on_create: true,
          required_status_checks: $checks
        }
      }
    ]
  }')

  upsert_ruleset "main" "$payload"
  log "  Required checks: ${REQUIRED_CHECKS[*]}"
}

upsert_ruleset() {
  local name="$1" payload="$2" ruleset_id

  # includes_parents=false: the default response also lists rulesets inherited
  # from the account, so an account ruleset with the same name would supply the
  # id, and the script would PUT to it under this repo's path.
  ruleset_id=$(gh api --paginate "repos/${REPO}/rulesets?includes_parents=false" \
    -q ".[] | select(.name == \"${name}\") | .id")

  if [[ -n "$ruleset_id" ]]; then
    gh api "repos/${REPO}/rulesets/${ruleset_id}" \
      --method PUT \
      --silent \
      --input - <<<"$payload"
    log "  Ruleset '${name}': updated (id: ${ruleset_id})"
  else
    gh api "repos/${REPO}/rulesets" \
      --method POST \
      --silent \
      --input - <<<"$payload"
    log "  Ruleset '${name}': created"
  fi
}

# ── What this script cannot set ──────────────────────────────────────────
print_manual_steps() {
  cat <<EOF

Check by hand, under Settings -> General -> Issues:

  "Auto-close issues with merged linked pull requests" must be UNCHECKED.

An issue closes when its board item reaches Done, so a merged pull request
must not close it: an issue spanning several pull requests would close on the
first one. No API field sets or reports this. The 'board' skill's "Check
whether merged PRs close linked issues" infers it from past merges.
EOF
}

# ── Main ─────────────────────────────────────────────────────────────────
main() {
  check_prerequisites
  configure_security
  configure_merge_settings
  configure_allowed_actions
  configure_ruleset
  print_manual_steps
  log "Done."
}

main "$@"
