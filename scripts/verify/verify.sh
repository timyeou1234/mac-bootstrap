#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="${MB_ROOT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${ROOT_DIR}/scripts/lib/common.sh"

"${ROOT_DIR}/scripts/verify/doctor.sh"

java_major="$(java -version 2>&1 | sed -n '1s/.*version "\([0-9]*\).*/\1/p')"
if [[ "${java_major}" != "21" ]]; then
  error "Expected Java 21, found: ${java_major:-unknown}"
  exit 1
fi

node_major="$(node --version | sed 's/^v//' | cut -d. -f1)"
if [[ -z "${node_major}" || "${node_major}" -lt 18 ]]; then
  error "Expected a supported Node.js LTS, found: $(node --version)"
  exit 1
fi

success "Runtime versions are valid."
