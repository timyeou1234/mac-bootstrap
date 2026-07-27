#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export MB_ROOT_DIR="${ROOT_DIR}"

# shellcheck source=scripts/lib/common.sh
source "${ROOT_DIR}/scripts/lib/common.sh"
# shellcheck source=scripts/lib/platform.sh
source "${ROOT_DIR}/scripts/lib/platform.sh"

usage() {
  cat <<'EOF'
Usage: ./bootstrap.sh [options]

Options:
  --dry-run                 Print commands without changing the machine
  --non-interactive         Disable confirmation prompts
  --with-macos-defaults     Apply opinionated macOS preferences
  --with-mas                Enable the optional App Store phase
  --skip-vscode             Skip VS Code extension installation
  --skip-casks              Skip Homebrew GUI applications
  --help                    Show this message
EOF
}

load_defaults() {
  local defaults_file="${ROOT_DIR}/config/defaults.env"
  if [[ -f "${defaults_file}" ]]; then
    # shellcheck disable=SC1090
    source "${defaults_file}"
  fi

  export MB_DRY_RUN="${MB_DRY_RUN:-0}"
  export MB_NON_INTERACTIVE="${MB_NON_INTERACTIVE:-0}"
  export MB_NODE_VERSION="${MB_NODE_VERSION:-lts}"
  export MB_JAVA_FORMULA="${MB_JAVA_FORMULA:-openjdk@21}"
  export MB_DOCKER_START_TIMEOUT="${MB_DOCKER_START_TIMEOUT:-180}"
  export MB_INSTALL_CASKS="${MB_INSTALL_CASKS:-1}"
  export MB_INSTALL_VSCODE="${MB_INSTALL_VSCODE:-1}"
  export MB_APPLY_MACOS_DEFAULTS="${MB_APPLY_MACOS_DEFAULTS:-0}"
  export MB_INSTALL_MAS_APPS="${MB_INSTALL_MAS_APPS:-0}"
}

parse_args() {
  while (($# > 0)); do
    case "$1" in
      --dry-run) MB_DRY_RUN=1 ;;
      --non-interactive) MB_NON_INTERACTIVE=1 ;;
      --with-macos-defaults) MB_APPLY_MACOS_DEFAULTS=1 ;;
      --with-mas) MB_INSTALL_MAS_APPS=1 ;;
      --skip-vscode) MB_INSTALL_VSCODE=0 ;;
      --skip-casks) MB_INSTALL_CASKS=0 ;;
      --help)
        usage
        exit 0
        ;;
      *)
        error "Unknown option: $1"
        usage >&2
        exit 2
        ;;
    esac
    shift
  done

  export MB_DRY_RUN MB_NON_INTERACTIVE MB_INSTALL_CASKS MB_INSTALL_VSCODE
  export MB_APPLY_MACOS_DEFAULTS MB_INSTALL_MAS_APPS
}

on_error() {
  local exit_code=$?
  error "Bootstrap stopped during: ${MB_CURRENT_PHASE:-startup}"
  error "Fix the reported problem and rerun the same command."
  exit "${exit_code}"
}
trap on_error ERR

phase() {
  MB_CURRENT_PHASE="$1"
  shift
  heading "${MB_CURRENT_PHASE}"
  "$@"
}

main() {
  load_defaults
  parse_args "$@"
  require_macos
  detect_platform

  heading "mac-bootstrap"
  info "Architecture: ${MB_ARCH}"
  info "Homebrew prefix: ${MB_BREW_PREFIX}"
  if is_dry_run; then
    warn "Dry-run mode: no changes will be made."
  fi

  phase "Install Homebrew" "${ROOT_DIR}/scripts/install/install-homebrew.sh"
  refresh_brew_environment
  phase "Install packages" "${ROOT_DIR}/scripts/install/install-packages.sh"
  phase "Install Node.js" "${ROOT_DIR}/scripts/install/install-node.sh"
  if command_exists fnm; then
    eval "$(fnm env --shell bash)"
  fi
  phase "Configure Java" "${ROOT_DIR}/scripts/install/install-java.sh"
  export JAVA_HOME="${MB_BREW_PREFIX}/opt/${MB_JAVA_FORMULA}"
  export PATH="${JAVA_HOME}/bin:${PATH}"
  phase "Configure shell" "${ROOT_DIR}/scripts/configure/configure-shell.sh"
  phase "Configure Git" "${ROOT_DIR}/scripts/configure/configure-git.sh"

  if [[ "${MB_INSTALL_VSCODE}" == "1" ]]; then
    phase "Configure VS Code" "${ROOT_DIR}/scripts/configure/configure-vscode.sh"
  else
    info "Skipping VS Code extensions."
  fi

  if [[ "${MB_INSTALL_CASKS}" == "1" ]]; then
    phase "Start Docker Desktop" "${ROOT_DIR}/scripts/configure/start-docker.sh"
  else
    info "Skipping Docker Desktop startup."
  fi

  if [[ "${MB_INSTALL_MAS_APPS}" == "1" ]]; then
    phase "Install App Store applications" "${ROOT_DIR}/scripts/install/install-mas.sh"
  fi

  if [[ "${MB_APPLY_MACOS_DEFAULTS}" == "1" ]]; then
    phase "Configure macOS preferences" "${ROOT_DIR}/scripts/configure/configure-macos.sh"
  else
    info "Skipping optional macOS preferences."
  fi

  if is_dry_run; then
    success "Dry run completed."
  else
    phase "Verify environment" "${ROOT_DIR}/scripts/verify/verify.sh"
    success "Bootstrap completed. Open a new terminal to load shell changes."
  fi
}

main "$@"
