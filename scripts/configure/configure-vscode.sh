#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

if ! command_exists code; then
  if is_dry_run; then
    info "Would install extensions after the code CLI becomes available."
    exit 0
  fi
  warn "VS Code CLI is unavailable. Open VS Code and install the 'code' shell command, then rerun."
  exit 0
fi

while IFS= read -r extension; do
  [[ -z "${extension}" || "${extension}" == \#* ]] && continue
  run code --install-extension "${extension}" --force
done <"${ROOT_DIR}/vscode/extensions.txt"

success "VS Code extensions are configured."
