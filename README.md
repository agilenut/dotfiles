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

Wire up git commit signing and chezmoi file encryption, and set up Alacritty,
which needs a step before your first `chezmoi apply` on a machine that already
has Homebrew's `alacritty` cask. The signing and encryption steps need the
1Password CLI:
`brew install --cask 1password-cli`, then enable Settings → Developer →
Integrate with 1Password CLI.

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

### Alacritty

Homebrew disabled the official `alacritty` cask because the upstream `.dmg` is
ad-hoc signed rather than notarized, so these dotfiles install it from
[agilenut/homebrew-tap](https://github.com/agilenut/homebrew-tap) instead. That
tap is personally maintained, with no required pull-request review, and brew
runs its cask code as your user.

Before your first `chezmoi apply` on a machine that already has the official
cask, quit Alacritty and run `brew uninstall --cask alacritty` from another
terminal. The package install skips a cask already installed as
`Alacritty.app`, so it would otherwise report success without installing from
the tap. If an apply already ran and you want the tap's build, that same
uninstall followed by `brew install --cask agilenut/tap/alacritty` switches the
install over; replacing the app bundle can drop Alacritty's entries in Privacy
& Security (Accessibility, Full Disk Access), so re-check those if you had
granted any.

To see which build Homebrew installed, read its install receipt for the cask:

```bash
jq -r .source.tap "$(brew --prefix)/Caskroom/alacritty/.metadata/INSTALL_RECEIPT.json"
```

It prints the tap the install came from: `homebrew/cask` for the official build
and `agilenut/tap` for the build from the tap. The receipt is plain JSON, so on
a machine that hasn't applied yet and has no `jq`, `cat` the file and read the
`source.tap` field.

A `null`, or an error opening the file, means Homebrew left no receipt for this
install: it sometimes installs a cask without writing one, and a bundle that
never came from Homebrew has none either. Which of those you have is a
read-only check - whether `"$(brew --prefix)/Caskroom/alacritty"` exists at all.
If it does, Homebrew installed this build and that entry holds the `alacritty`
token, so clearing it with `brew uninstall --cask alacritty` is what frees the
token when you switch builds. If it doesn't, the bundle never came from
Homebrew, and deleting it by hand is the only way.

Note that the uninstall is one-way for the official build: Homebrew disabled
that cask for failing the Gatekeeper check, so it refuses to install it again,
and the tap's is then the only build it will install.

`brew list --cask agilenut/tap/alacritty` is no help here either, because with
no receipt it exits 0 without checking which cask installed the app. Nor is
`brew info --cask`, in any state: it reports whatever cask file it can load,
which says nothing about what is installed.

The receipt says which cask installed the app, not whether the tap is on this
machine. `brew tap` lists the taps that are, and `brew untap agilenut/tap`, in
the back-out paragraph below, removes this one.

macOS blocks the first launch of an app it cannot verify. Launch Alacritty,
then approve it in System Settings → Privacy & Security. Expect that prompt
again after each upgrade: the signature covers one exact build, so approving
one version says nothing about the next. Approve a later prompt only when it
follows an upgrade you expected. The prompt is not a check on the tap: that
code runs on any command that reads the cask file, including the daily update
job, not only at install.

To install without Alacritty, run the init and the apply as separate commands.
The Quick Start one-liner applies as it clones, so it leaves no chance to edit
anything first.

1. From your home directory, run
   `sh -c "$(curl -fsLS get.chezmoi.io)" -- init agilenut`. It clones the repo
   to `~/.local/share/chezmoi` and leaves chezmoi at `~/bin/chezmoi`.
2. Remove the `agilenut/tap/alacritty` entry from
   `~/.local/share/chezmoi/home/.chezmoidata.toml` and the
   `check_app "Alacritty"` line from
   `~/.local/share/chezmoi/home/dot_local/lib/dotfiles-test/packages.sh`.
3. Run `~/bin/chezmoi apply`.

On a machine where an apply already installed Alacritty from the tap and you
would rather not keep it, back out with
`brew uninstall --cask agilenut/tap/alacritty` and `brew untap agilenut/tap`,
then make those same two edits so a later apply doesn't reinstall it. If the
official cask is what you have, `brew uninstall --cask alacritty` is the form
that matches.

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
- **Alacritty** terminal (macOS), installed from
  [agilenut/homebrew-tap](https://github.com/agilenut/homebrew-tap) instead of
  Homebrew's official cask. [Alacritty](#alacritty) under Per-Machine Setup has
  the reason, what trusting that tap means, and how to install these dotfiles
  without Alacritty.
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

### CI

Tests run on each pull request via GitHub Actions. To test a branch without a
pull request, start the "Test Dotfiles" workflow by hand from the Actions tab.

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
