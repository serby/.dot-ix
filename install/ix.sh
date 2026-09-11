#!/usr/bin/env bash
set -euo pipefail

dry_run="${IX_DRY_RUN:-0}"

if [[ "${1:-}" == "--dry-run" ]]; then
  dry_run=1
  shift
fi

if (($#)); then
  printf 'Usage: %s [--dry-run]\n' "$0" >&2
  exit 2
fi

run() {
  if ((dry_run)); then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

require_curl() {
  if ! command -v curl >/dev/null 2>&1; then
    printf 'curl is required to install missing tools.\n' >&2
    exit 1
  fi
}

# Include the paths used by these installers so an existing installation is
# detected even when this script is launched from a non-interactive shell.
export PATH="$HOME/.local/bin:$HOME/.bun/bin:$HOME/.cargo/bin:$PATH"

if command -v mise >/dev/null 2>&1; then
  printf 'mise already installed.\n'
else
  printf 'Installing mise\n'
  if ((dry_run)); then
    printf '[dry-run] curl -fsSL https://mise.run | sh\n'
  else
    require_curl
    curl -fsSL https://mise.run | sh
  fi
fi

printf 'Ensuring Node.js LTS via mise\n'
run mise use --global node@lts

if command -v bun >/dev/null 2>&1; then
  printf 'Bun already installed.\n'
else
  printf 'Installing Bun\n'
  if ((dry_run)); then
    printf '[dry-run] curl -fsSL https://bun.sh/install | bash\n'
  else
    require_curl
    curl -fsSL https://bun.sh/install | bash
  fi
fi

if command -v rustup >/dev/null 2>&1; then
  printf 'Rust already installed.\n'
else
  printf 'Installing Rust\n'
  if ((dry_run)); then
    printf '[dry-run] curl --proto =https --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y\n'
  else
    require_curl
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  fi
fi
