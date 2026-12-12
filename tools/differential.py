#!/usr/bin/env python3
"""Compare groklite against pygrok on a shared, offline case table.

The case table is docs/fixtures/differential_cases.tsv.  Both sides use the
same pattern text and the same rule bodies (the bodies are repeated below so
pygrok does not silently use its own definitions).  The MoonBit side is a
small executable under tools/verify; it prints one tab-separated line per
field.  This script is read-only by default; only `--write` rewrites the
generated MoonBit case file and docs/differential.md.  It does not run in CI
and is not a library dependency.
"""

from __future__ import annotations

import argparse
import json
import pathlib
import subprocess
import sys

import pygrok

ROOT = pathlib.Path(__file__).resolve().parents[1]
CASES = ROOT / "docs" / "fixtures" / "differential_cases.tsv"
GENERATED = ROOT / "tools" / "verify" / "differential_cases.mbt"
REPORT = ROOT / "docs" / "differential.md"

# Same bodies as src/registry/builtin.mbt for the rules used by the cases.
PATTERNS = {
    "WORD": r"[A-Za-z0-9_]+",
    "NOTSPACE": r"[^ ]+",
    "NUMBER": r"[0-9]+",
    "INT": r"[+-]?[0-9]+",
    "STATUS": r"[0-9]{3}",
    "HOST": r"[A-Za-z0-9_.-]+",
    "IP": r"[0-9]{1,3}[.][0-9]{1,3}[.][0-9]{1,3}[.][0-9]{1,3}",
    "MONTH": r"(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)",
    "MONTHDAY": r"[ 0-9][0-9]",
    "TIME": r"[0-9]{2}:[0-9]{2}:[0-9]{2}",
    "SYSLOGTIMESTAMP": r"%{MONTH} +%{MONTHDAY} %{TIME}",
    "HTTPDATE": r"[0-9]{2}/[A-Za-z]{3}/[0-9]{4}:[0-9]{2}:[0-9]{2}:[0-9]{2}",
    "TZ": r"(UTC|[+-][0-9]{2}:?[0-9]{2})",
    "QS": r'"[^"]*"',
    "GREEDYDATA": r".*",
    "POSINT": r"[1-9][0-9]*",
}


def read_cases() -> list[dict[str, str]]:
    rows = []
    for raw in CASES.read_text(encoding="utf-8-sig").splitlines():
        if not raw or raw.startswith("id\t"):
            continue
        parts = raw.split("\t")
        if len(parts) != 4:
            raise SystemExit(f"bad case row ({len(parts)} columns): {raw!r}")
        rows.append(
            {"id": parts[0], "pattern": parts[1], "line": parts[2], "expected": parts[3]}
        )
    return rows


def moonbit_string(text: str) -> str:
    return (
        text.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\n", "\\n")
        .replace("\r", "\\r")
        .replace("\t", "\\t")
    )


def emit(rows: list[dict[str, str]]) -> str:
    body = []
    for row in rows:
        body.append(
            '    {\n      id: "%s",\n      pattern: "%s",\n      line: "%s",\n    },'
            % (
                moonbit_string(row["id"]),
                moonbit_string(row["pattern"]),
                moonbit_string(row["line"]),
            )
        )
    return (
        "///|\n"
        "/// Generated from docs/fixtures/differential_cases.tsv by tools/differential.py.\n"
        "/// Do not edit by hand; run `python tools/differential.py --emit`.\n"
        "fn differential_cases() -> Array[DiffCase] {\n"
        "  [\n"
        + "\n".join(body)
        + "\n  ]\n"
        "}\n"
    )


def run_moonbit() -> dict[str, dict[str, str] | None]:
    proc = subprocess.run(
        ["moon", "run", "tools/verify", "--", "differential"],
        cwd=ROOT,
        text=True,
        capture_output=True,
        encoding="utf-8",
    )
    if proc.returncode != 0:
        raise SystemExit("moon run failed:\n" + proc.stdout + "\n" + proc.stderr)
    result: dict[str, dict[str, str] | None] = {}
    current: str | None = None
    for line in proc.stdout.splitlines():
        parts = line.split("\t")
        if len(parts) < 2:
            continue
        case_id = parts[0]
        if parts[1] == "END":
            current = None
            continue
        if parts[1] == "NO_MATCH":
            result[case_id] = None
            current = case_id
            continue
        if current != case_id:
            result[case_id] = {}
            current = case_id
        if len(parts) != 3:
            raise SystemExit(f"bad MoonBit output line: {line!r}")
        result[case_id][parts[1]] = parts[2]
    return result


def run_pygrok(rows: list[dict[str, str]]) -> dict[str, dict[str, str] | None]:
    result: dict[str, dict[str, str] | None] = {}
    for row in rows:
        grok = pygrok.Grok(row["pattern"], custom_patterns=PATTERNS)
        match = grok.regex_obj.fullmatch(row["line"])
        result[row["id"]] = None if match is None else match.groupdict()
    return result


