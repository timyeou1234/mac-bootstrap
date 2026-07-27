#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"
source "${ROOT_DIR}/scripts/lib/platform.sh"
detect_platform

if command_exists brew || [[ -x "${MB_BREW_PREFIX}/bin/brew" ]]; then
  success "Homebrew is installed."
  exit 0
fi

if is_dry_run; then
  info "Would install Homebrew from the official installer."
  exit 0
fi

if ! confirm "Homebrew is missing. Install it now?"; then
  error "Homebrew is required."
  exit 1
fi

info "Downloading the official Homebrew installer."
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
[[ -x "${MB_BREW_PREFIX}/bin/brew" ]] || {
  error "Homebrew installation did not produce ${MB_BREW_PREFIX}/bin/brew."
  exit 1
}
