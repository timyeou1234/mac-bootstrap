#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"
source "${ROOT_DIR}/scripts/lib/platform.sh"
detect_platform
refresh_brew_environment

if ! command_exists brew; then
  if is_dry_run; then
    info "Would run Homebrew Bundle after Homebrew installation."
    exit 0
  fi
  error "Homebrew is unavailable."
  exit 1
fi

if [[ "${MB_INSTALL_CASKS:-1}" != "1" ]]; then
  info "Cask skipping is handled by installing formulae from Brewfile individually."
  while IFS= read -r formula; do
    run brew install "${formula}"
  done < <(sed -n 's/^brew "\([^"]*\)".*/\1/p' "${ROOT_DIR}/Brewfile")
  exit 0
fi

run brew bundle --file="${ROOT_DIR}/Brewfile"
