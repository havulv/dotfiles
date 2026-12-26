# Dotfiles

Personal dotfiles, managed with [mise](https://mise.jdx.dev). mise installs
every tool and runtime and runs the tasks below. Homebrew is used only for fonts.

## New machine

```sh
curl https://mise.run | sh                       # installs ~/.local/bin/mise
git clone git@github.com:havulv/dotfiles.git ~/havulv/dotfiles
cd ~/havulv/dotfiles
mise trust && mise run dotfiles:bootstrap
exec zsh -l
```

`dotfiles:bootstrap` turns on the git hooks, runs `link`, then `mise install` (global tools), then
`vim-plugins`, then `fonts` (macOS only, needs Homebrew).

## Layout

```
home/<package>/...     files mirrored into $HOME (all platforms)
linux/<package>/...    files mirrored into $HOME on Linux only (Arch: i3, X, systemd, ...)
linux/packages.txt     pacman/yay packages from the old Arch install
mise.toml              includes the dotfiles tasks for a fresh clone; `check`, `lint`
tests/                 scripts behind `mise run check`
vim-plugins.txt        vim plugins, installed as native vim packages
Brewfile               fonts
```

`home/mise/.config/mise/config.toml` holds the global tool list and environment, and
`home/mise/.config/mise/tasks/dotfiles/` holds the `dotfiles:*` tasks. Both are linked
into `~/.config/mise/`, so the tools and tasks work from any directory, not just
this repo.

## Tasks

Run these from any directory (`check` and the tasks below it only inside the repo).

| Task | What it does |
|---|---|
| `mise run dotfiles:link [pkg...]` | Symlinks each file into `$HOME`. `--dry-run` previews; anything in the way is backed up to `~/.local/state/dotfiles/backup/`. |
| `mise run dotfiles:unlink` | Removes every symlink that points into this repo. |
| `mise run dotfiles:vim-plugins` | Clones or updates the plugins in `vim-plugins.txt` into `~/.vim/pack/dotfiles/start`. `--prune` removes unlisted plugins. |
| `mise run dotfiles:fonts` | `brew bundle` from the Brewfile. |
| `mise run check` | Runs every check below. CI runs it on Linux only, so run it on a Mac before pushing. |
| `mise run lint` | Runs shellcheck on the scripts and actionlint on the workflows. |
| `mise run 'syntax:*'` | Parses the zsh, TOML and JSON files. |
| `mise run secrets` | Scans the git history with gitleaks. |
| `mise run 'test:*'` | Tests the Claude hook and settings, and `dotfiles:link`. |
| `mise run hooks` | Turns on the pre-commit hook, which runs `check` and scans staged changes for secrets. Once per clone; `dotfiles:bootstrap` does it too. |

## Common changes

- **Add a tool:** `mise use -g ripgrep`, then commit `home/mise/.config/mise/config.toml`.
  Python CLIs use the `pypi:` backend (`mise use -g pypi:httpie`), which installs with `uv tool install`.
- **Add a config file:** put it under `home/<app>/` at its path relative to `$HOME`, then run `mise run dotfiles:link <app>`.
- **Claude Code:** `home/claude/` holds the global `settings.json`, `CLAUDE.md` and hooks. `require-worktree.sh` denies edits
  in a repo's main checkout; start with `CLAUDE_ALLOW_MAIN_CHECKOUT=1 claude` to bypass it. It needs `jq` (in the global mise config).
- **Add a vim plugin:** add its URL (and optionally a tag or commit to pin) to `vim-plugins.txt`, then run `mise run dotfiles:vim-plugins`.

## Secrets and per-machine settings (not in the repo)

- `~/.env`: `KEY=value` lines, loaded into every shell by mise (`[env] _.file`).
- `~/.zshrc.local`: shell overrides for this machine.
- `~/.config/git/local`: work identity, signing keys, etc. (included by the git config).
