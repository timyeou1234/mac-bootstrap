#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${ROOT_DIR}/scripts/lib/common.sh"

temporary_directory="$(mktemp -d)"
trap 'rm -rf "${temporary_directory}"' EXIT
target="${temporary_directory}/config"

MB_DRY_RUN=0
ensure_line "source /example/bootstrap.zsh" "${target}"
ensure_line "source /example/bootstrap.zsh" "${target}"

count="$(grep -Fc "source /example/bootstrap.zsh" "${target}")"
[[ "${count}" == "1" ]] || {
  printf 'ensure_line is not idempotent\n' >&2
  exit 1
}

printf 'test-common: PASS\n'