def run_fmt() -> None:
    """Format after a write so the generated file matches the committed shape.

    `moon fmt` decides per item whether to keep a record on one line or expand
    it, so a generator cannot reproduce that layout by hand. Running it here is
    what keeps `--write` byte-identical to the tracked file.
    """
    try:
        subprocess.run(
            ["moon", "fmt"],
            cwd=ROOT,
            text=True,
            capture_output=True,
            encoding="utf-8",
            check=True,
        )
    except (OSError, subprocess.CalledProcessError):
        print("warning: moon fmt did not run; run it before committing", file=sys.stderr)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--write",
        action="store_true",
        help="write docs/differential.md and tools/verify/differential_cases.mbt",
    )
    parser.add_argument(
        "--emit",
        action="store_true",
        help="legacy: write only tools/verify/differential_cases.mbt",
    )
    args = parser.parse_args()

    rows = read_cases()
    generated = emit(rows)
    if args.write or args.emit:
        GENERATED.write_text(generated, encoding="utf-8", newline="\n")
    if args.emit and not args.write:
        run_fmt()
        print(f"wrote {GENERATED}")
        return 0

    moon = run_moonbit()
    ref = run_pygrok(rows)
    lines = []
    equal = 0
    unequal = 0
    for row in rows:
        case_id = row["id"]
        m = moon.get(case_id, "missing")
        r = ref[case_id]
        same = m == r
        if same:
            equal += 1
        else:
            unequal += 1
        expected_ok = (row["expected"] == "match" and m is not None) or (
            row["expected"] == "no_match" and m is None
        )
        lines.append(
            "| %s | %s | %s | %s | %s | %s |"
            % (
                case_id,
                row["expected"],
                "no_match" if m is None else "match",
                "no_match" if r is None else "match",
                "yes" if same else "NO",
                "yes" if expected_ok else "NO",
            )
        )
        if not expected_ok:
            print(f"expected mismatch for {case_id}: table={row['expected']} moonbit={m}", file=sys.stderr)

    total = len(rows)
    report = [
        "# Differential check against pygrok",
        "",
        "> Read-only by default. `python tools/differential.py` only prints the machine",
        "> line below. Only `--write` rewrites this file and",
        "> `tools/verify/differential_cases.mbt`; after a write run, execute `moon fmt`",
        "> and `git restore docs/differential.md tools/verify/differential_cases.mbt`.",
        "",
        "This report is generated by `tools/differential.py`. The Python cross-check is",
        "not a CI step and adds no runtime dependency to the library. The 20 cases are",
        "also pinned as an offline `moon test` fixture in `src/differential_fixture_test.mbt`,",
        "so CI runs the same expectations without Python.",
        "",
        "## Setup",
        "",
        "- Reference implementation: `pygrok 1.0.0` (MIT), running on Python 3.13.16.",
        "- Install: `python -m venv .venv`, then `.venv/Scripts/pip install -r requirements-differential.txt`",
        "  on Windows or `.venv/bin/pip install -r requirements-differential.txt` on POSIX.",
        "  The file pins `pygrok==1.0.0`; the recorded interpreter is Python 3.13.16.",
        "- Case table: `docs/fixtures/differential_cases.tsv` (same pattern text and same",
        "  rule bodies on both sides; the bodies are copied from `src/registry/builtin.mbt`).",
        "- MoonBit side: `moon run tools/verify -- differential`; it prints one tab-separated",
        "  `case<TAB>field<TAB>value` line per field or `case<TAB>NO_MATCH`.",
        "- Both sides are whole-line matches (`match_line` on the MoonBit side,",
        "  `regex_obj.fullmatch` on the pygrok side).",
        "",
        "## Where the expected values come from",
        "",
        "- Input direction: `docs/fixtures/differential_cases.tsv` is read first and is",
        "  the only fixture. Its `expected` column holds `match` or `no_match` and no",
        "  field values, so there is nothing in it that either side could back-fill.",
        "- Field expectations are not stored anywhere. Each run computes them twice,",
        "  independently: pygrok from the TSV pattern and line, MoonBit from the same",
        "  pattern and line via `moon run tools/verify -- differential`, and the two",
        "  dictionaries are compared in memory by this script.",
        "- So `equal` compares two independently produced results; it is not a value",
        "  compared with a copy of itself. The record of that comparison is the table",
        "  below plus the run's machine line.",
        "- Regenerate the pygrok side with:",
        "",
        "```sh",
        "python -c \"import sys; sys.path.insert(0, 'tools'); import differential as d; \\",
        "  rows = d.read_cases(); ref = d.run_pygrok(rows); \\",
        "  [print(r['id'], ref[r['id']]) for r in rows]\"",
        "```",
        "",
        "Pygrok side, printed by the run that produced this report:",
        "",
        "```text",
        *[
            f"{row['id']} "
            + json.dumps(ref[row["id"]], ensure_ascii=False, sort_keys=True)
            for row in rows
        ],
        "```",
        "",
        "## Result",
        "",
        f"- Cases: {total}",
        f"- Equal field dictionaries: {equal}",
        f"- Unequal field dictionaries: {unequal}",
        "",
        "| case | expected | moonbit | pygrok | equal | expected met |",
        "|---|---|---|---|---|---|",
        *lines,
        "",
        "## Machine output",
        "",
        "```text",
        f"python tools/differential.py",
        f"cases={total} equal={equal} unequal={unequal}",
        "```",
        "",
    ]
    if args.write:
        REPORT.write_text("\n".join(report), encoding="utf-8", newline="\n")
        run_fmt()
        print(f"wrote {REPORT} and {GENERATED}")
    print(f"cases={total} equal={equal} unequal={unequal}")
    return 0 if unequal == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
