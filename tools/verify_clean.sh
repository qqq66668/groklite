#!/usr/bin/env bash
# Run the README verification from a clean export of HEAD.
# Usage: bash tools/verify_clean.sh [repo-root]
set -euo pipefail

repo=${1:-$(pwd)}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git -C "$repo" archive HEAD | tar -x -C "$tmp"
cd "$tmp"
moon check --deny-warn
moon test
