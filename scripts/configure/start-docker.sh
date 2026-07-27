#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

if is_dry_run; then
  run open -a Docker
  info "Would wait for the Docker daemon with a bounded timeout."
  exit 0
fi

if [[ ! -d /Applications/Docker.app ]]; then
  error "Docker Desktop is not installed at /Applications/Docker.app."
  error "Install or repair it with: brew reinstall --cask docker-desktop"
  exit 1
fi

if ! command_exists docker; then
  error "Docker Desktop is installed, but its CLI link is missing."
  error "Repair it with: brew reinstall --cask docker-desktop"
  exit 1
fi

run open -a Docker
info "Waiting for Docker Desktop to start."
info "Complete any first-launch terms or macOS permission prompts in Docker Desktop."

timeout="${MB_DOCKER_START_TIMEOUT:-180}"
elapsed=0
interval=3

while ! docker info >/dev/null 2>&1; do
  if ((elapsed >= timeout)); then
    error "Docker did not become ready within ${timeout} seconds."
    error "Finish the Docker Desktop first launch, then rerun the bootstrap."
    exit 1
  fi
  sleep "${interval}"
  elapsed=$((elapsed + interval))
done

success "Docker Desktop is running."
