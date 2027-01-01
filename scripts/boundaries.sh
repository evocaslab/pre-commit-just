#!/usr/bin/env bash
# Usage: scripts/boundaries.sh
# The ARCHITECTURE.md invariant `dossier check boundaries` runs: the published hook and the local hook
# that tests it use the same `files:` pattern. Bash 3.2 compatible.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# The `files:` value of the format-justfile hook in the given file.
pattern() {
  awk '
    /- id:/ { inside = ($0 ~ /- id: format-justfile[[:space:]]*$/) }
    inside && /^[[:space:]]*files:/ { sub(/^[[:space:]]*files:[[:space:]]*/, ""); print }
  ' "$1"
}

published="$(pattern .pre-commit-hooks.yaml)"
local_hook="$(pattern .pre-commit-config.yaml)"

if [[ -z ${published} || ${published} != "${local_hook}" ]]; then
  echo >&2 "files: differs: .pre-commit-hooks.yaml=[${published}] .pre-commit-config.yaml=[${local_hook}]"
  exit 1
fi
echo "files: ${published}"
