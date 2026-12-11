---
name: dotfiles
description: "Use when the user asks to change their global Claude config (CLAUDE.md, settings, keybindings), a skill, agent, or hook under ~/.claude, or a shell, terminal, editor, or git config (zsh, tmux, nvim, alacritty, Karabiner, launchd jobs, themes), from any project. Also before running chezmoi apply, add, edit, or update, and when a deployed file has drifted from its source."
user-invocable: true
argument-hint: "[file or change]"
---

# Dotfiles Skill

_The steps behind the `## Dotfiles` rules in global CLAUDE.md: find the
source, edit it in the dotfiles repo, deploy only what changed, and recover
an edit made to a deployed copy._

`docs/deployment.md` in the dotfiles repo explains why each step exists.
The repo's `.claude/CLAUDE.md` has its own rules and commands (what to ask
before applying, tests, pre-commit, theme regeneration); read it before
deploying or committing.

## Step 1: Find the source

_Work out whether chezmoi deploys the file and where its source is._

- `chezmoi source-path` with no target prints the source directory: the
  main checkout's `home/`. The repo is its parent. "The main checkout"
  below means that repo.
- `chezmoi source-path <target>` prints the source of a managed file. It
  exits non-zero when chezmoi doesn't manage the target.
- Not managed (memory, logs, plans, `recap.toml`, `review-preferences.md`,
  skills in `~/.claude/skills/synced/`): edit it in place and stop here.
- A new file: put it in the source folder for its target folder
  (`chezmoi source-path <target folder>`). A new top-level folder follows
  chezmoi's naming; the deployment doc's "Source and target" lists the
  source-name prefixes and suffixes.
- Source ends in `.tmpl`: edit the template, then check what it renders
  with `chezmoi cat <target>`. A script under `.chezmoiscripts/` deploys no
  target, so render it with `chezmoi execute-template < <source>`. Both read
  the main checkout without the `-S`/`-W` flags from Step 3, so pass them
  when the work is in a worktree.
- Source ends in `.age` (encrypted): you can't edit it. Ask the user to run
  `chezmoi edit <target>` (with the `-S`/`-W` flags from Step 3 when the
  work is in a worktree); don't decrypt it or re-add it yourself.

## Step 2: Edit in the dotfiles repo

_The change is dotfiles work, not an edit in the current project._

- In a session in the dotfiles repo: work on this session's branch or
  worktree, per the repo's workflow.
- From another project: leave the main checkout alone. It is the
  configured chezmoi source for every session, so switching its branch
  changes what every apply deploys. Make a worktree instead, after a
  `git -C <repo> fetch`:
  `git -C <repo> worktree add --no-track -b <branch> <repo>--<branch-slug> origin/main`.
  Use absolute paths (`<repo>` is absolute, so `<repo>--<branch-slug>` is
  its sibling) and name the branch per the global Git rules. After the
  branch merges, remove it with `git -C <repo> worktree remove <path>`.
- Edit the source with the Edit tool.
- If an app also writes the file, keep the source in the app's own format,
  order, and mode, and keep formatters off it. Known cases are in the
  deployment doc's "Files an app rewrites"; an `M` in the first column of
  `chezmoi status`, or a diff that reformats the whole file, points to a new
  one. To adopt the app's format, copy the deployed file over the source
  once its diff shows only formatting and changes you mean to keep.
- Edit a deployed copy only when the user explicitly asks for that. Use
  the Edit tool, not Bash: Claude Code prompts before an Edit under
  `~/.claude` or outside the project, which leaves the user the choice,
  and an auto-mode Bash write may not prompt at all. Then ask "Bring this
  into the source now? y/n" (recommend y: the next apply reverts it), and
  if yes, follow Recover, below.

## Step 3: Deploy

_Apply only the files you changed, after checking for changes you didn't
make._

