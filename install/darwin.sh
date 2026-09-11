#!/usr/bin/env bash
set -euo pipefail

dry_run="${IX_DRY_RUN:-0}"
restart_ui="${IX_RESTART_UI:-0}"

while (($#)); do
  case "$1" in
    --dry-run)
      dry_run=1
      ;;
    --restart-ui)
      restart_ui=1
      ;;
    -h|--help)
      printf 'Usage: %s [--dry-run] [--restart-ui]\n' "$0"
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      exit 2
      ;;
  esac
  shift
done

readonly formulas=(
  htop tmux tldr
  git awscli yarn telnet jq sqlite
  ffmpeg gifsicle graphicsmagick youtube-dl
)

run() {
  if ((dry_run)); then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

set_default() {
  local description="$1"
  shift
  printf '%s\n' "$description"
  run defaults write "$@"
}

resolve_brew() {
  if command -v brew >/dev/null 2>&1; then
    command -v brew
  elif [[ -x /opt/homebrew/bin/brew ]]; then
    printf '%s\n' /opt/homebrew/bin/brew
  elif [[ -x /usr/local/bin/brew ]]; then
    printf '%s\n' /usr/local/bin/brew
  else
    printf '\n'
  fi
}

install_formula() {
  local brew_bin="$1"
  local formula="$2"

  if "$brew_bin" list --versions "$formula" >/dev/null 2>&1; then
    printf 'Homebrew formula already installed: %s\n' "$formula"
  elif "$brew_bin" info --formula "$formula" >/dev/null 2>&1; then
    printf 'Installing Homebrew formula: %s\n' "$formula"
    run env HOMEBREW_NO_AUTO_UPDATE=1 "$brew_bin" install "$formula"
  else
    printf 'Skipping unavailable Homebrew formula: %s\n' "$formula" >&2
  fi
}

ensure_homebrew_packages() {
  local brew_bin formula

  brew_bin="$(resolve_brew)"
  if ((dry_run)); then
    if [[ -n "$brew_bin" ]]; then
      printf '[dry-run] Homebrew already installed: %s\n' "$brew_bin"
    else
      printf '[dry-run] Install Homebrew from https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh\n'
    fi
    for formula in "${formulas[@]}"; do
      printf '[dry-run] Install Homebrew formula if missing: %s\n' "$formula"
    done
    return
  fi

  if [[ -z "$brew_bin" ]]; then
    if ! command -v curl >/dev/null 2>&1; then
      printf 'curl is required to install Homebrew.\n' >&2
      exit 1
    fi

    printf 'Installing Homebrew\n'
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    brew_bin="$(resolve_brew)"
    if [[ -z "$brew_bin" ]]; then
      printf 'Homebrew installation completed but brew could not be found.\n' >&2
      exit 1
    fi
  else
    printf 'Homebrew already installed: %s\n' "$brew_bin"
  fi

  run "$brew_bin" analytics off
  for formula in "${formulas[@]}"; do
    install_formula "$brew_bin" "$formula"
  done
}

set_default "Show the battery percentage" com.apple.menuextra.battery ShowPercent -bool true
set_default "Set a fast keyboard repeat rate" -g InitialKeyRepeat -int 12
set_default "Set a fast keyboard repeat rate" -g KeyRepeat -int 5
set_default "Enable full keyboard access for all controls" -g AppleKeyboardUIMode -int 3
set_default "Speed up the trackpad" -g com.apple.trackpad.scaling -int 5
set_default "Enable tap to click" com.apple.AppleMultitouchTrackpad Clicking -bool true
set_default "Disable Finder window animations" com.apple.finder DisableAllAnimations -bool true
set_default "Disable Dock application launch animations" com.apple.dock launchanim -bool false
set_default "Disable standard window animations" -g NSAutomaticWindowAnimationsEnabled -bool false
set_default "Enable AirDrop over all interfaces" com.apple.NetworkBrowser BrowseAllInterfaces -bool true
set_default "Increase Cocoa window resize speed" -g NSWindowResizeTime -float 0.001
set_default "Disable extension-change warnings" com.apple.finder FXEnableExtensionChangeWarning -bool false

printf 'Show the ~/Library folder\n'
run chflags nohidden "$HOME/Library"

set_default "Enable Dock autohide" com.apple.dock autohide -bool true
set_default "Remove the Dock autohide delay" com.apple.dock autohide-delay -float 0

ensure_homebrew_packages

if ((restart_ui)); then
  printf 'Restarting Finder, Dock, and SystemUIServer\n'
  for app in Finder Dock SystemUIServer; do
    if ((dry_run)); then
      printf '[dry-run] killall %q\n' "$app"
    else
      killall "$app" >/dev/null 2>&1 || true
    fi
  done
else
  printf 'Restart Finder, Dock, and SystemUIServer, or sign out, to apply UI changes now.\n'
fi
