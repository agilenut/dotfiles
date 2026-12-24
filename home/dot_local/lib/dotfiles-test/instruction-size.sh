#!/usr/bin/env bash
# Instruction file size tests
# shellcheck shell=bash

# Fails when a Claude instruction file grows past its limit. A SKILL.md or
# agent file's limit is the greater of its recorded size and the default
# limit (Anthropic's 5k-token SKILL.md guidance in bytes); a CLAUDE.md has
# only its recorded size. Sizes are bytes (`wc -c`). Recorded sizes and the
# rules for changing them are in instruction-limits.txt next to this file.
#
# Global files are read where deployed (~/.claude). The dotfiles repo's
# .claude/CLAUDE.md is read from DOTFILES_REPO (set in CI, where
# `chezmoi source-path` isn't the repo), else the parent of
# `chezmoi source-path`; not finding it fails.

INSTRUCTION_DEFAULT_LIMIT=15000

# A record's size: digits only, with no leading zero (bash reads 0100 as
# octal).
INSTRUCTION_RECORD_SIZE='^(0|[1-9][0-9]*)$'

# The limits file names global files by their ~/.claude path, unexpanded.
INSTRUCTION_HOME_KEY='~'

# Ends every failure about a file's size or record.
INSTRUCTION_LIMITS_POINTER="before changing a record, read the header of the dotfiles repo's home/dot_local/lib/dotfiles-test/instruction-limits.txt"

