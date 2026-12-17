#!/usr/bin/env bash

set -euo pipefail

# colors
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

log() {
  echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

err() {
  echo -e "${RED}[ERR]${NC} $1" >&2
}

# no options: a leftover -n must not turn into a real install
[[ $# -eq 0 ]] || {
  err "usage: $0"
  exit 1
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Without apt (Fedora atomic desktops such as Bazzite), use Homebrew as on macOS
if ! command -v apt-get >/dev/null; then
  BREW_CMD="/home/linuxbrew/.linuxbrew/bin/brew"
  if [[ -x "$BREW_CMD" ]]; then
    log "Updating Homebrew..."
    "$BREW_CMD" update
  else
    log "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi

  log "Installing packages from Brewfile..."
  "$BREW_CMD" bundle --file="$SCRIPT_DIR/../Brewfile"
  "$BREW_CMD" cleanup

  log "Installing gh extensions..."
  "$(dirname "$BREW_CMD")/gh" extension install github/gh-stack
  exit 0
fi

sudo apt update || {
  err "apt update failed"
  exit 1
}

packages=()
while IFS= read -r package; do
  [[ -n "$package" ]] && packages+=("$package")
done < <(grep -vE '^\s*(#|$)' "$SCRIPT_DIR/packages.list")

if [[ ${#packages[@]} -eq 0 ]]; then
  warn "No packages to install"
else
  log "Installing ${#packages[@]} packages..."
  sudo apt install -y "${packages[@]}" || warn "Some packages failed or were unavailable"
fi

sudo apt autoclean
