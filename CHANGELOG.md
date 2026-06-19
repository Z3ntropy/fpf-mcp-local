# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/).

## [0.1.0] - 2026-06-19

### Added
- `scripts/setup-local.sh` — clone upstream, carve to local-only, configure, install.
- `scripts/strip-remote.sh` — remove hosted/deploy/website/CLI/docs/monitoring code
  and scrub hosted-endpoint and website URLs.
- `scripts/verify-offline.sh` and `tools/mcp-offline-check.mjs` — prove the server
  answers while holding no network connections.
- Local-only client config (`config/mcp.local.json`, `config/claude-settings.local.json`).
- Documentation: `README.md`, `docs/SECURITY.md`, `NOTICE.md`.
