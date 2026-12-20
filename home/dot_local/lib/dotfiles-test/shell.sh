#!/usr/bin/env bash
# Shell configuration tests

test_environment_variables() {
  section "Environment Variables"

  # These need to be checked in zsh context
  test_env_exists "XDG_BIN_HOME"
  test_env_exists "XDG_CACHE_HOME"
  test_env_exists "XDG_CONFIG_HOME"
  test_env_exists "XDG_DATA_HOME"
  test_env_exists "XDG_STATE_HOME"
  test_env_exists "ZDOTDIR"
  test_env_exists "LS_COLORS"
  test_env_exists "LSCOLORS"
  test_env_exists "FZF_DEFAULT_OPTS"
  test_env_exists "GOPATH"
  test_env_exists "GOBIN"
  test_env_exists "GOMODCACHE"
  test_env_exists "PYTHON_HISTORY"
  test_env_exists "PYTHONPYCACHEPREFIX"
  test_env_exists "PYTHONUSERBASE"

  # shellcheck disable=SC2016 # Single quotes intentional - passed to zsh
  if zsh_check '[[ "$CLICOLOR" == "1" ]]'; then
    pass "CLICOLOR=1"
  else
    fail "CLICOLOR not set to 1"
  fi

  # Login shell, because brew shellenv in .zprofile is what exports FPATH.
  local login_env
  login_env=$(env -i HOME="$HOME" USER="$USER" TERM="${TERM:-xterm-256color}" PATH="$PATH" \
    zsh -l -c 'command env' 2>/dev/null)
  if command -v brew &>/dev/null && ! grep -q '^HOMEBREW_NO_ANALYTICS=1$' <<<"$login_env"; then
    fail "login shell env lacks HOMEBREW_NO_ANALYTICS=1 (.zprofile didn't run?), so the FPATH check can't run"
  elif grep -q '^FPATH=' <<<"$login_env"; then
    fail "login shell exports FPATH (children inherit a versioned zsh functions dir)"
  else
    pass "login shell doesn't export FPATH"
  fi
}

test_completion_system() {
  section "Completion System"

  if zsh_check 'type compdef &>/dev/null'; then
    pass "compdef function exists (compinit loaded)"
  else
    fail "compdef not found (compinit not loaded)"
  fi

  if zsh_check 'zmodload -L 2>/dev/null | grep -q complist'; then
    pass "zsh/complist module loaded"
  else
    fail "zsh/complist module not loaded"
  fi

  if zsh_check 'zstyle -L ":fzf-tab:*" &>/dev/null'; then
    pass "fzf-tab zstyles configured"
  else
    fail "fzf-tab zstyles not found"
  fi

  # Verify fzf-tab has color flags configured
  if zsh_check 'zstyle -L ":fzf-tab:*" fzf-flags 2>/dev/null | grep -q "color"'; then
    pass "fzf-tab color styles configured"
  else
    fail "fzf-tab color styles not found"
  fi

  # npm completion (loaded via mise or npm itself)
  if command -v npm &>/dev/null; then
    if zsh_check 'type _npm &>/dev/null || type _npm_completion &>/dev/null'; then
      pass "npm completion function loaded"
    else
      fail "npm completion function not found"
    fi
  else
    skip "npm not installed"
  fi
}

test_plugins_loaded() {
  section "Plugins"

  if zsh_check 'type _zsh_highlight &>/dev/null'; then
    pass "fast-syntax-highlighting loaded"
  else
    fail "fast-syntax-highlighting not loaded"
  fi

  # shellcheck disable=SC2016 # Single quotes intentional - passed to zsh
  if zsh_check '[[ -n "$ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE" ]] || type autosuggest-accept &>/dev/null'; then
    pass "zsh-autosuggestions loaded"
  else
    fail "zsh-autosuggestions not loaded"
  fi

  if zsh_check 'type fzf-tab-complete &>/dev/null'; then
    pass "fzf-tab loaded"
  else
    fail "fzf-tab not loaded"
  fi
}

test_prompt_configured() {
  section "Prompt Configuration"

  if zsh_check 'type _omp_precmd &>/dev/null'; then
    pass "oh-my-posh precmd hook installed"
  else
    fail "oh-my-posh precmd hook not found"
  fi
}

test_color_output() {
  section "Color Output Detection"

  if command -v eza &>/dev/null; then
    local eza_output
    eza_output=$(eza --color=always / 2>/dev/null | head -1 || true)
    if has_ansi_codes "$eza_output"; then
      pass "eza produces ANSI color codes"
    else
      fail "eza not producing color output"
    fi
  else
    skip "eza not installed"
  fi

  # Test man page colors via less_termcap
  if command -v man &>/dev/null; then
    local man_output
    # Use zsh to get the less_termcap settings, then run man
    man_output=$(zsh_check 'MANPAGER="less" man -P "head -50" ls 2>/dev/null' || true)
    if has_ansi_codes "$man_output"; then
      pass "man pages produce ANSI color codes"
    else
      # Check if less_termcap is configured
      # shellcheck disable=SC2016 # Single quotes intentional - passed to zsh
      if zsh_check '[[ -n "${less_termcap[md]}" ]]'; then
        pass "less_termcap configured (colors may vary by terminal)"
      else
        fail "man page colors not configured"
      fi
    fi
  else
    skip "man not installed"
  fi

  if command -v bat &>/dev/null; then
    local bat_output
    # Create a temp file to test bat
    local tmpfile
    tmpfile=$(mktemp)
    echo 'echo "hello"' >"$tmpfile"
    bat_output=$(bat --color=always --style=plain "$tmpfile" 2>/dev/null)
    rm -f "$tmpfile"
    if has_ansi_codes "$bat_output"; then
      pass "bat produces ANSI color codes"
    else
      fail "bat not producing color output"
    fi
  else
    skip "bat not installed"
  fi

  if command -v oh-my-posh &>/dev/null; then
    local omp_output
    omp_output=$(oh-my-posh print primary 2>/dev/null)
    if has_ansi_codes "$omp_output"; then
      pass "oh-my-posh produces ANSI color codes"
    else
      fail "oh-my-posh not producing color output"
    fi
  else
    skip "oh-my-posh not installed"
  fi
}

