#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"
source "${ROOT_DIR}/scripts/lib/platform.sh"
detect_platform
refresh_brew_environment

formula="${MB_JAVA_FORMULA:-openjdk@21}"
java_home="${MB_BREW_PREFIX}/opt/${formula}"

if [[ ! -d "${java_home}" ]]; then
  if is_dry_run; then
    info "Would configure JAVA_HOME=${java_home}"
    exit 0
  fi
  error "${formula} is unavailable. Run install-packages.sh first."
  exit 1
fi

success "Java home detected at ${java_home}."
