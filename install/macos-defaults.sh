#!/usr/bin/env bash
# macOS preferences. Opt-in: ./install.sh --macos-defaults (or run this directly).
# Pass --restart-ui to restart Finder, Dock and SystemUIServer afterwards.
set -euo pipefail

[[ "$(uname -s)" == Darwin ]] || { printf 'macos-defaults: not macOS, nothing to do.\n'; exit 0; }

dry_run="${DOTIX_DRY_RUN:-0}"
restart_ui=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=1 ;;
    --restart-ui) restart_ui=1 ;;
    *) printf 'Usage: %s [--dry-run] [--restart-ui]\n' "$0" >&2; exit 2 ;;
  esac
done

run() {
  if ((dry_run)); then printf '[dry-run]'; printf ' %q' "$@"; printf '\n'; else "$@"; fi
}

set_default() {
  local description="$1"
  shift
  printf '%s\n' "$description"
  run defaults write "$@"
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

printf "Show the ~/Library folder\n"
run chflags nohidden "$HOME/Library"

set_default "Enable Dock autohide" com.apple.dock autohide -bool true
set_default "Remove the Dock autohide delay" com.apple.dock autohide-delay -float 0

if ((restart_ui)); then
  for app in Finder Dock SystemUIServer; do
    if ((dry_run)); then printf '[dry-run] killall %q\n' "$app"; else killall "$app" >/dev/null 2>&1 || true; fi
  done
else
  printf 'Sign out, or rerun with --restart-ui, to apply UI changes now.\n'
fi
