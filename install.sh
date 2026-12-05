#!/usr/bin/env bash
# dot-ix installer for macOS and Linux. Safe to re-run.
#
# What it does:
#   1. Packages: Homebrew Brewfile on macOS; zsh, tmux, git, curl from the system
#      package manager on Linux (only when missing).
#   2. mise and the shared CLI tools (mise/config.toml -> ~/.config/mise/conf.d/).
#   3. zsh plugins and tmux plugins (TPM).
#   4. Small loader stubs in your home directory (~/.zshenv, ~/.zprofile, ~/.zshrc,
#      ~/.tmux.conf, ~/.gitconfig, ~/.vimrc). An existing file is backed up and kept,
#      with the dot-ix line added at the top, so nothing in it is lost.
#   5. The local layer skeleton at ~/.config/dot-ix/ for machine and work settings.
#   6. zsh as the login shell.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

  --dry-run          show what would change, change nothing
  --no-packages      skip Homebrew / system packages
  --toolchains       also install Node LTS (mise), Bun and Rust
  --macos-defaults   apply the macOS preferences in install/macos-defaults.sh
  -h, --help         this help
EOF
}

dry_run=0 packages=1 toolchains=0 macos_defaults=0
while (($#)); do
  case "$1" in
    --dry-run) dry_run=1 ;;
    --no-packages) packages=0 ;;
    --toolchains) toolchains=1 ;;
    --macos-defaults) macos_defaults=1 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
home="${HOME:?HOME must be set}"
os="$(uname -s)"
# Honour XDG overrides only when they live under this HOME, so a sandboxed run
# (HOME=/tmp/x ./install.sh) never writes into the real home through inherited values.
under_home() { case "$1" in "$home"/*) printf '%s' "$1" ;; *) printf '%s' "$2" ;; esac; }
config_home="$(under_home "${XDG_CONFIG_HOME:-}" "$home/.config")"
data_home="$(under_home "${XDG_DATA_HOME:-}" "$home/.local/share")"
local_dir="$config_home/dot-ix"
stamp="$(date +%Y%m%d-%H%M%S)"
export DOTIX_DRY_RUN="$dry_run"
export PATH="$home/.local/bin:$data_home/mise/shims:$PATH"
for prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
  [[ -x "$prefix/bin/brew" ]] && PATH="$prefix/bin:$PATH" && break
done

# How stubs refer to the checkout: $HOME/.dot-ix when it lives there.
if [[ "$repo_root" == "$home/.dot-ix" || "$(cd "$home/.dot-ix" 2>/dev/null && pwd -P)" == "$repo_root" ]]; then
  stub_root='$HOME/.dot-ix'
  git_root='~/.dot-ix'
else
  stub_root="$repo_root"
  git_root="$repo_root"
fi

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
warn() { printf '\033[33mwarning:\033[0m %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }
run() {
  if ((dry_run)); then printf '    [dry-run]'; printf ' %q' "$@"; printf '\n'; else "$@"; fi
}
sudo_run() {
  if [[ "$(id -u)" -eq 0 ]]; then run "$@"; else run sudo "$@"; fi
}
version_ge() { # version_ge "tmux 3.6a" 3.2  (major.minor compare)
  local have_v want_v
  have_v="$(printf '%s' "$1" | grep -Eo '[0-9]+\.[0-9]+' | head -1)"
  want_v="$2"
  [[ -n "$have_v" ]] || return 1
  awk -v a="$have_v" -v b="$want_v" 'BEGIN { split(a, x, "."); split(b, y, "."); exit !(x[1] > y[1] || (x[1] == y[1] && x[2] >= y[2])) }'
}

# ---------------------------------------------------------------- 1. packages
install_packages() {
  say "Packages"
  if [[ "$os" == Darwin ]]; then
    if ! have brew; then
      note "Installing Homebrew"
      if ((dry_run)); then note "[dry-run] Homebrew install script"
      else /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; fi
      for prefix in /opt/homebrew /usr/local; do [[ -x "$prefix/bin/brew" ]] && PATH="$prefix/bin:$PATH"; done
    fi
    if have brew; then
      run env HOMEBREW_NO_AUTO_UPDATE=1 brew bundle --no-upgrade --file="$repo_root/install/Brewfile" || warn "some Homebrew packages failed to install; see above"
    fi
    return
  fi

  local missing=() pkg
  for pkg in zsh tmux git curl; do have "$pkg" || missing+=("$pkg"); done
  if ((${#missing[@]} == 0)); then
    note "zsh, tmux, git and curl already installed"
  elif have apt-get; then sudo_run apt-get update -q && sudo_run apt-get install -y -q "${missing[@]}"
  elif have dnf; then sudo_run dnf install -y -q "${missing[@]}"
  elif have yum; then sudo_run yum install -y -q "${missing[@]}"
  elif have pacman; then sudo_run pacman -S --needed --noconfirm "${missing[@]}"
  elif have zypper; then sudo_run zypper -n install "${missing[@]}"
  else warn "install these with your package manager: ${missing[*]}"
  fi
}

# ---------------------------------------------------------------- 2. mise and CLI tools
install_mise() {
  say "mise and CLI tools"
  if ! have mise; then
    note "Installing mise to ~/.local/bin"
    if ((dry_run)); then note "[dry-run] curl https://mise.run | sh"; else curl -fsSL https://mise.run | sh; fi
  fi
  link "$repo_root/mise/config.toml" "$config_home/mise/conf.d/dot-ix.toml"

  # tmux 3.3+ is required. When the system one is missing or older, use mise's build.
  local tmux_conf="$config_home/mise/conf.d/dot-ix-tmux.toml"
  if have tmux && version_ge "$(tmux -V)" 3.3 && [[ ! -f "$tmux_conf" ]]; then
    note "tmux $(tmux -V | cut -d' ' -f2) is new enough"
  elif [[ ! -f "$tmux_conf" ]]; then
    note "System tmux is missing or older than 3.3; adding tmux to mise"
    ((dry_run)) || printf '# Added by dot-ix install.sh: system tmux missing or older than 3.3.\n[tools]\ntmux = "latest"\n' > "$tmux_conf"
  fi

  if have mise && ((!dry_run)); then
    mise install --yes || warn "mise install failed for some tools; rerun: mise install"
  fi
  if ((toolchains)); then
    run mise use --global node@lts
    if ! have bun; then
      if ((dry_run)); then note "[dry-run] curl https://bun.sh/install | bash"; else curl -fsSL https://bun.sh/install | bash; fi
    fi
    if ! have rustup; then
      if ((dry_run)); then note "[dry-run] rustup installer"
      else curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path; fi
    fi
  fi
}

# ---------------------------------------------------------------- 3. plugins
clone_or_pull() { # clone_or_pull URL DIR
  if [[ -d "$2/.git" ]]; then
    run git -C "$2" pull --ff-only --quiet
  else
    run git clone --depth 1 --quiet "$1" "$2"
  fi
}

install_plugins() {
  say "zsh and tmux plugins"
  local repo
  while read -r repo; do
    [[ -z "$repo" || "$repo" == \#* ]] && continue
    clone_or_pull "https://github.com/$repo.git" "$data_home/dot-ix/plugins/${repo##*/}"
    note "$repo"
  done < "$repo_root/zsh/plugins.txt"

  # tmux plugins: clone every `set -g @plugin` from tmux.conf where TPM expects them.
  local plugin
  while read -r plugin; do
    clone_or_pull "https://github.com/$plugin.git" "$data_home/tmux/plugins/${plugin##*/}"
    note "$plugin"
  done < <(sed -n "s/^set -g @plugin '\(.*\)'.*/\1/p" "$repo_root/tmux/tmux.conf")

  local vim_runtime="$home/.vim_runtime"
  if [[ ! -e "$vim_runtime" ]]; then
    clone_or_pull https://github.com/amix/vimrc.git "$vim_runtime"
  fi
}

