#!/usr/bin/env bash
# One command that reproduces every number the README and the proposal quote.
#
# This is the review entry point: it prints the version, the test total on all
# three targets, the built-in rule count, the real output of the three examples,
# and the URL of the CI run recorded for this commit. It writes nothing.
#
#   just verify          # or:
#   bash tools/verify_all.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

say() { printf '\n== %s\n' "$1"; }

say "version (moon.mod)"
grep -E '^version' moon.mod

say "hygiene"
bash tools/check_no_pii.sh

say "format drift"
moon fmt --check

say "check (wasm-gc, warnings are errors)"
moon check --target wasm-gc --deny-warn

say "build"
moon build

say "tests: default target"
moon test | grep -E '^Total tests:'

say "tests: wasm-gc"
moon test --target wasm-gc | grep -E '^Total tests:'

say "tests: js"
moon test --target js | grep -E '^Total tests:'

say "built-in rules"
moon run tools/verify -- rules | tail -n 1

say "example: nginx_to_json"
moon run examples/nginx_to_json

say "example: syslog_to_json"
moon run examples/syslog_to_json

say "example: record_pipeline"
moon run examples/record_pipeline

say "ci run for this commit"
HEAD_SHA="$(git rev-parse HEAD)"
if command -v gh >/dev/null 2>&1 &&
  gh run list --limit 1 --json url >/dev/null 2>&1; then
  MATCH="$(gh run list --limit 20 --json headSha,url,conclusion,createdAt \
    --jq ".[] | select(.headSha == \"$HEAD_SHA\") | \"\(.url) \(.conclusion) \(.createdAt)\"" \
    | head -n 1)"
  if [ -n "$MATCH" ]; then
    printf '%s\n' "$MATCH"
  else
    echo "no run found for HEAD in the last 20; see docs/ci-evidence.md"
  fi
else
  echo "gh unavailable; the run recorded for this commit is in docs/ci-evidence.md:"
  grep -E 'actions/runs/[0-9]+' docs/ci-evidence.md | head -n 1
fi

say "same source: tag, HEAD"
git rev-parse HEAD
git tag --points-at HEAD
git rev-parse "v$(grep -E '^version' moon.mod | sed -E 's/.*"(.*)".*/\1/')^{}"