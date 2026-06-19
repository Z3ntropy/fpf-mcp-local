#!/usr/bin/env bash
# Carve a fresh clone of the upstream FPF Reference MCP down to a local-only,
# no-network deployment. Operates IN PLACE on the directory you pass in.
set -euo pipefail

REPO="${1:?usage: strip-remote.sh <path-to-fresh-clone>}"
cd "$REPO"

if [ ! -f src/entrypoints/mcp-stdio.ts ]; then
  echo "ERROR: '$REPO' does not look like the fpf-memory repo (missing src/entrypoints/mcp-stdio.ts)." >&2
  exit 1
fi

echo "==> Removing hosted / Vercel / website / CLI / docs-site / monitoring code"
echo "    (none of these are imported by the local stdio server)"
rm -rf \
  src/adapters/hosted \
  src/adapters/cli \
  src/adapters/docs \
  src/docs \
  src/evaluation \
  src/composition/hosted.ts src/composition/hosted-env.ts \
  src/composition/cli.ts src/composition/cli-runner.ts \
  src/entrypoints/hosted-server.ts src/entrypoints/vercel-function.ts src/entrypoints/cli.ts \
  src/server.ts src/cli.ts \
  src/core/governance.ts \
  src/mcp/tools.ts \
  src/build/artifact-manifest.ts src/build/content-quality-monitor.ts src/build/production-smoke.ts \
  src/build/publish-current.ts src/build/stage-from-published.ts src/build/sync-monitor.ts \
  src/build/upstream-blame.ts src/build/upstream-source.ts src/build/usage-report.ts \
  src/build/vercel-deploy-output.ts src/build/vercel-origin-build.ts src/build/vercel-spend-monitor.ts \
  docs tests .github \
  rspress.config.ts playwright.config.ts rstest.config.ts rslint.config.ts \
  vercel.json vercel.mcp.json server.json \
  AGENTS.md \
  .mcp.json .mcp.local-full.example.json

# Keep only the build helper the local entrypoint needs.
if [ -d scripts ]; then
  find scripts -mindepth 1 -maxdepth 1 ! -name 'fixup-stdio-build.ts' -exec rm -rf {} +
fi

echo "==> Scrubbing the hosted endpoint + website hostnames from remaining files"
echo "    mcp.fpf.sh / fpf.sh -> local.invalid (the .invalid TLD never resolves)"
# Attribution links (github.com/ailev/...) are intentionally left intact.
if grep -rlZ -E 'mcp\.fpf\.sh|fpf\.sh' --include='*.ts' --include='*.json' --include='*.md' \
      src scripts package.json 2>/dev/null | { mapfile -d '' -t F; ((${#F[@]})) && printf '%s\0' "${F[@]}"; } | \
      xargs -0 -r sed -i -E 's#mcp\.fpf\.sh#local.invalid#g; s#fpf\.sh#local.invalid#g'; then :; fi

echo "==> Trimming package.json scripts to the local runtime only"
if command -v node >/dev/null 2>&1; then
  node -e '
    const fs=require("fs"), p="package.json";
    const j=JSON.parse(fs.readFileSync(p,"utf8"));
    j.scripts={
      "start":"bun src/entrypoints/mcp-stdio.ts",
      "mcp":"bun src/entrypoints/mcp-stdio.ts",
      "build:mcp":"bun build ./src/entrypoints/mcp-stdio.ts --outfile dist/stdio.js --target node --format esm && bun scripts/fixup-stdio-build.ts"
    };
    fs.writeFileSync(p, JSON.stringify(j,null,2)+"\n");
  ' && echo "    package.json scripts trimmed."
else
  echo "    (node not found; leaving package.json scripts as-is)"
fi

echo "==> Carve-out complete for: $REPO"
