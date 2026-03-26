#!/usr/bin/env bash
# Run the Swift harness CLI (same as: cd harness-bitchat && swift run bitchat-harness …)
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}/.."
exec swift run bitchat-harness "$@"
