# Architecture of pre-commit-just

Reviewed against the code on 2026-11-28.

## Context

A developer adds the `format-justfile` hook to `.pre-commit-config.yaml`. On each commit, pre-commit or prek runs `pre-commit-just.sh` with the staged just files; the script runs `just --fmt` on each one and the runner fails the commit when a file changed, so the fixed file can be staged. There is no package registry: a release is a SemVer tag that hook configs pin in `rev`.

```mermaid
flowchart LR
  dev[Developer] -->|git commit| runner[pre-commit or prek]
  runner -->|staged just files| hook[pre-commit-just.sh]
  hook -->|just --fmt| just[just]
  hook -->|rewritten files, exit code| runner
```

## Containers

One bash script, `pre-commit-just.sh`, and its hook definition, `.pre-commit-hooks.yaml` (language `script`). `tests/test.sh` runs the script directly and through `prek try-repo`. `needs` is an installed app for the `needs.yaml` table, not part of the hook.

## Invariants

- The hook's `files:` pattern in `.pre-commit-hooks.yaml` is the same as the local hook in `.pre-commit-config.yaml` (`scripts/boundaries.sh`, run by `dossier check boundaries`).
- Without `just` on `PATH` the hook fails with a message, never silently passes.
- A file `just` cannot parse is left unchanged and fails the hook.
- Released tags are not moved again (the one rewrite of 2026-11-28 is in CHANGELOG.md): many repos pin them in `rev`.

## Where to start reading

- `pre-commit-just.sh`: the whole hook.
- `.pre-commit-hooks.yaml`: the hook id and the file pattern.
- `tests/test.sh`: one numbered case per behaviour.
