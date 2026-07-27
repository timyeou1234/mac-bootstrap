#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

if ! command_exists mas; then
  if is_dry_run; then
    info "Would verify mas after package installation."
    exit 0
  fi
  error "mas is unavailable."
  exit 1
fi

warn "No App Store applications are enabled by default."
info "Add reviewed 'mas \"Name\", id: 123' entries to Brewfile before using --with-mas."
