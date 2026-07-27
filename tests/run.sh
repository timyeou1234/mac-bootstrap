#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

"${ROOT_DIR}/tests/test-common.sh"
"${ROOT_DIR}/tests/test-cli.sh"
printf 'All tests passed.\n'
