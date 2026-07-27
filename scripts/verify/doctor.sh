#!/usr/bin/env bash
set -u

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

failures=0

check_command() {
  local label="$1"
  local command_name="$2"
  if command_exists "${command_name}"; then
    success "${label}: $(command -v "${command_name}")"
  else
    error "FAIL  ${label}: not found"
    failures=$((failures + 1))
  fi
}

check_command Homebrew brew
check_command Git git
check_command "GitHub CLI" gh
check_command Docker docker
check_command Java java
check_command Node.js node
check_command pnpm pnpm
check_command "VS Code CLI" code

if ((failures > 0)); then
  error "${failures} required tool(s) missing."
  exit 1
fi

success "All required tools are available."
