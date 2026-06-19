# Contributing

Thanks for your interest. This repository is a small, focused set of setup
tooling for running the FPF Reference MCP locally.

## Ground rules

- **Do not add upstream code or the FPF spec to this repo.** It must remain a
  recipe that fetches upstream from canonical sources. Adding their code would
  create a licensing problem (see `NOTICE.md`).
- Keep the carve-out conservative: only remove files that are not in the local
  stdio import graph, and prefer scrubbing over deleting for files the runtime
  needs.

## Developing

- Shell scripts are linted with `shellcheck` in CI; please run it locally:
  ```bash
  shellcheck scripts/*.sh
  ```
- Test changes end to end:
  ```bash
  bash scripts/setup-local.sh /tmp/test-instance
  bash scripts/verify-offline.sh /tmp/test-instance
  ```

## Reporting issues

Open an issue with your OS, `bun --version`, and the pinned upstream commit from
`UPSTREAM_SHA.txt`.
