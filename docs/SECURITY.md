# Security & data-flow notes

This document explains, precisely, why a local instance produced by this recipe
keeps your data on your machine — and how to verify each claim yourself rather
than take anyone's word for it.

## What the server does (and doesn't) hold

The FPF Reference MCP is a **read-only reference lookup** over the FPF
specification. Your agent asks it questions about the framework; it answers from
a locally compiled index of a local spec file. It does **not** ingest, store, or
forward your working content. Your confidential material lives in your agent's
context, not in this server.

## The claims

1. **The server runs over stdio, not the network.** The local entrypoint
   (`src/entrypoints/mcp-stdio.ts`) connects a stdio transport. There is no HTTP
   listener and no network socket in the local path.

2. **The runtime makes no outbound calls.** The only `fetch`/HTTP code in the
   upstream project lives in the hosted (Vercel) entrypoint and the maintainer's
   publish/deploy scripts — all of which this recipe **removes**. None of the 43
   files the local server actually imports performs network I/O.

3. **Usage telemetry is local-only.** The upstream `usage-telemetry.ts` writes
   structured events to the **local log** and explicitly does not record raw
   inputs, questions, selectors, or output text (there is a hardcoded `privacy`
   block). It performs no network transmission.

4. **No hosted references remain.** Every `mcp.fpf.sh` / `fpf.sh` string is
   scrubbed to `local.invalid`. The `.invalid` TLD (RFC 6761) is guaranteed
   never to resolve, so even a hypothetical request to a leftover reference
   cannot leave the machine.

5. **Defense in depth.** The installed `.claude/settings.local.json` disables the
   hosted server name and adds a `PreToolUse` hook that denies any call to the
   hosted tool surface.

## Verify it yourself

**A. Airplane-mode test (simplest, zero trust required).**
Disconnect from the network, then run the server and ask the agent an FPF
question. If it answers, it is fully local.

```bash
# turn off Wi-Fi / enable Airplane Mode, then:
cd fpf-local-instance && bun run mcp
```

**B. Socket assertion (automated).**
`scripts/verify-offline.sh` starts the server, completes the MCP handshake, and
asserts the process holds no connection to any remote host.

```bash
bash scripts/verify-offline.sh fpf-local-instance
```

**C. Grep for leftover endpoints.**
```bash
grep -rnE 'mcp\.fpf\.sh|fpf\.sh' fpf-local-instance/src   # expect: no output
```

**D. Confirm no outbound network code in the runtime.**
```bash
grep -rnE '\bfetch\(|https?\.request|node-fetch|undici|axios' fpf-local-instance/src
# expect: nothing in the files reachable from src/entrypoints/mcp-stdio.ts
```

## Honest scope of the guarantee

This covers **the MCP server**. It does not, and cannot, speak for your agent
client, your operating system, or other software on the machine. The precise,
defensible statement is:

> "This MCP server runs over stdio, makes no network connections, and works with
> the network fully disabled — verifiable by running it offline."

That is a stronger and more credible claim than a blanket "nothing can ever
leak," and it is the one a security-conscious reviewer can confirm in minutes.

## One caveat about the spec file

The upstream specification (`published/current/FPF-Spec.md`) is the authors'
content and is left **unmodified** by this recipe (its integrity is referenced by
`manifest.json`). If that text happens to mention the project's website, that is
the authors' prose, not a network connection made by the server.
