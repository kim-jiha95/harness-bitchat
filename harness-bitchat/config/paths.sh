# shellcheck shell=bash
# Single source of truth for harness ↔ bitchat layout.
# Source from any script: source "$(dirname "$0")/../config/paths.sh" (adjust depth as needed).

_harness_config_dir="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
export HARNESS_BITCHAT_ROOT="$(cd "${_harness_config_dir}/.." && pwd)"
export HARNESS_WORKSPACE_ROOT="$(cd "${HARNESS_BITCHAT_ROOT}/.." && pwd)"
export BITCHAT_DIR="${HARNESS_WORKSPACE_ROOT}/bitchat"
