#!/usr/bin/env bash
# Tag a release. Run it as `just release <version> [push]`, which runs the gate (`just q-check`) first.
# Usage: scripts/release.sh <version> [push]
#   <version>  e.g. 0.3.0, no "v"
#   push       also push the tag to origin, which makes the release workflow create the GitHub release
# Refuses unless: on main, clean tree, HEAD equals origin/main, the tag is free, CHANGELOG.md has a "## [<version>]"
# section and the README example uses rev "v<version>".
set -euo pipefail

die() {
  echo "release: $1" >&2
  exit 1
}

version="${1:-}"
push="${2:-}"
if [[ ! ${version} =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || [[ -n ${push} && ${push} != push ]]; then
  echo "usage: scripts/release.sh <X.Y.Z> [push]" >&2
  exit 2
fi
tag="v${version}"

cd "$(git rev-parse --show-toplevel)"
branch="$(git branch --show-current)"
[[ ${branch} == main ]] || die "not on main"
changes="$(git status --porcelain)"
[[ -z ${changes} ]] || die "the tree has uncommitted changes"
git fetch --quiet origin main --tags
head="$(git rev-parse HEAD)"
remote="$(git rev-parse origin/main)"
[[ ${head} == "${remote}" ]] || die "main differs from origin/main"
if git rev-parse --quiet --verify "refs/tags/${tag}" >/dev/null; then
  die "tag ${tag} exists"
fi
grep -qF "## [${version}]" CHANGELOG.md || die "CHANGELOG.md has no '## [${version}]' section"
grep -qF "rev: \"${tag}\"" README.md || die "the README example does not use rev \"${tag}\""

git tag -a "${tag}" -m "${tag}"
echo "release: created tag ${tag} on ${head}"
if [[ ${push} == push ]]; then
  git push origin "${tag}"
  echo "release: pushed ${tag}"
else
  echo "release: not pushed; run: git push origin ${tag}"
fi