test_config_files() {
  section "Configuration Files"

  local config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

  if [[ -f "$config_home/bat/config" ]]; then
    pass "bat config exists"
  else
    fail "bat config not found"
  fi

  if [[ -f "$config_home/fd/fd.ignore" ]]; then
    pass "fd ignore exists"
  else
    fail "fd ignore not found"
  fi

  local git_cfg="$config_home/git/config"
  if [[ -f "$git_cfg" ]]; then
    pass "git config exists"

    # TPM clones from https://git::@github.com/...; with a credential helper,
    # git saves "git" as a second GitHub account and GCM then asks which to
    # use. git applies every matching credential section in file order, while
    # --get-urlmatch returns only the best match, so the order is checked too.
    local tpm_helper own_helper base_line tpm_line
    tpm_helper=$(git config --file "$git_cfg" --get-urlmatch credential.helper https://git@github.com/x 2>/dev/null || true)
    own_helper=$(git config --file "$git_cfg" --get-urlmatch credential.helper https://github.com/x 2>/dev/null || true)
    base_line=$(grep -n -m1 '^\[credential\]' "$git_cfg" | cut -d: -f1 || true)
    tpm_line=$(grep -n -m1 '^\[credential "https://git@github.com"\]' "$git_cfg" | cut -d: -f1 || true)
    if [[ -z "$tpm_helper" && -n "$own_helper" && -n "$base_line" && -n "$tpm_line" && "$tpm_line" -gt "$base_line" ]]; then
      pass "no credential helper for github.com's git user (TPM), one for your own"
    else
      fail "credential helper for git@github.com: '$tpm_helper' (section line ${tpm_line:-none}, after [credential] at ${base_line:-none}), for github.com: '$own_helper'"
    fi

    # GCM's macOS installer rewrites [credential] as git writes it; any other
    # layout, down to the trailing space, shows up as drift after each upgrade.
    if [[ "$(uname)" == "Darwin" && -n "$base_line" ]]; then
      local cred_lines
      cred_lines=$(sed -n "$((base_line + 1)),$((base_line + 2))p" "$git_cfg")
      if [[ "$cred_lines" == $'\thelper = \n\thelper = /usr/local/share/gcm-core/git-credential-manager' ]]; then
        pass "[credential] is in the layout GCM's installer writes"
      else
        fail "[credential] layout differs from GCM's: $(printf '%q' "$cred_lines")"
      fi
    fi
  else
    fail "git config not found"
  fi

  if [[ -f "$config_home/git/ignore" ]]; then
    pass "git ignore exists"
  else
    fail "git ignore not found"
  fi

  if [[ -f "$config_home/zsh/.zshrc" ]]; then
    pass "zshrc exists"
  else
    fail "zshrc not found"
  fi

  if [[ -d "$config_home/zsh/zshrc.d" ]]; then
    local count
    count=$(find "$config_home/zsh/zshrc.d" -name "*.zsh" 2>/dev/null | wc -l | tr -d ' ')
    pass "zshrc.d exists with $count modules"
  else
    fail "zshrc.d directory not found"
  fi

  if [[ -f "$config_home/pip/pip.conf" ]]; then
    pass "pip config exists"
  else
    fail "pip config not found"
  fi
}

test_fzf_keybindings() {
  section "FZF Keybindings"

  if zsh_check 'bindkey | grep -q fzf-file-widget'; then
    pass "CTRL-T (fzf-file-widget) bound"
  else
    fail "CTRL-T not bound to fzf-file-widget"
  fi

  if zsh_check 'bindkey | grep -q fzf-cd-widget'; then
    pass "ALT-C (fzf-cd-widget) bound"
  else
    fail "ALT-C not bound to fzf-cd-widget"
  fi

  if zsh_check 'bindkey | grep -q fzf-history-widget'; then
    pass "CTRL-R (fzf-history-widget) bound"
  else
    fail "CTRL-R not bound to fzf-history-widget"
  fi
}

test_aliases_defined() {
  section "Aliases"

  if zsh_check 'alias ls 2>/dev/null | grep -q eza'; then
    pass "ls aliased to eza"
  elif zsh_check 'alias ls &>/dev/null'; then
    pass "ls alias defined"
  else
    fail "ls alias not defined"
  fi

  if zsh_check 'alias ll &>/dev/null'; then
    pass "ll alias defined"
  else
    fail "ll alias not defined"
  fi

  if zsh_check 'alias la &>/dev/null'; then
    pass "la alias defined"
  else
    fail "la alias not defined"
  fi
}
