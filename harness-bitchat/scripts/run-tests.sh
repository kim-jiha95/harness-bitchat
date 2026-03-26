#!/usr/bin/env bash
# Run Bitchat Swift package tests from the workspace root (parent of bitchat/).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../config/paths.sh
source "${SCRIPT_DIR}/../config/paths.sh"

if [[ ! -f "${BITCHAT_DIR}/Package.swift" ]]; then
  echo "error: no Package.swift in ${BITCHAT_DIR}" >&2
  exit 1
fi

cd "${BITCHAT_DIR}"
echo "==> swift test --parallel (cwd: ${BITCHAT_DIR})"
swift test --parallel "$@"
