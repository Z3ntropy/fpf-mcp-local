# Attribution & upstream terms

This repository is **not** the FPF Reference MCP server. It is a small set of
setup scripts, carve-out tooling, configuration, and documentation that help you
stand up a **fully local, no-network** deployment of that server on your own
machine. All original work here is by the repository author and is MIT-licensed
(see `LICENSE`).

The actual server code and the framework specification are the work of others
and are downloaded directly from their canonical sources by `scripts/setup-local.sh`.
They are **not redistributed** in this repository.

## Upstream components

- **FPF Reference MCP server** — by Stanislau (GitHub: `venikman`).
  Source: https://github.com/venikman/fpf-memory
  This recipe clones that repository, removes the hosted/deploy/website code,
  and configures the remaining local stdio runtime.

- **First Principles Framework (FPF) specification** — by Anatoly Levenchuk
  (GitHub: `ailev`). Source: https://github.com/ailev/FPF
  The specification text is consumed by the server at runtime.

## Important licensing note

As of this writing, **neither upstream project declares a license**, which under
default copyright law means "all rights reserved." This recipe deliberately does
**not** redistribute their code or content — it only automates fetching the
upstream yourself and applying local modifications on your own machine.

If you intend to share a ready-to-run copy (rather than this recipe), please seek
permission from the upstream authors or wait for them to add an explicit license.