From a worktree, add `-S <worktree>/home -W <worktree>` to every chezmoi
command in this step except the ones a step says to run from the main checkout
(item 2, and item 6's repeat); without them chezmoi reads the main checkout.

Ask the user before applying scripts, macOS defaults, or system-wide changes.
A `.chezmoidata.toml` edit to a list this machine renders changes what the
package script renders to, so the next apply runs that script again. It walks
every package in the lists, skipping what is already installed, so that apply
prints a long log and takes far longer than a file apply. Say so when you ask.
For a cask the script treats an existing `.app` as installed, so a success line
in its log says only that the bundle is there, not which cask installed it.
Don't tell the user the app came from the cask `.chezmoidata.toml` names on the
strength of that line; the repo README's Alacritty section has the check that
answers it.

1. Check the main checkout with `git -C <repo> status`:
   - On main and clean: `git -C <repo> pull`, so merged work doesn't show
     up as a difference.
   - On this session's own branch: its diff includes your change; read it
     that way.
   - On another branch, or dirty: its diff mixes in work that was never
     deployed. Don't switch it, since another session may own it. Ask the
     user whether to wait, or go on and judge only by the worktree diff
     (step 3).
2. Run `chezmoi diff <target>` from the main checkout (no `-S`/`-W`). Skip
   this for a new target; there is nothing to compare. Any difference you
   didn't make is an edit to the deployed copy or another branch's change
   that was applied before it merged, and applying would revert it. Stop,
   say which you think it is, and offer:
   - (a) bring it into the source first (Recover, below) - recommend for
     an edit to the deployed copy
   - (b) wait until the other branch merges - recommend for another
     branch's applied change
   - (c) apply anyway and lose it
3. From a worktree, run the same diff with `-S`/`-W` and check it shows
   only your change.
4. Apply named targets only: `chezmoi apply -v <target>...`. A bare
   `chezmoi apply` deploys everything that differs, and with no terminal it
   stops at the first file that changed since chezmoi wrote it, applying
   nothing. For a new file in a new folder, name the folder; chezmoi won't
   create it from a file target.
   - A script has no target, so `chezmoi apply --include=scripts` is what runs
     scripts without deploying files. It runs every script chezmoi considers
     pending, not only the one you meant, so list those with
     `chezmoi status --include=scripts` and name them in the ask: the scripts in
     `.chezmoiscripts/` change the machine outside `~`, installing packages,
     setting macOS defaults and editing `/etc/pam.d` among them. Say that from a
     worktree they run the branch's rendered versions, not main's, and offer to
     show one first with `chezmoi execute-template < <source>`. Status prints
     each script as its source file without the `run_*` prefix and `.tmpl`, so
     the source is the matching file under `home/.chezmoiscripts/`, in the same
     subfolder if the name has one.
5. Run `chezmoi diff <target>` again (with the same flags) and confirm it is
   empty.
   - For a file an app also writes, make the app save without a real
     change, then run the diff once more; it should stay empty. Run a
     setup command yourself (`git-credential-manager configure`); for a GUI
     app, ask the user to toggle a setting and back.
6. After the branch merges: if the main checkout is on main and clean, run
   `git -C <repo> pull`, then repeat steps 2, 4, and 5 from it. If it
   isn't, tell the user the merged change deploys once it is back on main.

## Step 4: Finish what an apply doesn't do

_Some changes need another step before they take effect. The deployment doc's
"When an apply isn't enough" table has the full list._

- `settings.json` or a hook: a running Claude Code session keeps its
  settings; start a new session to test.
- Shell config: open a new shell, or `exec zsh`.
- A deleted or renamed source file: the old target stays deployed. Add it
  to `home/.chezmoiremove`.
- A new prompt in `.chezmoi.toml.tmpl`: the user runs `chezmoi init`.
- A `run_once_` script that hasn't changed won't run again. To make one run
  again, delete that script's own state entry; deleting the whole `scriptState`
  bucket instead re-runs every script, package installs and macOS defaults
  included. Ask the user before either, and tell them the delete alone changes
  nothing: the scripts apply is what runs it, and a named-target apply won't.
  Use Step 3's `--include=scripts` apply, with everything that item asks for.
  The deployment doc's "When an apply isn't enough" section has the hash lookup
  and both deletes.

## Recover an edit made to a deployed copy

_Bring the change into the source without losing anything else._

1. `chezmoi diff <target>` shows the deployed edit (as lines apply would
   remove).
2. Copy that change into the source file by hand, on a dotfiles branch.
   Don't use `chezmoi add`: it copies the whole deployed file, including
   any other drift and another branch's applied changes.
3. If the diff holds changes the user didn't mention, ask which to keep.
4. Deploy as in Step 3; the diff should end up empty.
