#!/usr/bin/env python3
"""Generate docs/commits-by-period.md from git history.

Period baseline: this table uses a natural-month baseline, 2026-12-01 through
2026-12-31. The official page labels the season "十二月赛", the second quarter
"2026-11 至 2027-01", and says registration/acceptance dates are "以官方通知为准"
(https://moonbitlang.github.io/Hackathon2026/). The script does not claim that
2026-12-31 is the official cutoff; it only applies the stated baseline.
"""

from __future__ import annotations

import argparse
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "commits-by-period.md"
START = "2026-12-01"
END = "2026-12-31"


def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True, encoding="utf-8").strip()


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--write",
        action="store_true",
        help="write docs/commits-by-period.md instead of printing the summary",
    )
    args = parser.parse_args()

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
        f"- Period baseline: {START} through {END} (natural-month baseline).",
        '  Official page wording: "十二月赛"; second quarter "2026-11 至 2027-01";',
        '  registration and acceptance dates "以官方通知为准".',
        "  https://moonbitlang.github.io/Hackathon2026/",
        "- This table does not claim 2026-12-31 is the official cutoff; it applies",
        "  the natural-month baseline above.",
        f"- Rows in this table: {len(rows)}; prior accumulation: {prior}; current period: {current}.",
        "",
        "| # | commit | date | layer | subject |",
        "|---:|---|---|---|---|",
    ]
    for index, (commit, date, layer, subject) in enumerate(rows, 1):
        subject = subject.replace("|", "\\|")
        lines.append(f"| {index} | `{commit}` | {date} | {layer} | {subject} |")
    lines.append("")
    if args.write:
        OUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")
        print(f"wrote {OUT} ({len(rows)} rows: {prior} prior, {current} current)")
    else:
        print(
            f"read-only: {OUT} would be rewritten at HEAD = {head} "
            f"({len(rows)} rows: {prior} prior, {current} current); pass --write to write it"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