# ---------------------------------------------------------------- 4. home stubs
link() { # link SOURCE TARGET: symlink, refusing to replace anything that is not ours
  local source="$1" target="$2"
  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then return; fi
  if [[ -L "$target" ]]; then
    note "repointing $target (was $(readlink "$target"))"
    run rm -f "$target"
  elif [[ -e "$target" ]]; then
    warn "not replacing $target (exists); link it to $source yourself if wanted"
    return
  fi
  run mkdir -p "$(dirname "$target")"
  run ln -s "$source" "$target"
  note "linked $target"
}

# ensure_stub FILE STUB: make FILE load dot-ix. Nothing is ever lost:
#   - missing: write STUB
#   - already has the "Loads dot-ix." marker: leave it
#   - a symlink (for example into the old dot-ix layout): copy what it pointed at to
#     FILE.pre-dot-ix-<stamp>, replace the link with STUB, and warn if that content
#     differed from the committed version (local edits that need moving)
#   - any other file: back it up, then put STUB at the top and keep its content below
ensure_stub() {
  local file="$1" stub="$2" name="${1##*/}"
  if [[ -L "$file" ]]; then
    local dest; dest="$(readlink "$file")"
    if [[ -e "$file" ]]; then
      run cp -pL "$file" "$file.pre-dot-ix-$stamp"
      note "$file was a link to $dest: its content is saved in $name.pre-dot-ix-$stamp"
      local dest_dir; dest_dir="$(cd "$(dirname "$dest")" 2>/dev/null && pwd -P || true)"
      if [[ -n "$dest_dir" ]] && git -C "$dest_dir" rev-parse --git-dir >/dev/null 2>&1 &&
        ! git -C "$dest_dir" diff --quiet HEAD -- "$(basename "$dest")" 2>/dev/null; then
        warn "$dest has uncommitted local edits; move anything you need from $file.pre-dot-ix-$stamp into ~/.config/dot-ix/ or below the dot-ix line in $file"
      fi
    fi
    run rm -f "$file"
  fi
  if [[ -f "$file" ]] && grep -q 'Loads dot-ix\.' "$file"; then
    note "$file already loads dot-ix"
    return
  fi
  if [[ -f "$file" ]]; then
    run cp -p "$file" "$file.pre-dot-ix-$stamp"
    note "$file: backed up to $name.pre-dot-ix-$stamp, dot-ix added at the top"
    if ((!dry_run)); then
      { printf '%s\n\n' "$stub"; cat "$file.pre-dot-ix-$stamp"; } > "$file"
    fi
  else
    note "$file: created"
    ((dry_run)) || printf '%s\n' "$stub" > "$file"
  fi
}

