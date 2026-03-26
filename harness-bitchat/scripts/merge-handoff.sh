#!/usr/bin/env bash
# Copy handoff template to artifacts/current-state.md if missing (never overwrites).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
TEMPLATE="${ROOT}/prompts/handoff.template.md"
OUT="${ROOT}/artifacts/current-state.md"

if [[ -f "${OUT}" ]]; then
  echo "exists: ${OUT} (not overwriting)"
  exit 0
fi

cp "${TEMPLATE}" "${OUT}"
echo "created ${OUT} — fill before next session"
