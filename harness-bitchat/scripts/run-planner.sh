#!/usr/bin/env bash
# Reminder: run the Planner agent with agents/planner.system.md; save output to artifacts/product-spec.md
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
echo "Planner persona: ${ROOT}/agents/planner.system.md"
echo "Save spec to:     ${ROOT}/artifacts/product-spec.md"
echo ""
echo "This script does not invoke an LLM. Use your agent tool of choice with the planner system prompt."
