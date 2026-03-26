#!/usr/bin/env bash
# Evaluator-style "whole project" check: build + test. Optional: pass through swift test filters.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "${SCRIPT_DIR}/verify-project.sh" "$@"
