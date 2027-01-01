#!/usr/bin/env bash
# Tests for scripts/release.sh and `just rel-check`: every refusal, and the runs that pass, in a scratch repo with its own origin.
#
# Usage: tests/release.sh      (needs `git` and `just`; `just q-test` runs it)

set -o errexit
set -o pipefail
set -o nounset

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
failures=0
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

fail() {
  echo >&2 "FAIL: $*"
  failures=$((failures + 1))
}

# A clean main, equal to origin/main, that the script accepts for 0.3.0.
new_repo() {
  repo="${work}/$1"
  git init --quiet --bare "${repo}.git"
  git init --quiet "${repo}"
  git -C "${repo}" symbolic-ref HEAD refs/heads/main
  printf '## [0.3.0]\n' >"${repo}/CHANGELOG.md"
  printf 'rev: "v0.3.0"\n' >"${repo}/README.md"
  git -C "${repo}" add CHANGELOG.md README.md
  git -C "${repo}" commit --quiet -m init
  git -C "${repo}" remote add origin "${repo}.git"
  git -C "${repo}" push --quiet origin main
}

# expect <exit code> <message> [release.sh arguments...], run in ${repo}.
expect() {
  local want="$1" text="$2" got=0 output
  shift 2
  output="$(cd "${repo}" && "${BASH}" "${root}/scripts/release.sh" "$@" 2>&1)" || got=$?
  [[ ${got} -eq ${want} ]] || fail "${repo##*/}: exit ${got}, want ${want}: ${output}"
  case "${output}" in
    *"${text}"*) ;;
    *) fail "${repo##*/}: '${text}' not shown: ${output}" ;;
  esac
}

new_repo usage
expect 2 "usage: scripts/release.sh <X.Y.Z> [push]" v0.3.0
expect 2 "usage: scripts/release.sh <X.Y.Z> [push]" 0.3
expect 2 "usage: scripts/release.sh <X.Y.Z> [push]" 0.3.0 dry-run

new_repo branch
git -C "${repo}" checkout --quiet -b feature
expect 1 "release: not on main" 0.3.0

new_repo dirty
echo more >>"${repo}/README.md"
expect 1 "release: the tree has uncommitted changes" 0.3.0

new_repo ahead
git -C "${repo}" commit --quiet --allow-empty -m local
expect 1 "release: main differs from origin/main" 0.3.0

new_repo tagged
git -C "${repo}" tag v0.3.0
expect 1 "release: tag v0.3.0 exists" 0.3.0

new_repo changelog
echo '## [0.2.0]' >"${repo}/CHANGELOG.md"
git -C "${repo}" commit --quiet -am change
git -C "${repo}" push --quiet origin main
expect 1 "release: CHANGELOG.md has no '## [0.3.0]' section" 0.3.0

new_repo readme
echo 'rev: "v0.2.0"' >"${repo}/README.md"
git -C "${repo}" commit --quiet -am change
git -C "${repo}" push --quiet origin main
expect 1 'release: the README example does not use rev "v0.3.0"' 0.3.0

# The same repo, untouched, is accepted: the refusals above come from the one change each made.
new_repo accepted
expect 0 "release: created tag v0.3.0" 0.3.0
git -C "${repo}" rev-parse --quiet --verify refs/tags/v0.3.0 >/dev/null || fail "accepted: no tag"

# rel_check <exit code> <message>: `just rel-check v0.3.0` of this repo's justfile, run in ${repo}.
rel_check() {
  local got=0 output
  output="$(just --justfile "${root}/justfile" --working-directory "${repo}" rel-check v0.3.0 2>&1)" || got=$?
  [[ ${got} -eq $1 ]] || fail "rel-check ${repo##*/}: exit ${got}, want $1: ${output}"
  case "${output}" in
    *"$2"*) ;;
    *) fail "rel-check ${repo##*/}: '$2' not shown: ${output}" ;;
  esac
}

new_repo consistent
git -C "${repo}" tag v0.3.0
rel_check 0 "v0.3.0 is consistent"
echo '## [0.2.0]' >"${repo}/CHANGELOG.md"
rel_check 1 "CHANGELOG.md has no section for v0.3.0"
git -C "${repo}" checkout --quiet CHANGELOG.md
echo 'rev: "v0.2.0"' >"${repo}/README.md"
rel_check 1 "README.md example does not use rev v0.3.0"
git -C "${repo}" checkout --quiet README.md
git -C "${repo}" commit --quiet --allow-empty -m side
git -C "${repo}" tag --force v0.3.0 >/dev/null
rel_check 1 "v0.3.0 is not on origin/main"

if [[ ${failures} -gt 0 ]]; then
  echo >&2 "${failures} check(s) failed"
  exit 1
fi
echo "All release tests passed."
