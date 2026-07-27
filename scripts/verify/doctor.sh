#!/usr/bin/env bash
set -u

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"
source "${ROOT_DIR}/scripts/lib/platform.sh"

detect_platform
refresh_brew_environment

if command_exists fnm; then
  eval "$(fnm env --shell bash)"
fi

if [[ -d "${MB_BREW_PREFIX}/opt/${MB_JAVA_FORMULA:-openjdk@21}" ]]; then
  export JAVA_HOME="${MB_BREW_PREFIX}/opt/${MB_JAVA_FORMULA:-openjdk@21}"
  export PATH="${JAVA_HOME}/bin:${PATH}"
fi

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
if [[ "${MB_INSTALL_CASKS:-1}" == "1" ]]; then
  check_command Docker docker
else
  warn "SKIP  Docker: GUI applications were explicitly skipped"
fi
check_command Java java
check_command Node.js node
check_command pnpm pnpm
check_command "VS Code CLI" code

if ((failures > 0)); then
  error "${failures} required tool(s) missing."
  exit 1
fi

success "All required tools are available."
