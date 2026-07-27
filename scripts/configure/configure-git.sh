#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

if ! command_exists git; then
  if is_dry_run; then
    info "Would configure Git after package installation."
    exit 0
  fi
  error "git is unavailable."
  exit 1
fi

include_path="${ROOT_DIR}/git/.gitconfig"
if git config --global --get-all include.path 2>/dev/null | grep -Fqx "${include_path}"; then
  info "Git include is already configured."
else
  run git config --global --add include.path "${include_path}"
fi

success "Git defaults are configured; identity was not modified."