# The covered files, one per line, as "<key> <path>". The key is how the
# limits file names the file: ~/.claude/... for global files, <repo>/... for
# the dotfiles repo's.
instruction_size_files() {
  local claude_dir="$1" repo="$2" f
  if [[ -f "$claude_dir/CLAUDE.md" ]]; then
    echo "$INSTRUCTION_HOME_KEY/.claude/CLAUDE.md $claude_dir/CLAUDE.md"
  fi
  for f in "$claude_dir"/skills/*/SKILL.md "$claude_dir"/agents/*.md; do
    if [[ -f "$f" ]]; then
      echo "$INSTRUCTION_HOME_KEY/.claude/${f#"$claude_dir"/} $f"
    fi
  done
  if [[ -f "$repo/.claude/CLAUDE.md" ]]; then
    echo "<repo>/.claude/CLAUDE.md $repo/.claude/CLAUDE.md"
  fi
}

# Prints one line per problem, or nothing when every file and record
# passes.
instruction_size_problems() {
  local claude_dir="$1" repo="$2" limits="$3"
  local files keys key path size record limit entry_size entry_key
  local claude_found=1 repo_found=1

  if [[ ! -f "$claude_dir/CLAUDE.md" ]]; then
    claude_found=0
    echo "global instruction files not deployed ($claude_dir/CLAUDE.md not found)"
  fi
  if [[ -z "$repo" || ! -f "$repo/.claude/CLAUDE.md" ]]; then
    repo_found=0
    echo "the dotfiles repo's .claude/CLAUDE.md not found (repo: '${repo}'); set DOTFILES_REPO to the dotfiles checkout"
  fi

  # Each record needs a size (INSTRUCTION_RECORD_SIZE) and a file name, and no
  # file gets two records.
  local entry_keys=""
  while read -r entry_size entry_key || [[ -n "$entry_size" ]]; do
    if [[ -z "$entry_size" || "$entry_size" == \#* ]]; then
      continue
    fi
    if [[ -z "$entry_key" ]]; then
      echo "a record ('$entry_size') names no file; $INSTRUCTION_LIMITS_POINTER"
      continue
    fi
    entry_keys+="$entry_key"$'\n'
    if [[ ! "$entry_size" =~ $INSTRUCTION_RECORD_SIZE ]]; then
      echo "$entry_key has a bad size ('$entry_size'): a size is digits with no leading zero; $INSTRUCTION_LIMITS_POINTER"
    fi
  done <"$limits"
  while read -r entry_key; do
    if [[ -n "$entry_key" ]]; then
      echo "$entry_key has more than one record; $INSTRUCTION_LIMITS_POINTER"
    fi
  done <<<"$(sort <<<"$entry_keys" | uniq -d)"

  files="$(instruction_size_files "$claude_dir" "$repo")"

  while read -r key path; do
    if [[ -z "$key" ]]; then
      continue
    fi
    size="$(wc -c <"$path" | tr -d ' ')"
    record="$(while read -r entry_size entry_key || [[ -n "$entry_size" ]]; do
      if [[ "$entry_size" != \#* && "$entry_key" == "$key" ]]; then
        echo "$entry_size"
        break
      fi
    done <"$limits")"
    if [[ -n "$record" && ! "$record" =~ $INSTRUCTION_RECORD_SIZE ]]; then
      continue
    fi
    case "$key" in
      *CLAUDE.md)
        if [[ -z "$record" ]]; then
          echo "$key ($size bytes) has no record; $INSTRUCTION_LIMITS_POINTER"
          continue
        fi
        limit="$record"
        ;;
      *)
        limit="$INSTRUCTION_DEFAULT_LIMIT"
        if [[ -n "$record" && "$record" -gt "$limit" ]]; then
          limit="$record"
        fi
        ;;
    esac
    if [[ "$size" -gt "$limit" ]]; then
      echo "$key is $size bytes, over its limit of $limit; $INSTRUCTION_LIMITS_POINTER"
    fi
  done <<<"$files"

  # A record for a file that no longer exists (a renamed or deleted skill).
  # Skips records for the global files or the repo when they were reported
  # missing above, so they aren't also reported as stale.
  keys="$(cut -d' ' -f1 <<<"$files")"
  while read -r entry_size entry_key || [[ -n "$entry_size" ]]; do
    if [[ -z "$entry_size" || "$entry_size" == \#* || -z "$entry_key" ]]; then
      continue
    fi
    if [[ $claude_found -eq 0 && "$entry_key" == "$INSTRUCTION_HOME_KEY/"* ]] \
      || [[ $repo_found -eq 0 && "$entry_key" == "<repo>/"* ]]; then
      continue
    fi
    if ! grep -qxF "$entry_key" <<<"$keys"; then
      echo "$entry_key has a record but doesn't exist; $INSTRUCTION_LIMITS_POINTER"
    fi
  done <"$limits"
}

test_instruction_size() {
  section "Instruction File Sizes"

  local limits="$LIB_DIR/instruction-limits.txt"
  if [[ ! -f "$limits" ]]; then
    fail "limits file not found at $limits"
    return
  fi

  # Fixture cases: a throwaway ~/.claude and repo, checked against a throwaway
  # limits file.
  local tmp claude repo fixture_limits out
  tmp="$(mktemp -d)"
  claude="$tmp/claude"
  repo="$tmp/repo"
  mkdir -p "$claude/skills/small" "$claude/skills/big" "$claude/agents" \
    "$repo/.claude"
  fixture_limits="$tmp/limits.txt"

  # Writes a file of exactly $2 bytes.
  instruction_size_write_bytes() { head -c "$2" /dev/zero | tr '\0' 'x' >"$1"; }

  # Resets the fixture to files within their limits.
  instruction_size_reset_fixture() {
    rm -f "$claude"/skills/*/SKILL.md "$claude"/agents/*.md
    instruction_size_write_bytes "$claude/CLAUDE.md" 100
    instruction_size_write_bytes "$repo/.claude/CLAUDE.md" 100
    instruction_size_write_bytes "$claude/skills/small/SKILL.md" 100
    instruction_size_write_bytes "$claude/skills/big/SKILL.md" 20000
    instruction_size_write_bytes "$claude/agents/a.md" 100
    printf '%s\n' "# comment" "100 ~/.claude/CLAUDE.md" \
      "100 <repo>/.claude/CLAUDE.md" "20000 ~/.claude/skills/big/SKILL.md" \
      >"$fixture_limits"
  }

  # Removes the fixture limits file's lines that contain $1.
  instruction_size_drop_record() {
    grep -vF "$1" "$fixture_limits" >"$tmp/l"
    mv "$tmp/l" "$fixture_limits"
  }

  # Runs the check on the fixture. $1 describes the case; $2 is text the
  # output must contain, or empty when the case must pass; $3 overrides the
  # repo path (pass "" for no repo); $4 is text the output must not contain.
  instruction_size_check_case() {
    local desc="$1" want="$2" repo_arg="${3-$repo}" unwanted="${4-}"
    out="$(instruction_size_problems "$claude" "$repo_arg" "$fixture_limits")"
    if { [[ -z "$want" && -z "$out" ]] || [[ -n "$want" && "$out" == *"$want"* ]]; } \
      && [[ -z "$unwanted" || "$out" != *"$unwanted"* ]]; then
      pass "$desc"
    else
      fail "$desc (got: '${out}')"
    fi
  }

  instruction_size_reset_fixture
  instruction_size_check_case "files within their limits pass" ""

  instruction_size_write_bytes "$claude/skills/small/SKILL.md" 14999
  instruction_size_check_case "a skill under the default limit passes after growing" ""

  instruction_size_write_bytes "$claude/agents/a.md" 15001
  instruction_size_check_case "an agent over the default limit with no record fails" \
    "$INSTRUCTION_HOME_KEY/.claude/agents/a.md is 15001 bytes, over its limit of 15000"

  instruction_size_reset_fixture
  echo "500 ~/.claude/skills/small/SKILL.md" >>"$fixture_limits"
  instruction_size_write_bytes "$claude/skills/small/SKILL.md" 14000
  instruction_size_check_case "a skill recorded below the default limit gets the default limit" ""

  instruction_size_reset_fixture
  instruction_size_write_bytes "$claude/skills/big/SKILL.md" 20001
  instruction_size_check_case "a recorded skill that grows fails, pointing to the limits file's header" \
    "is 20001 bytes, over its limit of 20000; $INSTRUCTION_LIMITS_POINTER"

  instruction_size_reset_fixture
  instruction_size_write_bytes "$claude/skills/big/SKILL.md" 19000
  instruction_size_check_case "a recorded skill that shrinks passes" ""

  instruction_size_reset_fixture
  printf '%s' "$(cat "$fixture_limits")" >"$tmp/l" && mv "$tmp/l" "$fixture_limits"
  instruction_size_check_case "a last record with no trailing newline still counts" ""

  instruction_size_reset_fixture
  instruction_size_write_bytes "$repo/.claude/CLAUDE.md" 101
  instruction_size_check_case "the repo CLAUDE.md growing past its record fails" \
    "<repo>/.claude/CLAUDE.md is 101 bytes, over its limit of 100"

  instruction_size_reset_fixture
  instruction_size_drop_record "<repo>"
  instruction_size_check_case "the repo CLAUDE.md with no record fails" \
    "<repo>/.claude/CLAUDE.md (100 bytes) has no record"

  instruction_size_reset_fixture
  instruction_size_drop_record " ~/.claude/CLAUDE.md"
  instruction_size_check_case "the global CLAUDE.md with no record fails" \
    "$INSTRUCTION_HOME_KEY/.claude/CLAUDE.md (100 bytes) has no record"

  instruction_size_reset_fixture
  echo "100 ~/.claude/skills/gone/SKILL.md" >>"$fixture_limits"
  instruction_size_check_case "a record for a file that doesn't exist fails" \
    "$INSTRUCTION_HOME_KEY/.claude/skills/gone/SKILL.md has a record but doesn't exist"

  instruction_size_reset_fixture
  printf '20001\t~/.claude/skills/big/SKILL.md\n' >>"$fixture_limits"
  instruction_size_check_case "a file named twice in the limits file fails" \
    "$INSTRUCTION_HOME_KEY/.claude/skills/big/SKILL.md has more than one record"
  if [[ $(grep -c "more than one record" <<<"$out") -eq 1 ]]; then
    pass "a file named twice is reported once"
  else
    fail "a file named twice is reported once (got: '${out}')"
  fi

  instruction_size_reset_fixture
  echo "# 100 ~/.claude/CLAUDE.md" >>"$fixture_limits"
  instruction_size_check_case "a comment naming a recorded file isn't a duplicate" ""

  instruction_size_reset_fixture
  printf '%s\n' "# ~/.claude/skills/big/SKILL.md" "$(cat "$fixture_limits")" >"$tmp/l"
  mv "$tmp/l" "$fixture_limits"
  instruction_size_write_bytes "$claude/skills/big/SKILL.md" 20001
  instruction_size_check_case "a comment line naming a file, placed before its record, doesn't hide growth" \
    "skills/big/SKILL.md is 20001 bytes, over its limit of 20000"

  instruction_size_reset_fixture
  echo "lots ~/.claude/agents/a.md" >>"$fixture_limits"
  instruction_size_check_case "a size that isn't digits fails" \
    "$INSTRUCTION_HOME_KEY/.claude/agents/a.md has a bad size ('lots')"

  instruction_size_reset_fixture
  echo "0100 ~/.claude/agents/a.md" >>"$fixture_limits"
  instruction_size_check_case "a size with a leading zero fails" \
    "$INSTRUCTION_HOME_KEY/.claude/agents/a.md has a bad size ('0100')"

  instruction_size_reset_fixture
  echo "100" >>"$fixture_limits"
  instruction_size_check_case "a record with no file name fails" \
    "a record ('100') names no file" "$repo" "doesn't exist"

  instruction_size_reset_fixture
  instruction_size_check_case "no repo found fails, without calling its record stale" \
    ".claude/CLAUDE.md not found" "" "doesn't exist"

  instruction_size_reset_fixture
  rm "$claude/CLAUDE.md"
  instruction_size_check_case "global files not deployed fails, without calling records stale" \
    "global instruction files not deployed" "$repo" "doesn't exist"

  rm -rf "$tmp"

  # The real files. chezmoi deploys ~/.claude only on macOS, so elsewhere
  # there is nothing to check.
  local claude_dir="$HOME/.claude"
  if [[ ! -f "$claude_dir/CLAUDE.md" && "$(uname)" != "Darwin" ]]; then
    skip "Claude config isn't deployed on this OS"
    return
  fi
  local real_repo src problem
  real_repo="${DOTFILES_REPO:-}"
  if [[ -z "$real_repo" ]] && src="$(chezmoi source-path 2>/dev/null)"; then
    real_repo="$(dirname "$src")"
  fi
  out="$(instruction_size_problems "$claude_dir" "$real_repo" "$limits")"
  if [[ -z "$out" ]]; then
    pass "instruction files are within their size limits"
  else
    while IFS= read -r problem; do
      fail "$problem"
    done <<<"$out"
  fi
}
