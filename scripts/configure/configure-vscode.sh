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

installed_extensions="$(code --list-extensions | tr '[:upper:]' '[:lower:]')"
failed_extensions=''

while IFS= read -r extension; do
  [[ -z "${extension}" || "${extension}" == \#* ]] && continue
  if printf '%s\n' "${installed_extensions}" | grep -Fqx "${extension}"; then
    info "VS Code extension already installed: ${extension}"
    continue
  fi
  if ! run code --install-extension "${extension}"; then
    warn "Could not install VS Code extension: ${extension}"
    failed_extensions="${failed_extensions} ${extension}"
  fi
done <"${ROOT_DIR}/vscode/extensions.txt"

if [[ -n "${failed_extensions}" ]]; then
  warn "Some optional extensions require manual review:${failed_extensions}"
fi

success "VS Code extensions are configured."
