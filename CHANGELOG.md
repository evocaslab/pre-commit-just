# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- An agent skill in `skills/pre-commit-just/`, plus public-repo docs: brand kit, `ARCHITECTURE.md`, user stories, a
  decision record and `dossier.yaml`.

### Hook fixes

- A justfile named in another case, such as `JustFile` or `.JUSTFILE`, was skipped without a word; `just` reads it, so
  the hook formats it too.
- The message for a missing `just` says how to install it.

### Repository history

- Git history rewritten on 2026-11-28 to replace a personal commit e-mail: every commit SHA changed, and the tags
  `v0.2.0` to `v0.2.2` keep their names but point at the rewritten commits. A `rev: v0.2.2` pin keeps working; a pin
  to a commit SHA (`pre-commit autoupdate --freeze`) needs a new `autoupdate`. A clone from before that date needs
  `git fetch --force --tags` and a reset of `main`.

## [0.2.2] - 2026-10-25

### Fixed

- The hook no longer runs on files whose name merely ends in `just`, such as `robust` or `adjust.txt`. It matches
  `justfile`, `.justfile`, `Justfile` (any case of the first letter) and `*.just`.
- A file `just` cannot parse now prints the `just` error instead of failing silently.

### Changed

- The script starts with `#!/usr/bin/env bash` (it was `#!/bin/bash`), for systems without `/bin/bash` such as NixOS.
- Tests (`tests/test.sh`: direct run, spaces in paths, modules, syntax errors, missing `just`, `prek try-repo`) run in
  CI on Linux and macOS (bash 3.2).

## [0.2.1] - 2025-01-08

- Workflow and README fixes.

## [0.2.0] - 2025-01-08

- First tagged version: the `format-justfile` hook.

[Unreleased]: https://github.com/evocaslab/pre-commit-just/compare/v0.2.2...HEAD
[0.2.2]: https://github.com/evocaslab/pre-commit-just/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/evocaslab/pre-commit-just/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/evocaslab/pre-commit-just/releases/tag/v0.2.0
