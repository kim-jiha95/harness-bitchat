#!/usr/bin/env bash
# Full project gate: swift build + swift test (bitchat package).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../config/paths.sh
source "${SCRIPT_DIR}/../config/paths.sh"

if [[ ! -f "${BITCHAT_DIR}/Package.swift" ]]; then
  echo "error: no Package.swift in ${BITCHAT_DIR}" >&2
  exit 1
fi

cd "${BITCHAT_DIR}"
echo "==> swift build (cwd: ${BITCHAT_DIR})"
swift build
echo "==> swift test --parallel"
swift test --parallel "$@"
