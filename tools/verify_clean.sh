#!/usr/bin/env bash
# Run the README verification from a clean export of HEAD.
# Usage: bash tools/verify_clean.sh [repo-root]
#
# The exit status is the result of `moon check` / `moon test`, never the result of
# removing the temporary export: on Windows the toolchain can still hold a handle
# on the directory right after the run, and `rm -rf` then fails with
# "Device or resource busy". That cleanup failure must not turn a green run red.
set -uo pipefail

repo=${1:-$(pwd)}
tmp=$(mktemp -d)

cleanup() {
  rm -rf "$tmp" 2>/dev/null || true
}
trap cleanup EXIT

git -C "$repo" archive HEAD | tar -x -C "$tmp" || exit 1
cd "$tmp" || exit 1

status=0
moon check --deny-warn || status=1
moon test || status=1
exit "$status"
