#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

zshrc="${HOME}/.zshrc"
source_line="source \"${ROOT_DIR}/shell/bootstrap.zsh\""
ensure_line "${source_line}" "${zshrc}"
success "Shell integration is configured."
