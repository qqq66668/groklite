#!/usr/bin/env python3
"""Generate docs/commits-by-period.md from git history.

Period boundary: the December 2026 monthly contest, 2026-12-01 through
2026-12-31 (the official page currently labels the season "十二月赛" and the
second quarter as November-January; registration/acceptance deadlines are
subject to the official notice). Everything before 2026-12-01 is classified as
prior accumulation.
"""

from __future__ import annotations

import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "commits-by-period.md"
START = "2026-12-01"
END = "2026-12-31"


def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True, encoding="utf-8").strip()


def main() -> None:
    head = git("rev-parse", "--short", "HEAD")
    rows = []
    for line in git(
        "log", "--reverse", "--date=short", "--format=%h%x09%ad%x09%s"
    ).splitlines():
        commit, date, subject = line.split("\t", 2)
        layer = "本期新增" if START <= date <= END else "此前积累"
        rows.append((commit, date, layer, subject))
    prior = sum(1 for row in rows if row[2] == "此前积累")
    current = len(rows) - prior
    lines = [
        "# Commits by contest period",
        "",
        f"- Generated at `HEAD = {head}` by `python tools/commits_by_period.py`.",
        f"- Period: {START} through {END} (2026 MoonBit Hackathon, December monthly",
        "  contest; second quarter 2026-11 to 2027-01). Official registration and",
        "  acceptance deadlines are subject to the event notice:",
        "  https://moonbitlang.github.io/Hackathon2026/",
        f"- Rows in this table: {len(rows)}; prior accumulation: {prior}; current period: {current}.",
        "- The commit that contains this file is the table-generating evidence commit",
        "  and is therefore not listed in its own table. `git rev-list --count HEAD`",
        "  is one larger than the row count.",
        "",
        "| # | commit | date | layer | subject |",
        "|---:|---|---|---|---|",
    ]
    for index, (commit, date, layer, subject) in enumerate(rows, 1):
        subject = subject.replace("|", "\\|")
        lines.append(f"| {index} | `{commit}` | {date} | {layer} | {subject} |")
    lines.append("")
    OUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"wrote {OUT} ({len(rows)} rows: {prior} prior, {current} current)")


if __name__ == "__main__":
    main()
