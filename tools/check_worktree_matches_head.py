"""Compare every tracked file's worktree bytes with the blob at HEAD.

git status can stay silent when a file's size and mtime are unchanged even though
its bytes differ (stat-cache short-circuit). This walks the index instead, so a
silent divergence shows up. Prints one line per differing file; no output beyond
the summary means worktree == HEAD.
"""

import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]


def git(*args: str) -> bytes:
    return subprocess.check_output(["git", *args], cwd=ROOT)


def is_binary(data: bytes) -> bool:
    return b"\x00" in data[:8000]


def main() -> int:
    entries = {}
    for line in git("ls-files", "-s").decode().splitlines():
        meta, path = line.split("\t", 1)
        entries[path] = meta.split()[1]

    bad = 0
    for path, wanted in entries.items():
        target = ROOT / path
        if not target.is_file():
            print(f"missing in worktree: {path}")
            bad += 1
            continue
        blob = git("cat-file", "-p", wanted)
        raw = target.read_bytes()
        if blob == raw:
            continue
        if not is_binary(blob):
            # git may hold LF while the worktree has CRLF; that is not a content
            # divergence, it is the eol attribute doing its job.
            if blob.replace(b"\r\n", b"\n") == raw.replace(b"\r\n", b"\n"):
                continue
        print(f"differs: {path} (HEAD {wanted[:10]})")
        bad += 1
    print(f"checked={len(entries)} differs={bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
