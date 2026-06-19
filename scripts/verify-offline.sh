#!/usr/bin/env bash
# Prove the local MCP server answers a request while opening ZERO network sockets.
set -euo pipefail
INSTANCE="${1:?usage: verify-offline.sh <path-to-local-instance>}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "================================================================"
echo " Offline verification"
echo "================================================================"
echo
echo "Simplest human proof (no trust in this script required):"
echo "  1. Turn off Wi-Fi / enable Airplane Mode."
echo "  2. ( cd $INSTANCE && bun run mcp )   # or use it from your agent"
echo "  3. Ask the agent an FPF question. If it answers, it is fully local."
echo
echo "Automated proof (server answers while holding no network connections):"
command -v bun >/dev/null || { echo "  bun not found; do the manual check above."; exit 1; }
bun "$HERE/tools/mcp-offline-check.mjs" "$INSTANCE"
