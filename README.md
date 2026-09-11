# .dot-ix
I've split my .dot files so can now make public any config that does not contain sensitive information.

## Installing

### Debian Based Linux
```
cd ~ && sudo apt-get install zsh && git clone git@github.com:serby/.dot-ix.git && cd .dot-ix && ./install.sh
```

### OsX

```sh
cd ~ && git clone git@github.com:serby/.dot-ix.git && cd .dot-ix && ./install.sh
```

## Updating

```sh
cd ~/.dot-ix && git pull && ./install.sh
```

## Re-running safely

The installer is safe to re-run. It skips existing mise, Bun, Rust, Homebrew,
Prezto, Awesome Vim Setup, Homebrew formulae, and dotfile links that already
point at this checkout. It refuses to overwrite an existing non-matching
dotfile.

Preview a re-run without making changes:

```sh
./install.sh --dry-run
```

To restart the affected macOS UI processes after applying preferences:

```sh
./install.sh --restart-ui
```
