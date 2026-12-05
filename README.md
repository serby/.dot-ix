# .dot-ix

Personal zsh, tmux, git and vim setup that behaves the same on macOS and Linux. Public: nothing machine- or work-specific lives here; that goes in a local layer (below).

## Install

```sh
git clone https://github.com/serby/.dot-ix.git ~/.dot-ix && ~/.dot-ix/install.sh
```

Linux needs `git` and `curl` to clone; the installer adds zsh and tmux with the system package manager when they are missing. Options: `--dry-run`, `--no-packages`, `--toolchains` (Node LTS, Bun, Rust), `--macos-defaults`.

The installer is safe to re-run. It writes one-line loaders in your home directory, so `~/.zshrc` is just:

```zsh
source "$HOME/.dot-ix/zsh/zshrc"
```

Existing files are backed up (`*.pre-dot-ix-<date>`) and kept below the loader line, and anything an installer appends later keeps working.

## What you get

- **zsh** without a framework: fast start (cached tool init, daily `compinit`), per-terminal history in `~/.local/state/zsh/history`, autosuggestions, syntax highlighting, substring history search on Up/Down, fzf-tab completion, fzf on Ctrl-R / Ctrl-T / Alt-C, `z` (zoxide), mise auto-switching, Starship prompt (built-in fallback when Starship is missing).
- **tmux** 3.2+: mouse, 100k scrollback, splits and windows in the current directory, clipboard that works locally and over SSH (OSC 52 + `clip`), session picker (`prefix f`, or `tm`), nested-tmux toggle (`F12`), orange accent when on a remote host, session save/restore (tmux-resurrect, `prefix C-s` / `C-r`).
- **CLI tools** from mise, same versions everywhere: starship, fzf, zoxide, eza, bat, fd, ripgrep, delta, jq (`mise/config.toml`, linked into `~/.config/mise/conf.d/`).
- **git** defaults: zdiff3 conflicts, histogram diffs, rerere, auto-stash rebases, `push.autoSetupRemote`, delta pager, aliases (`lg`, `st`, `recent`, `amend`, …).
- **Commands**: `dotix update | doctor | bench | try`, `tm`, `clip` (`pbcopy`/`pbpaste` also work on Linux), `code-wait`.

## Layout

```
zsh/zshenv         every zsh: PATH, XDG dirs, editor (fast, silent)
zsh/zprofile       login shells: restores PATH order after macOS path_helper
zsh/zshrc          interactive: loads zsh/lib/*.zsh, zsh/os/<os>.zsh, then the local layer
zsh/plugins.txt    zsh plugin list
tmux/tmux.conf     tmux
starship/          prompt
git/config, ignore git
mise/config.toml   CLI tools
vim/vimrc          vim (Awesome Vim setup when installed)
bin/               scripts on PATH
install.sh         installer; install/Brewfile, install/macos-defaults.sh
local.example/     template for the local layer
```

## Local and work layer

Put anything private or machine-specific in `~/.config/dot-ix/`; dot-ix loads it automatically:

| Path | Loaded |
| --- | --- |
| `env.d/*.zsh` | end of zshenv (every shell) |
| `rc.d/*.zsh` | end of zshrc (interactive) |
| `bin/`, `functions/` | PATH and fpath |
| `tmux.d/*.conf` | end of tmux.conf |
| `starship.d/*.toml` | appended to the Starship config |
| `gitconfig` | included at the end of the git config (identity goes here) |
| `vimrc` | end of the vimrc |

See [local.example/README.md](local.example/README.md). A work layer kept in its own private repo can symlink its files into these directories.

## Day to day

```sh
dotix update     # pull, update plugins and tools, clear caches
dotix doctor     # check the install
dotix bench      # time shell start-up; DOTIX_PROFILE=1 zsh -i -c exit for a zprof breakdown
dotix try        # try a checkout in a throwaway shell without installing it
```
