# Demo: what the recording shows, and how to re-run it

**Status: `docs/demo.gif` is a historical recording, not evidence for the current
release.** It was captured at 0.1.0 and the repository is now at 0.2.12; a GIF cannot
carry a version stamp, so this file does not pretend the two agree. The authoritative
demo is the command list in the next section, run against the current checkout.

## What `docs/demo.gif` is

- File: `docs/demo.gif`, 80320 bytes
- Added in commit `d1fc40b` on 2026-11-13, when `moon.mod` declared 0.1.0
- Not re-recorded since: 83 commits and 25 published releases landed after it
  was captured (`0.1.0` was published the same day; `0.2.0` on 2026-12-07;
  current version 0.2.12). It illustrates the examples' behaviour; it does not
  prove that the current tree behaves the same way.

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
count come from `bash tools/verify_all.sh` (see below), not from the gif.

```sh
# 0. Which version, and which toolchain?
grep -E '^version' moon.mod
moon version --all
git rev-parse --short HEAD

# 1. Access log: four fields, then a contract violation
moon run examples/nginx_to_json

# 2. Syslog: prefix parsing plus record assembly
moon run examples/syslog_to_json

# 3. The four stages on one input
moon run examples/record_pipeline

# 4. Everything the README claims, in one pass
bash tools/verify_all.sh     # or: just verify
```

Re-run on the current 0.2.12 tree (2026-12-17, Windows, toolchain
`moon 0.1.20261104 (940aa18 2026-11-04)` / `moonc v0.10.20+65efd5b93 (2026-11-05)`);
the same lines are quoted in `README.md`, and `tools/check_example_output.sh` compares
them there on every run:

```text
$ grep -E '^version' moon.mod
version = "0.2.12"

$ moon version --all
moon 0.1.20261104 (940aa18 2026-11-04)
moonc v0.10.20+65efd5b93 (2026-11-05)
moonrun 0.1.20261104 (940aa18 2026-11-04)
Feature flags enabled: rr_moon_mod,rr_moon_pkg
```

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
{"bounds":{"min":5,"max":null,"issues":0}}
{"record":1,"lines":3,"first":1,"match":"failed"}
{"record":2,"lines":1,"first":5,"fields":{"level":"WARN","event":"slow_query","ms":"1500"},"violations":["field ms is out of range 0..1000: 1500"]}
```

## If a recording of the current version is required

A replacement recording has to be captured on a machine with a screen recorder; it
cannot be synthesised here, and this evidence round did not fabricate one. When it is
captured, replace `docs/demo.gif`, and update the commit and version in this file so
the two agree. Until then this file, not the gif, is the demo evidence: it names the
version, the commit, the commands and the exact output, and
`tools/check_example_output.sh` compares those same lines in `README.md` on every CI
run, so a drift in either file shows up as a red step.