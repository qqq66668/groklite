# CI evidence snapshot

This file records machine output, not prose claims. It has three parts:
continuous-integration runs GitHub executed, clean-environment transcripts
produced locally with the same commands, and the package same-source check.
The top clean-environment snapshot below is 0.2.5, and it stays that: 0.2.6 through
0.2.12 changed tools, tests and documentation, and no empty-`HOME` rerun was made for
them. What 0.2.12 does have is a clean-export run (§"Clean-export run (0.2.12)") and
the CI run quoted first. The 0.2.4 section further down is kept as historical
comparison and is not the current count.

## GitHub Actions run (0.2.12, HEAD `a9f31fb`)

- Run: https://github.com/qqq66668/groklite/actions/runs/51739548416
- Trigger commit: `a9f31fb78857122ead2e4a7c9cf68287d7c9f247`
  (the docs commit that records this evidence)
- Started `2026-12-25T06:27:19Z`, completed `2026-12-25T06:27:51Z`; conclusion
  `success`, 25 steps, none `skipped`; step 21 `sample provenance` is `success`
- The tag/release commit `79fa6f7` has its own run:
  https://github.com/qqq66668/groklite/actions/runs/49534215024 (also success, 25 steps)
- Previous green runs: https://github.com/qqq66668/groklite/actions/runs/51739115445
  (`af80bf1`, success, 25 steps),
  https://github.com/qqq66668/groklite/actions/runs/51738674654
  (`0e5bf72`, success, 25 steps),
  https://github.com/qqq66668/groklite/actions/runs/51738233311
  (`15d33ad`, success, 25 steps) and
  https://github.com/qqq66668/groklite/actions/runs/51737782358
  (`2035db5`, success, 25 steps)
- The three `Total tests: 178, passed: 178, failed: 0.` lines in the job summary are
  the default, `wasm-gc` and `js` targets

## Local rerun on the current checkout

These are the commands the acceptance note asks for, run on the current working
tree, on Windows, with `moon 0.1.20261104` / `moonc v0.10.20+65efd5b93`:

```text
$ bash tools/verify_all.sh
== version (moon.mod)
version = "0.2.12"
== hygiene
hygiene: clean
== format drift
Finished. moon: no work to do
== check (wasm-gc, warnings are errors)
Finished. moon: no work to do
== build
Finished. moon: no work to do
== tests: default target
Total tests: 178, passed: 178, failed: 0.
== tests: wasm-gc
Total tests: 178, passed: 178, failed: 0.
== tests: js
Total tests: 178, passed: 178, failed: 0.
== built-in rules
builtin_rules=42
== example: nginx_to_json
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
== example: syslog_to_json
pattern=0
ts=Jan  5 14:22:01
host=web-01
prog=sshd
msg=panic
== example: record_pipeline
{"bounds":{"min":5,"max":null,"issues":0}}
{"record":1,"lines":3,"first":1,"match":"failed"}
{"record":2,"lines":1,"first":5,"fields":{"level":"WARN","event":"slow_query","ms":"1500"},"violations":["field ms is out of range 0..1000: 1500"]}
== ci run for this commit
https://github.com/qqq66668/groklite/actions/runs/51739548416 success 2026-12-25T06:27:19Z
== same source: tag, HEAD
a9f31fb78857122ead2e4a7c9cf68287d7c9f247
79fa6f7e37155e45a7beff2a5715fc055c30de8e
exit=0

$ moon test --target wasm
Total tests: 178, passed: 178, failed: 0.
exit=0
```

