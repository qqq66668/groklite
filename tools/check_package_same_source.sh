#!/usr/bin/env bash
# Compare a Mooncakes archive against the tracked files that the package is
# meant to contain. Prints only differences; no output means the archive and
# the repository are the same source.
set -euo pipefail

archive="${1:?usage: check_package_same_source.sh <archive.zip> [repo-root]}"
root="${2:-.}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
unzip -q "$archive" -d "$tmp"

status=0
while IFS= read -r file; do
  case "$file" in
    src/*|examples/*|benchmarks/*|docs/*|tools/*) ;;
    README.md|CHANGELOG.md|CONTRIBUTING.md|THIRD_PARTY_NOTICES.md|LICENSE|moon.mod|justfile|requirements-differential.txt) ;;
    *) continue ;;
  esac
  if [ ! -f "$tmp/$file" ]; then
    echo "missing: $file" >&2
    status=1
  elif ! cmp -s "$tmp/$file" "$root/$file"; then
    echo "differs: $file" >&2
    status=1
  fi
done < <(git -C "$root" ls-files)

exit "$status"
