# dotfiles

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/).

## Quick Start

```bash
# macOS / Linux
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply agilenut

# Windows (PowerShell)
(irm -useb get.chezmoi.io/ps1) | powershell -c -
chezmoi init --apply agilenut
```

On first run, you'll be prompted to select a profile:

- **personal** - Predefined settings for personal use (default)
- **custom** - Prompts for git name, email, and signing key

## Per-Machine Setup

Wire up git commit signing and chezmoi file encryption. Both need the 1Password
CLI: run `brew install --cask 1password-cli`, then enable Settings → Developer
→ Integrate with 1Password CLI.

**First-ever machine** - generate the age key and back it up:

```bash
mkdir -p ~/.config/chezmoi && age-keygen -o ~/.config/chezmoi/key.txt && chmod 600 ~/.config/chezmoi/key.txt
op document create ~/.config/chezmoi/key.txt --title "Chezmoi Age Key" --vault Private
```

**New machine** - restore from that backup:

```bash
fetch-chezmoi-age-key
```

Then on either, finish setup (re-init picks up only new prompts via `promptStringOnce`):

```bash
chezmoi init agilenut                  # paste the value after "public key:"
chezmoi apply
fetch-git-signing-key-personal
```

First-ever machine only - register the public key on GitHub once
(Settings → SSH and GPG keys → **New signing key**, paste
`~/.ssh/id_ed25519_git_signing_key_personal.pub`). Other machines reuse it.

### Add another signing identity

Create `Git Signing Key (<identity>)` in the relevant 1P vault, copy
`fetch-git-signing-key-personal` → `fetch-git-signing-key-<identity>`
and edit VAULT/ITEM/DEST, then add `[includeIf "gitdir:~/repos/<identity>/"]`
to git config pointing at a sibling identity-specific config file.

## Profiles

Packages and configuration are organized into profiles defined in `.chezmoidata.toml`:

| Category       | Scope              | Example                          |
| -------------- | ------------------ | -------------------------------- |
| **Core tools** | Global (all users) | fzf, bat, git, neovim, tmux, zsh |
| **Dev tools**  | Profile-specific   | go, shellcheck, shfmt            |
| **GUI apps**   | Profile-specific   | 1Password, VS Code, Alfred       |
| **Git config** | Profile-specific   | name, email, signing key         |

To create a work profile, add to `.chezmoidata.toml`:

```toml
[profiles.work.github]
  name = "Your Name"
  email = "you@company.com"

[profiles.work.packages.darwin]
  dev = ["terraform", "kubectl", "azure-cli"]

[[profiles.work.apps.casks]]
  name = "slack"
  app = "Slack"
```

Then set `profile = "work"` in `~/.config/chezmoi/chezmoi.toml`.

## What's Included

### Shell & Terminal

