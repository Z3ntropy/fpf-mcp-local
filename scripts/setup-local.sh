#!/usr/bin/env bash
# One-shot: clone the upstream FPF Reference MCP, carve it down to local-only,
# install the local config, and install dependencies.
#
# Network is used ONCE here (git clone + dependency install). The resulting
# MCP server then runs fully offline.
set -euo pipefail

UPSTREAM_URL="${FPF_UPSTREAM_REPO_URL:-https://github.com/venikman/fpf-memory.git}"
UPSTREAM_REF="${FPF_UPSTREAM_REF:-main}"
DEST="${1:-fpf-local-instance}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

command -v git >/dev/null || { echo "ERROR: git is required."; exit 1; }
command -v bun >/dev/null || { echo "ERROR: bun is required. Install from https://bun.sh"; exit 1; }

if [ -e "$DEST" ]; then echo "ERROR: '$DEST' already exists. Remove it or pass another path."; exit 1; fi

echo "==> [1/4] Cloning $UPSTREAM_URL ($UPSTREAM_REF)"
git clone --depth 1 --branch "$UPSTREAM_REF" "$UPSTREAM_URL" "$DEST"
git -C "$DEST" rev-parse HEAD > "$DEST/UPSTREAM_SHA.txt"
echo "    pinned upstream commit: $(cat "$DEST/UPSTREAM_SHA.txt")"
rm -rf "$DEST/.git"

echo "==> [2/4] Applying local-only carve-out"
bash "$HERE/scripts/strip-remote.sh" "$DEST"

echo "==> [3/4] Installing local-only config"
cp "$HERE/config/mcp.local.json" "$DEST/.mcp.json"
mkdir -p "$DEST/.claude"
cp "$HERE/config/claude-settings.local.json" "$DEST/.claude/settings.local.json"
cat > "$DEST/.env" <<ENV
# Local-only FPF Reference MCP runtime configuration.
FPF_SPEC_SOURCE_PATH=published/current/FPF-Spec.md
FPF_RUNTIME_ARTIFACT_DIR=.runtime/fpf-index
FPF_MCP_SURFACE=full
ENV

echo "==> [4/4] Installing dependencies (last step that touches the network)"
( cd "$DEST" && bun install )

echo
echo "Done. Your local-only instance is at: $DEST"
echo "Prove it runs with no network:  bash $HERE/scripts/verify-offline.sh $DEST"
echo "Run it directly:                ( cd $DEST && bun run mcp )"
