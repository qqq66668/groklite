# Demo: what the recording shows, and how to re-run it

## What `docs/demo.gif` is

- File: `docs/demo.gif`, 80320 bytes
- Added in commit `d1fc40b` on 2026-11-13, when the library was at 0.2.0
- It has not been re-recorded since. The file cannot carry a version stamp, so on
  its own it cannot prove it matches the current HEAD — and it does not: 60+ commits
  and eight releases landed after it was captured.

Per the README text that introduced it, the recording shows an access-log line parsed
into four fields, a contract violation on a second line, and a syslog line read with
the syslog family. That behaviour is re-checked on every CI run, not by trusting the
recording:

- `tools/check_example_output.sh` compares the output of all three examples against
  the blocks printed in `README.md`, and CI runs it right after the three example
  steps. If an example's output drifts, that step fails.
- So the recording is a historical illustration; the *contract* it illustrates is
  enforced against the current tree on every push.

## Re-run it on the current checkout (the authoritative demo)

Any of these is a live demo of the current version. The version, test total and rule
count come from `just verify` (see below), not from the gif.

```sh
# 0. What version is this?
grep -E '^version' moon.mod

# 1. Access log: four fields, then a contract violation
moon run examples/nginx_to_json

# 2. Syslog: prefix parsing plus record assembly
moon run examples/syslog_to_json

# 3. The four stages on one input
moon run examples/record_pipeline

# 4. Everything the README claims, in one pass
bash tools/verify_all.sh     # or: just verify
```

Recorded output of steps 1–3 on 0.2.8 (commit `0cdae4c`, 2026-12-12, Windows,
`moon 0.1.20261104` / `moonc v0.10.20+65efd5b93`); the same lines are quoted in
`README.md`, and `tools/check_example_output.sh` compares them there on every run:

```text
client=10.0.0.7
method=GET
status=404
bytes=1234
violations=0
client=10.0.0.7
method=GET
status=999
bytes=1234
violation=field status is out of range 100..599: 999
```

```text
pattern=0
ts=Jan  5 14:22:01
host=web-01
prog=sshd
msg=panic
```

```text
records=2
record 1 lines=2 first=1
record 2 lines=1 first=4
bounds min=5 max=unbounded issues=0
record 1 match=failed
record 2 fields level=WARN event=slow_query ms=1500
record 2 violation field ms is out of range 0..1000: 1500
```

## If a recording of the current version is required

A replacement recording has to be captured on a machine with a screen recorder; it
cannot be synthesised here. When it is captured, replace `docs/demo.gif`, and update
the commit and version in this file so the two agree. Until then this file, not the
gif, is the demo evidence: it names the version, the commands, the exact output and
the script that keeps that output honest.