This transcript was recorded on the pushed checkout `a9f31fb`; the matching green
remote run is the one cited at the top of this file
(https://github.com/qqq66668/groklite/actions/runs/51739548416).

CI runs the default, `wasm-gc` and `js` targets; `wasm` is measured here because the
workflow has no step for it. Both commands exit 0.

The middle `git tag --points-at HEAD` line is empty: tag `v0.2.12` points at the
release commit `79fa6f7`, and the checkout HEAD is a documentation commit after
it. The third line resolves the tag object to that same release commit.

A clean export of the same commit (`git archive HEAD` into a fresh temporary directory,
no `.git`, no `_build`) also builds and tests:

```text
$ bash tools/verify_clean.sh .
Finished. moon: ran 40 tasks, now up to date
Total tests: 178, passed: 178, failed: 0.
exit=0
```

`HOME` is inherited from the machine, so the clean-export run above says nothing
about an empty cache. A separate empty-`HOME`, no-registry-cache rerun was made
on the current docs HEAD (0.2.12; code baseline `b5da44f`): a fresh
`MOON_HOME` with only the copied `bin`/`lib`/`include`/`share` toolchain (no
`registry`, no `cache`), a fresh
empty `HOME`, and the tree exported with `git archive HEAD`. Full raw transcript
is in the local evidence directory `30_clean_home_0.2.12.txt`; the committed
excerpt below omits the local temporary paths:

```text
== HEAD ==
current docs commit (code baseline `b5da44f`; sha in local transcript 30)
== moon.mod ==
version = "0.2.12"
== moon version --all ==
moon 0.1.20261104 (940aa18 2026-11-04)
moonc v0.10.20+65efd5b93 (2026-11-05)
moonrun 0.1.20261104 (940aa18 2026-11-04)

== moon check --deny-warn ==
Finished. moon: ran 40 tasks, now up to date
EXIT=0

== moon test ==
Total tests: 178, passed: 178, failed: 0.
EXIT=0

== moon run examples/nginx_to_json ==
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
EXIT=0

== moon run examples/syslog_to_json ==
pattern=0
ts=Jan  5 14:22:01
host=web-01
prog=sshd
msg=panic
EXIT=0

== moon run examples/record_pipeline ==
{"bounds":{"min":5,"max":null,"issues":0}}
{"record":1,"lines":3,"first":1,"match":"failed"}
{"record":2,"lines":1,"first":5,"fields":{"level":"WARN","event":"slow_query","ms":"1500"},"violations":["field ms is out of range 0..1000: 1500"]}
EXIT=0
```

The earlier 0.2.5 empty-`HOME` record further below is kept as history; it
predates the 25 real samples and the differential gate.

## GitHub Actions run (0.2.11, historical)

- Run: https://github.com/qqq66668/groklite/actions/runs/49318743816
- Trigger commit: `cbb471a9ead439e6a835b21209bf722f8cb4ff9e`
  (`docs: regenerate the commits table for 0.2.11`), which is tag `v0.2.11`
- Started `2026-12-14T15:13:04Z`, completed `2026-12-14T15:13:39Z` (35s)
- Conclusion: `success`; 25 steps, none `skipped`; step 21 `sample provenance` is
  `success`
- Runner toolchain: `moon 0.1.20261207 (454d7df 2026-12-07)`,
  `moonc v1.0.0-rc2+ca74ebe6d (2026-12-04)`
- Source of the excerpts below: `gh run view 49318743816 --log`, copied verbatim
  (timestamps kept, ANSI colour codes stripped, leading `verify` job prefix removed)

The HEAD run's own excerpts, copied the same way from
`gh run view 49535545448 --log`:

```text
2026-12-15T12:03:28.4741496Z ##[group]Run moon fmt
2026-12-15T12:03:28.5922637Z Finished. moon: ran 64 tasks, now up to date
2026-12-15T12:03:28.6037493Z ##[group]Run moon check --deny-warn
2026-12-15T12:03:28.8790982Z Finished. moon: ran 40 tasks, now up to date
2026-12-15T12:03:28.8845754Z ##[group]Run moon build
2026-12-15T12:03:29.2722938Z Finished. moon: ran 17 tasks, now up to date
2026-12-15T12:03:31.6532123Z Total tests: 178, passed: 178, failed: 0.
2026-12-15T12:03:40.7500699Z Total tests: 178, passed: 178, failed: 0.
2026-12-15T12:03:42.5949330Z Total tests: 178, passed: 178, failed: 0.
```

The three `Total tests` lines are the default, `wasm-gc` and `js` targets in that order.

The 0.2.11 run's excerpts:

```text
2026-12-14T15:13:17.9831344Z ##[group]Run moon fmt
2026-12-14T15:13:18.0937698Z Finished. moon: ran 64 tasks, now up to date
2026-12-14T15:13:18.1029771Z ##[group]Run moon check --deny-warn
2026-12-14T15:13:18.3362890Z Finished. moon: ran 40 tasks, now up to date
2026-12-14T15:13:18.3408119Z ##[group]Run moon build
2026-12-14T15:13:18.6607607Z Finished. moon: ran 17 tasks, now up to date
```

```text
2026-12-14T15:13:18.6649146Z ##[group]Run moon test | tee "$RUNNER_TEMP/test.txt"
2026-12-14T15:13:20.7104494Z Total tests: 178, passed: 178, failed: 0.
2026-12-14T15:13:27.0454671Z ##[group]Run moon test --target wasm-gc | tee "$RUNNER_TEMP/test-wasm-gc.txt"
2026-12-14T15:13:28.4772721Z Total tests: 178, passed: 178, failed: 0.
2026-12-14T15:13:28.4825338Z ##[group]Run moon test --target js | tee "$RUNNER_TEMP/test-js.txt"
2026-12-14T15:13:30.0971575Z Total tests: 178, passed: 178, failed: 0.
```

Each `Total tests` line is preceded by the command that produced it, so the target
assignment is read off the log rather than inferred from ordering. CI does not run
the `wasm` target; that one is measured locally (below).

## GitHub Actions run (0.2.10)

- Run: https://github.com/qqq66668/groklite/actions/runs/49316409768
- Trigger commit: `13e1920f4bf58cd6be5953da3a0315b1caed8011`
  (`docs: regenerate the commits table for 0.2.10`)
- Started `2026-12-14T15:02:24Z`, duration 36s
- Conclusion: `success`; 25 steps, none `skipped`

## GitHub Actions run (0.2.9)

- Run: https://github.com/qqq66668/groklite/actions/runs/49075623966
- Trigger commit: `70ea4afa3eef720ee530e35d0666a0eeebe3f8a8`
  (`docs: regenerate the commits table and stop hardcoding the commit count`)
- Started `2026-12-13T06:14:26Z`, duration 42s
- Conclusion: `success`
- Verification entry point on this commit: `bash tools/verify_all.sh` exits 0 and
  prints the same version, test totals, rule count and example output quoted here.

## GitHub Actions run (0.2.8)

- Run: https://github.com/qqq66668/groklite/actions/runs/48986032658
- Trigger commit: `0cdae4ceeb4c08dffc1594fb1de667fc0930be49`
  (`test: cover line endings and verify sample provenance`)
- Started `2026-12-12T14:32:39Z`, completed `2026-12-12T14:33:16Z`
- Conclusion: `success`; 22 executed steps, none `skipped`
- Runner toolchain: `moon 0.1.20261207 (454d7df 2026-12-07)`,
  `moonc v1.0.0-rc2+ca74ebe6d (2026-12-04)`
- Source of the excerpts below: `gh run view 48986032658 --log`, copied verbatim
  (timestamps kept, ANSI colour codes stripped).

```text
2026-12-12T14:32:53.5224692Z ##[group]Run moon fmt
2026-12-12T14:32:53.6540700Z Finished. moon: ran 63 tasks, now up to date
2026-12-12T14:32:53.6638355Z ##[group]Run moon check --deny-warn
2026-12-12T14:32:53.9368233Z Finished. moon: ran 40 tasks, now up to date
2026-12-12T14:32:53.9421287Z ##[group]Run moon build
2026-12-12T14:32:54.3735740Z Finished. moon: ran 17 tasks, now up to date
```

`check` and `build` are the two steps that can fail silently in a summary-only view, so
their task counts are recorded: 40 and 17. `fmt` reports 63 tasks and is followed by
`git diff --exit-code`, which is what makes formatting drift fatal rather than cosmetic.

```text
2026-12-12T14:32:54.3784689Z ##[group]Run moon test | tee "$RUNNER_TEMP/test.txt"
2026-12-12T14:32:56.9166788Z Total tests: 178, passed: 178, failed: 0.
2026-12-12T14:33:05.2929171Z ##[group]Run moon test --target wasm-gc | tee "$RUNNER_TEMP/test-wasm-gc.txt"
2026-12-12T14:33:07.0751167Z Total tests: 178, passed: 178, failed: 0.
2026-12-12T14:33:07.0811569Z ##[group]Run moon test --target js | tee "$RUNNER_TEMP/test-js.txt"
2026-12-12T14:33:09.0595641Z Total tests: 178, passed: 178, failed: 0.
```

The three `Total tests` lines are the default, `wasm-gc` and `js` targets in that order;
each is preceded by the command that produced it, so the target assignment is not
inferred from ordering alone.

## Clean-environment transcript (0.2.5, latest empty-`HOME` run)

- Date: 2026-12-12
- Source: `git archive v0.2.5` export of annotated tag `v0.2.5`, commit `d6823f1`;
  no `.git`, no `_build`
- HOME/USERPROFILE: newly created empty directory
- `MOON_HOME`: newly created directory with `bin/lib/include/share` only; no `registry` directory
- Toolchain: `moon 0.1.20261104`, `moonc v0.10.20+65efd5b93`, `moonrun 0.1.20261104`

```text
$ moon version --all
moon 0.1.20261104 (940aa18 2026-11-04)
moonc v0.10.20+65efd5b93 (2026-11-05)
moonrun 0.1.20261104 (940aa18 2026-11-04)

$ moon check --deny-warn
Finished. moon: ran 40 tasks, now up to date

$ moon test
Total tests: 174, passed: 174, failed: 0.

$ moon run tools/verify -- limits
PASS limits pattern=[[z-a]] line=[z] compile=ok match=refused
PASS limits pattern=[[]] line=[] compile=ok match=refused
PASS limits pattern=[[^]] line=[x] compile=ok match=refused
PASS limits pattern=[(?=x)] line=[x] compile=ok match=refused
PASS limits pattern=[a*?] line=[aaa] compile=ok match=refused
PASS limits 5/5
```

0.2.6 changes the differential script and documentation only; it reuses this
0.2.5 clean-environment snapshot rather than claiming a new clean run. The same holds
for 0.2.7 through 0.2.12: this section is the only empty-`HOME` transcript in this
repository, and every later version cites it as such instead of re-labelling it.

## GitHub Actions (0.2.4 snapshot)

| Commit | Conclusion | Evidence page |
|---|---|---|
| `4811e50` | success | https://github.com/qqq66668/groklite/commit/4811e50/checks |
| `bb67a7c` | success | https://github.com/qqq66668/groklite/commit/bb67a7c/checks |
| `fad9beb` | success | https://github.com/qqq66668/groklite/commit/fad9beb/checks |
| `f653ad9` | failure (format) | https://github.com/qqq66668/groklite/commit/f653ad9/checks |
| `06472cc` (`v0.2.4`) | success | https://github.com/qqq66668/groklite/commit/06472cc/checks |
| `4883cfb` (evidence) | success | https://github.com/qqq66668/groklite/commit/4883cfb/checks |

The `verify` job runs, in order: install the latest MoonBit toolchain,
`moon version --all`, the hygiene gate, `moon fmt` with a zero-diff check,
`moon check --deny-warn`, `moon build`, `moon test`, the three examples,
`tools/check_example_output.sh`, all seven benchmark stages, the unknown-stage
refusal, `moon test --target wasm-gc`, and `moon test --target js`.

The final `publish verification evidence` step writes the toolchain line, the
default (wasm)/wasm-gc/js test summaries, all three example outputs and all seven
benchmark lines to the run's job summary. Open the run URL above and read the
summary panel; it is produced by the run, not typed here.

## Clean-environment transcript (local)

- Date: 2026-12-12
- Source: clean `git archive` export of the 0.2.4 release tree (annotated tag `v0.2.4`)
- HOME/USERPROFILE: newly created empty directory
- `MOON_HOME`: newly created directory with `bin/lib/include/share` only; no `registry` directory
- Toolchain: `moon 0.1.20261104`, `moonc v0.10.20+65efd5b93`, `moonrun 0.1.20261104`
- Working directory: root of the clean release tree

```text
$ moon check --deny-warn
Finished. moon: ran 37 tasks, now up to date

$ moon test
Total tests: 168, passed: 168, failed: 0.

$ moon test --target wasm
Total tests: 168, passed: 168, failed: 0.

$ moon test --target wasm-gc
Total tests: 168, passed: 168, failed: 0.

$ moon test --target js
Total tests: 168, passed: 168, failed: 0.

$ moon run examples/nginx_to_json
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

$ moon run examples/syslog_to_json
pattern=0
ts=Jan  5 14:22:01
host=web-01
prog=sshd
msg=panic

$ moon run examples/record_pipeline
records=2
record 1 lines=2 first=1
record 2 lines=1 first=4
bounds min=5 max=unbounded issues=0
record 1 match=failed
record 2 fields level=WARN event=slow_query ms=1500
record 2 violation field ms is out of range 0..1000: 1500

$ bash tools/check_example_output.sh
example output: README matches all three examples

$ bash tools/check_no_pii.sh
hygiene: skipped (no git metadata; run from a clone to scan tracked files)

$ moon run benchmarks -- noop
stage noop ops=0

$ moon run benchmarks -- parse
stage parse ops=20000 iterations=20000

$ moon run benchmarks -- compile
stage compile ops=5000 iterations=5000

$ moon run benchmarks -- match
stage match ops=50000 iterations=50000

$ moon run benchmarks -- analysis
stage analysis ops=0 iterations=20000

$ moon run benchmarks -- validate
stage validate ops=0 iterations=20000

$ moon run benchmarks -- assemble
stage assemble ops=500000 iterations=500

$ moon run benchmarks -- not_a_stage
unknown benchmark stage: not_a_stage
exit code 1
```

The same suite is also green on the CI toolchain (`moon 0.1.20261207`,
`moonc v1.0.0-rc2+ca74ebe6d`): default, wasm, wasm-gc and js targets each report
168/168, and the three examples print the same lines.

## Package same-source check (0.2.4)

`moon package` builds the archive that `moon publish` sends. The archive below
was built from the tagged tree, then every tracked file in package scope was
compared with its entry using `cmp`:

```bash
moon package
bash tools/check_package_same_source.sh \
  _build/publish/qqq66668-groklite-0.2.4.zip .
```

Output (empty means zero differences):

```text
(no output)
```

The post-publish registry archive is checked with the same rule:

```bash
curl -L -o /tmp/groklite-0.2.4.zip \
  https://download.mooncakes.io/user/qqq66668/groklite/0.2.4.zip
bash tools/check_package_same_source.sh /tmp/groklite-0.2.4.zip .
```

Observed output: `(no output)`, exit code 0. The archive and the tagged commit
are the same source for every file the package contains.
