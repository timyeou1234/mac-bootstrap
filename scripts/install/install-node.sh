#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"
source "${ROOT_DIR}/scripts/lib/platform.sh"
detect_platform
refresh_brew_environment

if ! command_exists fnm; then
  if is_dry_run; then
    info "Would configure fnm after package installation."
    exit 0
  fi
  error "fnm is unavailable. Run install-packages.sh first."
  exit 1
fi

eval "$(fnm env --shell bash)"
node_version="${MB_NODE_VERSION:-lts}"
if [[ "${node_version}" == "lts" ]]; then
  run fnm install --lts --use --corepack-enabled
else
  run fnm install "${node_version}" --use --corepack-enabled
fi

if is_dry_run; then
  info "Would make the installed Node version the default and install TypeScript."
  exit 0
fi

eval "$(fnm env --shell bash)"
fnm default "$(node --version)"
corepack enable
corepack prepare pnpm@latest --activate
npm install --global typescript

success "Node $(node --version) and pnpm $(pnpm --version) are available."
