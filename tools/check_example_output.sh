#!/usr/bin/env bash
# Compare each example's stdout with the fenced block that follows its command in
# README.md. Continuous integration runs the examples but does not otherwise
# compare them, so without this step a changed example leaves the documented
# output behind and the README quietly becomes false.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

extract_block() {
    local command="$1"
    awk -v cmd="$command" '
        $0 == cmd { seen = 1; next }
        seen && /^```$/ {
            fences++
            if (fences == 2) { capture = 1; next }
            if (fences == 3) { exit }
        }
        capture { print }
    ' README.md
}

status=0
for name in nginx_to_json syslog_to_json record_pipeline; do
    command="moon run examples/$name"
    actual="$(mktemp)"
    expected="$(mktemp)"
    moon run "examples/$name" >"$actual"
    extract_block "$command" >"$expected"
    if [ ! -s "$expected" ]; then
        echo "README has no output block for $name" >&2
        status=1
    elif ! diff -u "$expected" "$actual"; then
        echo "README output for $name does not match the example" >&2
        status=1
    fi
    rm -f "$actual" "$expected"
done

if [ "$status" -ne 0 ]; then
    exit 1
fi
echo "example output: README matches all three examples"
