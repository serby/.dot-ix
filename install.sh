#!/usr/bin/env bash
set -euo pipefail

dry_run=0
restart_ui=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [--dry-run] [--restart-ui]

  --dry-run     Show the actions without changing this Mac.
  --restart-ui  Restart Finder, Dock, and SystemUIServer after applying macOS
                preferences. This is opt-in because it interrupts those apps.
EOF
}

while (($#)); do
  case "$1" in
    --dry-run)
      dry_run=1
      ;;
    --restart-ui)
      restart_ui=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

readonly repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly home_dir="${HOME:?HOME must be set}"
export IX_DRY_RUN="$dry_run"
export IX_RESTART_UI="$restart_ui"

run() {
  if ((dry_run)); then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

link_dotfiles() {
  local source name target
  local -a conflicts=()

  while IFS= read -r -d '' source; do
    name="${source##*/}"
    target="$home_dir/$name"

    if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
      printf 'Already linked: %s\n' "$target"
    elif [[ -e "$target" || -L "$target" ]]; then
      conflicts+=("$target")
    else
      printf 'Linking %s\n' "$target"
      run ln -s "$source" "$target"
    fi
  done < <(find "$repo_root" -mindepth 1 -maxdepth 1 -name '.*' ! -name '.git' -print0)

  if ((${#conflicts[@]})); then
    printf 'Refusing to replace existing dotfiles that are not links to this checkout:\n' >&2
    printf '  %s\n' "${conflicts[@]}" >&2
    return 1
  fi
}

ensure_prezto() {
  local prezto_dir="${ZDOTDIR:-$home_dir}/.zprezto"

  if [[ -d "$prezto_dir/.git" ]]; then
    printf 'Prezto already installed: %s\n' "$prezto_dir"
  elif [[ -e "$prezto_dir" ]]; then
    printf 'Refusing to replace existing Prezto path: %s\n' "$prezto_dir" >&2
    return 1
  else
    printf 'Installing Prezto\n'
    run git clone --recursive https://github.com/sorin-ionescu/prezto.git "$prezto_dir"
  fi
}

ensure_vim_runtime() {
  local vim_runtime="$home_dir/.vim_runtime"

  if [[ -d "$vim_runtime/.git" ]]; then
    printf 'Awesome Vim Setup already installed: %s\n' "$vim_runtime"
  elif [[ -e "$vim_runtime" ]]; then
    printf 'Refusing to replace existing Vim runtime path: %s\n' "$vim_runtime" >&2
    return 1
  else
    printf 'Installing Awesome Vim Setup\n'
    run git clone https://github.com/amix/vimrc.git "$vim_runtime"
    run /bin/sh "$vim_runtime/install_awesome_vimrc.sh"
  fi
}

ensure_zsh_login_shell() {
  local account login_shell zsh_path

  account="${USER:-$(id -un)}"
  zsh_path="$(command -v zsh || true)"
  if [[ -z "$zsh_path" ]]; then
    printf 'zsh is not installed; cannot set it as the login shell.\n' >&2
    return 1
  fi

  if [[ "$(uname -s)" == "Darwin" ]] && command -v dscl >/dev/null 2>&1; then
    login_shell="$(dscl . -read "/Users/$account" UserShell 2>/dev/null | awk '{print $2}' || true)"
  fi
  if [[ -z "$login_shell" ]]; then
    login_shell="${SHELL:-}"
  fi

  if [[ "$login_shell" == "$zsh_path" ]]; then
    printf 'Zsh is already the login shell.\n'
  else
    printf 'Setting zsh as the login shell for %s\n' "$account"
    run sudo chsh -s "$zsh_path" "$account"
  fi
}

printf 'Installing *ix Setup from %s\n' "$repo_root"
/bin/bash "$repo_root/install/ix.sh"

if [[ "$(uname -s)" == "Darwin" ]]; then
  /bin/bash "$repo_root/install/darwin.sh"
fi

link_dotfiles
ensure_prezto
ensure_vim_runtime
ensure_zsh_login_shell
