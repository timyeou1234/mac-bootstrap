#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export MB_ROOT_DIR="${ROOT_DIR}"
exec "${ROOT_DIR}/scripts/configure/configure-vscode.sh" "$@"
