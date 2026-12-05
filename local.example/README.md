# dot-ix local layer

Everything machine-specific or work-specific lives here (`~/.config/dot-ix/`), never in the public dot-ix repo. dot-ix loads it automatically; every part is optional.

| Path | Loaded by | Use it for |
| --- | --- | --- |
| `env.d/*.zsh` | every zsh (end of zshenv) | PATH (`dotix_path_prepend DIR`), exports, SDK homes |
| `rc.d/*.zsh` | interactive zsh (end of zshrc) | aliases, functions, key bindings, completions |
| `functions/` | zsh `fpath` | autoloadable functions and `_completion` files |
| `bin/` | PATH (highest priority) | your own scripts |
| `tmux.d/*.conf` | end of tmux.conf | tmux options and bindings |
| `starship.d/*.toml` | appended to starship.toml | extra prompt modules, e.g. `[custom.foo]` (add new tables only) |
| `gitconfig` | included at the end of dot-ix git config | `[user]` name and email, credential helpers, diff and merge tools |
| `vimrc` | end of dot-ix vimrc | vim tweaks |

Files load in name order, so prefix them (`10-path.zsh`, `50-work.zsh`) when order matters.

A separate layer, such as a private work repo, can live anywhere: symlink its files into these directories (for example `ln -s ~/work-dots/zsh/work.zsh ~/.config/dot-ix/rc.d/50-work.zsh`).

Tools you want everywhere but dot-ix does not install go in your own mise config (`~/.config/mise/config.toml` or another file in `~/.config/mise/conf.d/`).
