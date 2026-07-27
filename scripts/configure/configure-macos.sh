#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

warn "This optional phase changes interactive macOS preferences."
if ! confirm "Apply the documented macOS defaults?"; then
  info "macOS preference changes skipped."
  exit 0
fi

screenshot_directory="${HOME}/Pictures/Screenshots"
ensure_directory "${screenshot_directory}"

run defaults write NSGlobalDomain AppleShowAllExtensions -bool true
run defaults write NSGlobalDomain KeyRepeat -int 2
run defaults write NSGlobalDomain InitialKeyRepeat -int 15
run defaults write com.apple.finder ShowPathbar -bool true
run defaults write com.apple.finder ShowStatusBar -bool true
run defaults write com.apple.dock autohide -bool true
run defaults write com.apple.screencapture location -string "${screenshot_directory}"

if ! is_dry_run; then
  killall Finder 2>/dev/null || true
  killall Dock 2>/dev/null || true
  killall SystemUIServer 2>/dev/null || true
fi

success "macOS preferences are configured."
