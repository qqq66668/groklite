#!/usr/bin/env bash
# Repository hygiene gate.
#
# Rejects tracked content that carries machine-specific paths, personal identifiers or
# credentials. Project-specific terms belong in .pii-blocklist, which git ignores, so
# the gate never introduces the strings it is meant to catch.
#
# Usage: bash tools/check_no_pii.sh

set -euo pipefail

cd "$(dirname "$0")/.."

# The gate reads tracked content through git, which is what continuous
# integration checks out. An unpacked release tarball has no metadata, so say
# that instead of printing a git error and reporting a vacuous pass.
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo 'hygiene: skipped (no git metadata; run from a clone to scan tracked files)'
    exit 0
fi

status=0

scan() {
  label=$1
  pattern=$2
  hits=$(git grep -nIE -- "$pattern" || true)
  if [ -n "$hits" ]; then
    echo "hygiene: $label" >&2
    echo "$hits" >&2
    echo >&2
    status=1
  fi
}

scan_fixed() {
  label=$1
  term=$2
  hits=$(git grep -nIF -- "$term" || true)
  if [ -n "$hits" ]; then
    echo "hygiene: $label" >&2
    echo "$hits" >&2
    echo >&2
    status=1
  fi
}

scan 'absolute Windows path' '[A-Za-z]:[\/](Users|Documents|Desktop|AppData|projects|workspace)'
scan 'absolute POSIX home path' '/(home|Users)/[A-Za-z0-9._-]+/'
# A GitHub Actions run id, a commit URL and a bare 40-hex commit SHA are public
# records that have to appear when a document cites the run or commit; those
# forms are exempt. A bare long digit run anywhere else is still refused, which
# is what catches phone numbers.
long_digits=$(git grep -nIE -- '[0-9]{11,}' || true)
if [ -n "$long_digits" ]; then
  unexpected=$(printf '%s' "$long_digits" | grep -vE '(actions/runs/|gh run view )[0-9]{11,}|/commit/[0-9a-f]{40}|[0-9a-f]{40}' || true)
  if [ -n "$unexpected" ]; then
    echo 'hygiene: long digit run' >&2
    echo "$unexpected" >&2
    echo >&2
    status=1
  fi
fi
scan 'GitHub token' 'gh[pousr]_[A-Za-z0-9]{20,}'
scan 'AWS access key' 'AKIA[0-9A-Z]{16}'
scan 'private key block' 'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY'

emails=$(git grep -nIE -- '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}' || true)
if [ -n "$emails" ]; then
  unexpected=$(printf '%s' "$emails" | grep -vF 'users.noreply.github.com' || true)
  if [ -n "$unexpected" ]; then
    echo 'hygiene: hard-coded email address' >&2
    echo "$unexpected" >&2
    echo >&2
    status=1
  fi
fi

if [ -f .pii-blocklist ]; then
  while IFS= read -r term; do
    case "$term" in
      '' | '#'*) continue ;;
    esac
    scan_fixed 'blocklist entry' "$term"
  done < .pii-blocklist
fi

# The published package must carry the project and nothing else. A release
# script once sat in the repository and was published with it, so a file that is
# not part of the library is refused rather than shipped.
strays=$(git ls-files | grep -vE '^(src|examples|benchmarks|docs|tools|\.github)/' | grep -vE '^(README\.md|CHANGELOG\.md|CONTRIBUTING\.md|THIRD_PARTY_NOTICES\.md|LICENSE|justfile|moon\.mod|requirements-differential\.txt|\.gitignore|\.gitattributes|\.editorconfig)$' || true)
if [ -n "$strays" ]; then
  echo 'hygiene: file outside the published set' >&2
  echo "$strays" >&2
  echo >&2
  status=1
fi

if [ "$status" -eq 0 ]; then
  echo 'hygiene: clean'
fi
exit "$status"