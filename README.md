# fpf-mcp-local

Stand up a **fully local, no-network** deployment of the [FPF Reference MCP
server](https://github.com/venikman/fpf-memory) so you can use the First
Principles Framework with confidential material — without sending anything to a
hosted endpoint.

This repository contains **only setup tooling** (scripts, config, docs). It does
**not** contain the upstream server code or the FPF specification; the setup
script fetches those from their canonical sources and carves them down to the
local runtime on your machine. See [`NOTICE.md`](./NOTICE.md) for attribution and
licensing.

> **Why this exists.** The FPF Reference MCP is also offered as a hosted endpoint
> (a public URL your agent calls). That is convenient, but it means your queries
> leave your machine. For confidential work that is a non-starter. This recipe
> produces an instance that runs entirely on your computer over stdio, with every
> reference to the hosted endpoint and website removed.

## What you get

- A local instance whose MCP server runs over **stdio** — no network listener,
  no outbound calls.
- All hosted, Vercel, website, CLI, docs-site, and monitoring code **removed**.
- Every `mcp.fpf.sh` / `fpf.sh` reference **scrubbed** to the non-resolving
  `local.invalid` placeholder (the `.invalid` TLD can never resolve, so even a
  hypothetical request cannot leave the machine). Author attribution links are
  kept.
- A drop-in local-only client config, plus a permission hook that **denies** the
  hosted tool surface as defense-in-depth.
- An **offline verification** script your reviewer can run themselves.

## Requirements

- [`git`](https://git-scm.com/)
- [`bun`](https://bun.sh) (the upstream project is bun-first)
- Network access **once**, for the initial clone and dependency install. The
  resulting server then runs offline.

## Quick start

```bash
git clone <this-repo-url> fpf-mcp-local
cd fpf-mcp-local
bash scripts/setup-local.sh fpf-local-instance
```

This will:

1. Clone the upstream server (pinning the exact commit to `UPSTREAM_SHA.txt`).
2. Apply the local-only carve-out (`scripts/strip-remote.sh`).
3. Install the local-only config (`.mcp.json`, `.claude/settings.local.json`, `.env`).
4. Run `bun install`.

Then prove it stays local:

```bash
bash scripts/verify-offline.sh fpf-local-instance
```

And run it:

```bash
cd fpf-local-instance
bun run mcp
```

Or point your MCP client (e.g. Claude Code) at the generated `.mcp.json`.

## How it works

| Script | Role |
| --- | --- |
| `scripts/setup-local.sh` | End-to-end: clone → carve → configure → install. |
| `scripts/strip-remote.sh` | The carve-out itself; operates in place on a clone. |
| `scripts/verify-offline.sh` | Proves the running server makes no network connection. |
| `tools/mcp-offline-check.mjs` | Handshake + socket assertion used by the verifier. |
| `config/` | The local-only client config that gets installed. |

The local server needs only 43 of the upstream's source files; the carve-out
removes the rest. Because the local import graph is self-contained, nothing that
is removed can break the runtime. See [`docs/SECURITY.md`](./docs/SECURITY.md)
for the full data-flow rationale and how to verify each claim yourself.

## Configuration

`scripts/setup-local.sh` honors these environment variables:

- `FPF_UPSTREAM_REPO_URL` — override the upstream git URL.
- `FPF_UPSTREAM_REF` — branch or tag to clone (default `main`).

## Attribution

The FPF Reference MCP server is by **Stanislau** (`venikman`). The FPF
specification is by **Anatoly Levenchuk** (`ailev`). This recipe is an
independent, local-deployment helper and is not affiliated with or endorsed by
the upstream authors. See [`NOTICE.md`](./NOTICE.md).

## License

MIT for the contents of this repository only. See [`LICENSE`](./LICENSE) and the
scope note therein.