- **zsh** with [antidote](https://github.com/mattmc3/antidote) plugin manager
- **oh-my-posh** prompt with custom theme
- **Alacritty** terminal (macOS), from
  [agilenut/homebrew-tap](https://github.com/agilenut/homebrew-tap) because
  Homebrew disabled the official cask. macOS blocks the first launch of each
  new build; open it once, then approve it in System Settings → Privacy &
  Security
- Plugins: fzf-tab, fast-syntax-highlighting, zsh-autosuggestions

### Core Tools (all profiles)

- **tmux** - terminal multiplexer with TPM plugin manager
- **fzf** - fuzzy finder with custom keybindings (Ctrl-T, Ctrl-R, Alt-C)
- **fd** - fast file finder
- **bat** - cat with syntax highlighting
- **eza** - modern ls replacement
- **zoxide** - smart cd
- **ripgrep** - fast grep
- **tree** - directory tree viewer
- **neovim** - editor
- **git** with git-credential-manager (HTTPS auth)
- **mise** - Node, pnpm and .NET, at the version each repo pins (`.nvmrc`, `package.json`, `global.json`), else the global default. It is the only source of .NET; PowerShell comes from Microsoft's cask, which bundles its own

### Development Tools (personal profile)

- **go** - Go programming language
- **shellcheck** / **shfmt** - shell linting and formatting

### XDG Compliance

Environment variables configured for XDG Base Directory spec:

- Python: `PYTHON_HISTORY`, `PYTHONPYCACHEPREFIX`, `PYTHONUSERBASE`
- Go: `GOPATH`, `GOBIN`, `GOMODCACHE`
- pip: `require-virtualenv = true` safety net

### macOS Configuration

Privacy & security settings, Finder preferences, Dock behavior, keyboard shortcuts.

### GUI Apps (macOS)

VSCode, 1Password, Firefox, Chrome, Alfred, Rectangle Pro, and more via Homebrew casks.

## Daily Usage

Edit files under `home/`, never the deployed copies.
[docs/deployment.md](docs/deployment.md) covers how source files map to
targets, the diff and apply loop, applying from a worktree, reading
`chezmoi status`, and recovering an edit made to a deployed copy.

## Updates (macOS)

_A scheduled job keeps CLI tools patched; `update` does the rest by hand._

`update` upgrades everything with
[topgrade](https://github.com/topgrade-rs/topgrade): Homebrew, the App Store,
mise, uv tools, npm, .NET tools, VS Code extensions, Claude Code, compose
images, and macOS updates. A launchd job runs the steps that don't ask for a
password once a day from 05:00.

When something needs you, the tmux status bar ends with a warning icon and a
count (red for a failed or missed run). `update-status` lists each item and
what to run. After a Claude Code upgrade, `claude-refresh` moves open
sessions to the new version.

[docs/updates.md](docs/updates.md) covers what the daily job skips, logs,
failures, dotfiles drift, and which images it pulls.

## Testing

```bash
# Run automated tests (installed version)
dotfiles-test --auto-only

# Run with manual tests (interactive, best in tmux)
tmux new-session
dotfiles-test
```

**Testing from source** (during development, before `chezmoi apply`):

- VS Code: `Cmd+Shift+P` → "Tasks: Run Test Task"
- Terminal: `./home/dot_local/bin/executable_dotfiles-test`

**Note**: Some tests require:

- **sudo** - Firewall and security tests (run interactively)
- **Full Disk Access** - Safari preference tests (grant in System Settings > Privacy)

**Repo scripts** in `tools/` aren't deployed, so dotfiles-test doesn't
cover them. A pre-commit hook runs the
[bats](https://github.com/bats-core/bats-core) tests in `tools/tests/`; run
it by hand with `pre-commit run bats --all-files`.

### CI

Tests run on each pull request via GitHub Actions. To test a branch without a
pull request, start the "Test Dotfiles" workflow by hand from the Actions tab.

`tools/setup-github-repo.sh` sets the repository's GitHub settings,
including the `main` ruleset with its required checks and the list of
actions allowed to run. Re-running it puts back anything changed in the
UI; `--check` compares the live settings with the declared ones and
changes nothing. `--help` covers exit codes and the one setting that has no
API.

Each action is referenced by an exact version and pinned to a commit in
`.github/workflows/actions.lock`, which CI verifies; Dependabot updates the
tag and the lockfile together. The repository requires SHA pinning, and GitHub
counts a lockfile entry as pinned. So GitHub refuses to run a workflow that
references an action by tag when the lockfile has no entry for it.

Dependabot's pull requests merge themselves once the required checks pass. To
stop one, close it. Before pushing your own fix to one, run
`gh pr merge --disable-auto <number>`: auto-merge stays on after a push by
someone with write access. `.github/workflows/automerge.yml` turns on
auto-merge as the `agilenut-automerge` GitHub App. Every Dependabot pull
request here edits files under `.github/workflows/`, and merging that needs the
Workflows permission, which the App has and `GITHUB_TOKEN` can't hold.

The App's client ID and private key are the `AUTOMERGE_APP_CLIENT_ID` and
`AUTOMERGE_APP_PRIVATE_KEY` secrets, stored only as Dependabot secrets. If
they're missing or the App isn't installed here, the `automerge` check fails
on each Dependabot pull request, and the pull request waits to be merged by
hand. `tools/setup-github-repo.sh` reports a missing secret but never stores
one. To recreate them, install the App on this repository, then:

```sh
gh secret set AUTOMERGE_APP_CLIENT_ID --app dependabot --body "<client-id>"
op read "op://<vault>/<item>/<key>.pem" \
  | gh secret set AUTOMERGE_APP_PRIVATE_KEY --app dependabot
```

1Password has no **Copy Secret Reference** for an attached file. To build the
`op://` path, copy the reference for a field on the same item, keep its vault
and item parts, and add the file name (`<key>.pem` above), preceded by the
file's section only if it is in one.

## Development

### Repository Structure

```text
dotfiles/
├── home/                           # Chezmoi source directory
│   ├── dot_zshenv                  # → ~/.zshenv
│   ├── dot_config/                 # → ~/.config/
│   │   ├── zsh/                    # Shell configuration
│   │   ├── git/config.tmpl         # Git config (templated)
│   │   └── ...
│   ├── dot_local/bin/              # → ~/.local/bin/ (scripts)
│   ├── dot_local/lib/dotfiles-test # Test library
│   ├── dot_claude/                 # Claude Code config
│   └── .chezmoiscripts/            # Scripts run during apply
├── .chezmoi.toml.tmpl              # User config (name, email)
├── .chezmoiroot                    # Points to home/
└── .claude/                        # Project-specific Claude config
```

### Pre-commit Hooks

```bash
# Install hooks
brew install pre-commit && pre-commit install

# Run manually
pre-commit run --all-files
```

Hooks: shfmt (shell formatting), shellcheck (linting), taplo (TOML), prettier, markdownlint.

`pre-commit install` wires the pre-commit, pre-push, and commit-msg hooks
together - the config sets `default_install_hook_types`, so no extra flags are
needed. The commit-msg hook rejects attribution trailers (`Co-Authored-By:`
naming a model, `Claude-Session:`, "Generated with Claude Code"); CI re-checks
every commit on a PR, since a hook only runs for whoever installed it.

## Platform Support

| Feature         | macOS       | Linux             | Windows |
| --------------- | ----------- | ----------------- | ------- |
| Shell (zsh)     | ✅          | ✅                | ❌      |
| Git config      | ✅          | ✅                | ✅      |
| Alacritty       | ✅          | ❌                | ❌      |
| Package install | ✅ Homebrew | ✅ apt/pacman/dnf | ❌      |
