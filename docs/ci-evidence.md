# CI evidence snapshot

This file records machine output, not prose claims. It has three parts:
continuous-integration runs GitHub executed, clean-environment transcripts
produced locally with the same commands, and the package same-source check.
The top clean-environment snapshot is 0.2.5; the 0.2.4 section below is kept as
historical comparison and is not the current count.

## Clean-environment transcript (0.2.5, current)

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
0.2.5 clean-environment snapshot rather than claiming a new clean run.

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
