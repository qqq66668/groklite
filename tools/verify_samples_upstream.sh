#!/usr/bin/env bash
# Check that every line in docs/fixtures/real_logs.md still appears byte for byte
# in the pinned upstream specification files it cites.
#
# The pinned commit is fixed here on purpose: the samples are a snapshot, and a
# later upstream edit must not silently rewrite what this repository claims to
# have copied. Nothing is written to the repository; the files are cached under
# $TMPDIR and compared in memory.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMMIT="74a4098582d3331a2b9b18c04d2446f2c0efb648"
BASE="https://raw.githubusercontent.com/logstash-plugins/logstash-patterns-core/$COMMIT/spec/patterns"
CACHE="${TMPDIR:-/tmp}/groklite-upstream-specs-$COMMIT"
mkdir -p "$CACHE"

for file in httpd_spec.rb java_spec.rb syslog_spec.rb; do
  if [ ! -s "$CACHE/$file" ]; then
    curl -fsSL "$BASE/$file" -o "$CACHE/$file"
  fi
done

PY=""
for candidate in python3 python; do
  if command -v "$candidate" >/dev/null 2>&1 &&
    "$candidate" -c 'import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)' >/dev/null 2>&1; then
    PY="$(command -v "$candidate")"
    break
  fi
done
if [ -z "$PY" ]; then
  echo "FAIL no working python3 interpreter found" >&2
  exit 1
fi
"$PY" - "$ROOT" "$CACHE" <<'PY'
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1])
cache = pathlib.Path(sys.argv[2])

# Which pinned file each sample id is supposed to come from.
FILES = {
    "httpd": "httpd_spec.rb",
    "java": "java_spec.rb",
    "tomcat": "java_spec.rb",
    "syslog": "syslog_spec.rb",
    "rfc5424": "syslog_spec.rb",
}


def ruby_literals(text):
    """Yield (line_number, value) for every Ruby string literal in the file."""
    i = 0
    line = 1
    while i < len(text):
        ch = text[i]
        if ch == "\n":
            line += 1
            i += 1
            continue
        if ch == "#":
            while i < len(text) and text[i] != "\n":
                i += 1
            continue
        if ch in "'\"":
            quote = ch
            start_line = line
            i += 1
            out = []
            while i < len(text):
                c = text[i]
                if c == "\\" and i + 1 < len(text):
                    nxt = text[i + 1]
                    # Ruby single quotes only escape \\ and \'; double quotes
                    # take the usual escapes. No sample needs more than these.
                    if quote == "'" and nxt not in ("\\", "'"):
                        out.append(c)
                        i += 1
                        continue
                    mapping = {"n": "\n", "r": "\r", "t": "\t", "0": "\0"}
                    out.append(mapping.get(nxt, nxt))
                    i += 2
                    continue
                if c == quote:
                    i += 1
                    break
                if c == "\n":
                    line += 1
                out.append(c)
                i += 1
            yield start_line, "".join(out)
            continue
        i += 1


def heredoc_lines(text):
    """Yield (line_number, line) for every body line of a Ruby heredoc."""
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        opener = re.search(r"<<[~-]?([A-Z_][A-Z0-9_]*)", lines[i])
        if opener:
            tag = opener.group(1)
            j = i + 1
            while j < len(lines) and lines[j].strip() != tag:
                yield j + 1, lines[j]
                j += 1
            i = j + 1
            continue
        i += 1


def candidates(path):
    """Return {value: line_number} for literals, joins, and heredoc lines."""
    text = path.read_text(encoding="utf-8")
    found = {}
    for lineno, value in ruby_literals(text):
        found.setdefault(value, lineno)
    # Ruby joins adjacent literals with '+'. Join every pair that occurs, which
    # is how tomcat-01 is written upstream (java_spec.rb lines 106-107).
    items = list(ruby_literals(text))
    for left_line, left in items:
        for right_line, right in items:
            if right_line < left_line:
                continue
            joined = left + right
            if joined not in found:
                found[joined] = left_line
    for lineno, line in heredoc_lines(text):
        found.setdefault(line, lineno)
    return found


def read_samples(markdown):
    rows = []
    for raw in markdown.read_text(encoding="utf-8").splitlines():
        body = raw.strip()
        if not body.startswith("| `"):
            continue
        cells = [cell.strip() for cell in body.strip("|").split(" | ")]
        if len(cells) < 4:
            continue
        sample_id = cells[0].strip("`")
        line_cell = cells[-1]
        if not (line_cell.startswith("`") and line_cell.endswith("`")):
            continue
        rows.append((sample_id, line_cell[1:-1]))
    return rows


def main():
    samples = read_samples(root / "docs" / "fixtures" / "real_logs.md")
    if not samples:
        print("FAIL no samples parsed from docs/fixtures/real_logs.md")
        return 1

    loaded = {}
    for name in set(FILES.values()):
        loaded[name] = candidates(cache / name)

    passed = 0
    known_diff = 0
    failed = 0
    for sample_id, expected in samples:
        prefix = sample_id.split("-")[0]
        target = FILES.get(prefix)
        if target is None:
            print(f"FAIL {sample_id} no pinned file mapped for this id")
            failed += 1
            continue
        where = loaded[target]
        exact_at = where.get(expected)
        if exact_at is not None:
            print(f"PASS {sample_id} {target}:{exact_at} bytes={len(expected.encode('utf-8'))}")
            passed += 1
            continue
        # tomcat-03 is the first line of a multi-line upstream literal; the only
        # accepted relaxation is a prefix that ends exactly at a "\n", so a
        # truncated copy can never pass as a whole-line copy.
        prefix_at = None
        for value, at in where.items():
            if value.startswith(expected) and value[len(expected) : len(expected) + 1] == "\n":
                prefix_at = at
                break
        if prefix_at is not None:
            print(
                f"PASS {sample_id} {target}:{prefix_at} "
                f"prefix-of-multiline bytes={len(expected.encode('utf-8'))}"
            )
            passed += 1
            continue
        # One sample is a declared copy difference rather than a copy: upstream
        # indents with TAB, this repository's SPACE rule is "[ ]+", so the copy
        # uses spaces. Folding TAB to space must reproduce the line exactly,
        # otherwise this is a real mismatch and not a known difference.
        known_at = None
        for value, at in where.items():
            if value.replace("\t", " ") == expected.replace("\t", " "):
                known_at = at
                break
        if known_at is not None:
            print(
                f"DIFF {sample_id} {target}:{known_at} tabs-vs-spaces "
                f"bytes={len(expected.encode('utf-8'))}"
            )
            known_diff += 1
            continue
        print(f"FAIL {sample_id} not found byte for byte in {target}")
        failed += 1

    print(
        f"samples={passed + known_diff + failed} passed={passed} "
        f"known_diff={known_diff} failed={failed}"
    )
    return 0 if failed == 0 else 1


raise SystemExit(main())
PY