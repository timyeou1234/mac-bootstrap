#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

"${ROOT_DIR}/bootstrap.sh" --help | grep -Fq -- "--dry-run"

if "${ROOT_DIR}/bootstrap.sh" --not-a-real-option >/dev/null 2>&1; then
  printf 'Unknown option should fail\n' >&2
  exit 1
fi

printf 'test-cli: PASS\n'
