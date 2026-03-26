#!/usr/bin/env bash
# Optional: run tests after a sprint. Pass swift test filters as args.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "${SCRIPT_DIR}/run-tests.sh" "$@"
