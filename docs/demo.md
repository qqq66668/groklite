# Demo: what the recording shows, and how to re-run it

**Status: `docs/demo.gif` was re-recorded on the 0.2.12 tree (current release 0.2.13 reuses it; no example output changed).** It was captured
on commit `b5da44f` (2026-12-25, UTC+8), `moon.mod` version `0.2.12`, toolchain
`moon 0.1.20261104 (940aa18 2026-11-04)` / `moonc v0.10.20+65efd5b93` /
`moonrun 0.1.20261104`. The GIF itself is carried by the docs commit that
follows `b5da44f`; the recorded tree is `b5da44f`.

## What `docs/demo.gif` shows

A real terminal session on the `b5da44f` checkout, in this order:

1. `grep -E '^version' moon.mod` → `version = "0.2.12"`
2. `moon version --all` → the toolchain lines quoted below
3. `git rev-parse --short HEAD` → `b5da44f`
4. `moon run examples/nginx_to_json`
5. `moon run examples/syslog_to_json`
6. `moon run examples/record_pipeline`

The recording is a real PTY session, not a rendered mock. The example behaviour
is re-checked on every CI run rather than trusted from the recording:

- `tools/check_example_output.sh` compares the output of all three examples against
  the blocks printed in `README.md`, and CI runs it right after the three example
  steps. If an example's output drifts, that step fails.
- The original GIF from commit `d1fc40b` (2026-11-13, when `moon.mod` declared
  0.1.0) was replaced by this recording; it is kept only in git history.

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

Re-run on the 0.2.12 tree at `b5da44f` (2026-12-25, Windows, toolchain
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

## Re-recording after a change

If an example or the version changes, re-record from the repository root:

- `moon`/`moonc`/`moonrun` and `bash` must be on `PATH`;
- the tape drives the shell, so run the recorder with the repository root as the
  working directory;
- after recording, update the commit and version in this file so the recorded tree
  and the GIF agree.