install_stubs() {
  say "Home directory loaders"
  local hdr='# Loads dot-ix. Machine and work settings: ~/.config/dot-ix/ (see ~/.dot-ix/README.md).
# Lines that installers append below this one still run, after dot-ix.'
  local f
  for f in zshenv zprofile zshrc; do
    ensure_stub "$home/.$f" "$hdr"$'\n'"[[ -r \"$stub_root/zsh/$f\" ]] && source \"$stub_root/zsh/$f\""
  done
  ensure_stub "$home/.tmux.conf" "$hdr"$'\n'"DOTIX=\"$stub_root\""$'\n'"source-file -q \"\$DOTIX/tmux/tmux.conf\""
  ensure_stub "$home/.gitconfig" "$hdr"$'\n'"[include]"$'\n'$'\t'"path = $git_root/git/config"$'\n'"[core]"$'\n'$'\t'"excludesfile = $git_root/git/ignore"
  ensure_stub "$home/.vimrc" "\" Loads dot-ix. Personal tweaks: ~/.config/dot-ix/vimrc"$'\n'"silent! source $git_root/vim/vimrc"

  # Remove other leftover links into a dot-ix checkout from the old layout (for example
  # ~/.zpreztorc, ~/.zsh-prompt), keeping a copy of what each pointed at.
  local entry dest
  for entry in "$home"/.[!.]*; do
    [[ -L "$entry" ]] || continue
    dest="$(readlink "$entry")"
    case "$dest" in
      "$repo_root"/*|"$home/.dot-ix"/*)
        [[ -e "$entry" ]] && run cp -pL "$entry" "$entry.pre-dot-ix-$stamp"
        run rm -f "$entry"
        note "removed old link ${entry/#$home/~} -> $dest" ;;
    esac
  done
}

# ---------------------------------------------------------------- 5. local layer
install_local_layer() {
  say "Local layer ($local_dir)"
  local d
  for d in env.d rc.d tmux.d starship.d bin functions; do
    [[ -d "$local_dir/$d" ]] || run mkdir -p "$local_dir/$d"
  done
  if [[ ! -e "$local_dir/README.md" ]]; then
    run cp "$repo_root/local.example/README.md" "$local_dir/README.md"
  fi
  [[ -f "$local_dir/gitconfig" ]] || note "no $local_dir/gitconfig yet: set your git name and email there (see local.example/gitconfig)"
}

# ---------------------------------------------------------------- 6. login shell
ensure_login_shell() {
  say "Login shell"
  local zsh_path current
  zsh_path="$(command -v zsh || true)"
  [[ -n "$zsh_path" ]] || { warn "zsh is not installed"; return; }
  if [[ "$os" == Darwin ]]; then
    current="$(dscl . -read "/Users/$(id -un)" UserShell 2>/dev/null | awk '{print $2}')"
  else
    current="$(getent passwd "$(id -un)" 2>/dev/null | cut -d: -f7)"
  fi
  if [[ "${current:-$SHELL}" == */zsh ]]; then
    note "already zsh (${current:-$SHELL})"
  elif [[ -t 0 ]]; then
    grep -qx "$zsh_path" /etc/shells || sudo_run sh -c "echo '$zsh_path' >> /etc/shells"
    run chsh -s "$zsh_path" || warn "chsh failed; on managed machines ask for zsh, or exec zsh from ~/.bash_profile"
  else
    warn "login shell is ${current:-unknown}; run: chsh -s $zsh_path"
  fi
}

say "Installing dot-ix from $repo_root ($os)"
((packages)) && install_packages
install_mise
install_plugins
install_stubs
install_local_layer
ensure_login_shell
if ((macos_defaults)); then
  say "macOS preferences"
  /bin/bash "$repo_root/install/macos-defaults.sh"
fi
say "Done. Open a new terminal, or run: exec zsh. Check with: dotix doctor"
