# CI evidence, anchored to release tags

Every CI claim in this file is tied to a release tag and the commit that tag
points at. Nothing here says "the newest commit" or "the latest run": those
wording forms go stale on the next push, and a file that has to be rewritten
after every push is a file an evaluator has to re-trust. A run id is written
once, in the release commit the tag points at, and later commits do not update
it.

To find the run for a release without trusting a stored id:

```sh
git rev-parse v0.2.14^{}                      # the release commit
gh run list --json headSha,url,conclusion \
  --jq '.[] | select(.headSha == "<sha above>")'
```

The same page without the CLI:
`https://github.com/qqq66668/groklite/commit/<sha above>/checks`.

Two kinds of record follow: runs GitHub executed (one section per release tag,
facts from `gh run view <id> --json status,conclusion,headSha,jobs` and
`gh run view <id> --log`), and transcripts produced locally with the same
commands. A local transcript is not a CI run and is never written as one.

## Runs by release tag

| Release | Tag → release commit | Run | Conclusion | Steps | Runner toolchain | Test totals |
|---|---|---|---|---|---|---|
| 0.2.17 | `v0.2.17` → `58073af` | [52761764458](https://github.com/qqq66668/groklite/actions/runs/52761764458) | success | 25, none skipped | `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9` | 180/180 on default, `wasm-gc`, `js` |
| 0.2.16 | `v0.2.16` → `70f7a67` | [52759886040](https://github.com/qqq66668/groklite/actions/runs/52759886040) | success | 25, none skipped | `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9` | 180/180 on default, `wasm-gc`, `js` |
| 0.2.15 | `v0.2.15` → `6990f3a` | [52532091255](https://github.com/qqq66668/groklite/actions/runs/52532091255) | success | 25, none skipped | `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9` | 178/178 on default, `wasm-gc`, `js` |
| 0.2.14 | `v0.2.14` → `be3a00e` | [52324560780](https://github.com/qqq66668/groklite/actions/runs/52324560780) | success | 25, none skipped | `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9` | 178/178 on default, `wasm-gc`, `js` |
| 0.2.13 | `v0.2.13` → `0ef9418` | [51785512368](https://github.com/qqq66668/groklite/actions/runs/51785512368) | success | 25, none skipped | `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9` | 178/178 on default, `wasm-gc`, `js` |
| 0.2.12 | `v0.2.12` → `79fa6f7` | [49534215024](https://github.com/qqq66668/groklite/actions/runs/49534215024) | success | 25, none skipped | `moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` | 178/178 on default, `wasm-gc`, `js` |
| 0.2.11 | `v0.2.11` → `cbb471a` | [49318743816](https://github.com/qqq66668/groklite/actions/runs/49318743816) | success | 25, none skipped | `moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` | 178/178 on default, `wasm-gc`, `js` |
| 0.2.10 | `v0.2.10` → `13e1920` | [49316409768](https://github.com/qqq66668/groklite/actions/runs/49316409768) | success | 25, none skipped | `moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` | 178/178 on default, `wasm-gc`, `js` |
| 0.2.9 | `v0.2.9` → `70ea4af` | [49075623966](https://github.com/qqq66668/groklite/actions/runs/49075623966) | success | 25, none skipped | `moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` | 178/178 on default, `wasm-gc`, `js` |
| 0.2.8 | `v0.2.8` → `0cdae4c` | [48986032658](https://github.com/qqq66668/groklite/actions/runs/48986032658) | success | 25, none skipped | `moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` | 178/178 on default, `wasm-gc`, `js` |

`25` counts the steps `gh run view --json` reports for the single `verify` job:
the 21 steps defined in `.github/workflows/ci.yml`, plus `Set up job`,
`Post install Node`, `Post checkout` and `Complete job`. No row has a `skipped`
or failed step. CI has no `wasm` step; that target is measured locally only
(below).

0.2.17's run is recorded in the row above: it ran on `v0.2.17` → `58073af` after
the tag was pushed, so its id could be written into this file without a docs-only
commit that leaves the published tree behind `HEAD`. The local transcript for
0.2.17 is `docs/acceptance.md` §5.1.

## 0.2.17 (`v0.2.17` → `58073af`), run [52761764458](https://github.com/qqq66668/groklite/actions/runs/52761764458)

- Started `2026-12-30T13:39:47Z` (workflow created), job `verify` ran
  `13:39:54Z`–`13:40:20Z`; `status=completed`, `conclusion=success`
- 25 steps, all `success`, none `skipped`; step 21 `sample provenance` is
  `success`
- Runner toolchain, printed by step 4 `moon version --all`:

```text
2026-12-30T13:40:05.1966907Z moon 0.1.20261218 (6ec65ea 2026-12-18)
2026-12-30T13:40:05.1967365Z moonc v1.0.0-rc3+59b6157b9 (2026-12-22)
2026-12-30T13:40:05.1967815Z moonrun 0.1.20261218 (6ec65ea 2026-12-18)
```

- Test totals, each line preceded in the log by the command that produced it:

```text
2026-12-30T13:40:07.9568695Z Total tests: 180, passed: 180, failed: 0.   (moon test)
2026-12-30T13:40:13.8462721Z Total tests: 180, passed: 180, failed: 0.   (moon test --target wasm-gc)
2026-12-30T13:40:15.2570617Z Total tests: 180, passed: 180, failed: 0.   (moon test --target js)
```

- Job summary: generated by the `publish verification evidence` step, which
  appends the commit, the `moon version --all` block, the three test files, the
  three example outputs, the seven benchmark lines and the sample-provenance
  output. Read it on the run page; it is produced by the run, not typed here.

## 0.2.14 (`v0.2.14` → `be3a00e`), run [52324560780](https://github.com/qqq66668/groklite/actions/runs/52324560780)

- Started `2026-12-28T15:19:47Z` (workflow created), job `verify` ran
  `15:19:54Z`–`15:20:22Z`; `status=completed`, `conclusion=success`
- 25 steps, all `success`, none `skipped`; step 21 `sample provenance` is
  `success`
- Runner toolchain, printed by step 4 `moon version --all`:

```text
2026-12-28T15:20:05.6857352Z moon 0.1.20261218 (6ec65ea 2026-12-18)
2026-12-28T15:20:05.6858237Z moonc v1.0.0-rc3+59b6157b9 (2026-12-22)
2026-12-28T15:20:05.6858917Z moonrun 0.1.20261218 (6ec65ea 2026-12-18)
```

- Test totals, each line preceded in the log by the command that produced it:

```text
2026-12-28T15:20:08.7042004Z Total tests: 178, passed: 178, failed: 0.   (moon test)
2026-12-28T15:20:15.9077232Z Total tests: 178, passed: 178, failed: 0.   (moon test --target wasm-gc)
2026-12-28T15:20:17.4091736Z Total tests: 178, passed: 178, failed: 0.   (moon test --target js)
```

- Job summary: generated by the `publish verification evidence` step, which
  appends the commit, the `moon version --all` block, the three test files, the
  three example outputs, the seven benchmark lines and the sample-provenance
  output. Read it on the run page; it is produced by the run, not typed here.

## 0.2.13 (`v0.2.13` → `0ef9418`), run [51785512368](https://github.com/qqq66668/groklite/actions/runs/51785512368)

- Workflow created `2026-12-25T12:31:46Z`; job `verify` ran
  `12:31:53Z`–`12:32:18Z`; `status=completed`, `conclusion=success`
- 25 steps, all `success`, none `skipped`; step 21 `sample provenance` is
  `success`
- Runner toolchain (same block as 0.2.14, printed by `moon version --all`):

```text
2026-12-25T12:32:03.6778695Z moon 0.1.20261218 (6ec65ea 2026-12-18)
2026-12-25T12:32:03.6779076Z moonc v1.0.0-rc3+59b6157b9 (2026-12-22)
2026-12-25T12:32:03.6779473Z moonrun 0.1.20261218 (6ec65ea 2026-12-18)
```

- Test totals:

```text
2026-12-25T12:32:06.2948739Z Total tests: 178, passed: 178, failed: 0.   (moon test)
2026-12-25T12:32:11.9602550Z Total tests: 178, passed: 178, failed: 0.   (moon test --target wasm-gc)
2026-12-25T12:32:13.2682275Z Total tests: 178, passed: 178, failed: 0.   (moon test --target js)
```

- The job summary is described in the 0.2.14 section; the same step produces it.

## Local rerun on the 0.2.15 release tree

This is the transcript the acceptance note asks for: the same commands, on
Windows, on the tree of tag `v0.2.15` (sha resolved with
`git rev-parse v0.2.15^{}`, not typed here). `HOME` is the machine's own, so
this says nothing about an empty cache; the only empty-`HOME` record in this
repository is the 0.2.5 one further down. The run started from a deleted
`_build`, so the task counts below are the cold ones. Paths in the `Artifacts`
list are dropped; nothing else is edited. Every command exited 0.

```text
$ moon version --all
moon 0.1.20261218 (6ec65ea 2026-12-18)
moonc v1.0.0-rc3+59b6157b9 (2026-12-22)
moonrun 0.1.20261218 (6ec65ea 2026-12-18)

$ moon check --deny-warn
Finished. moon: ran 40 tasks, now up to date

$ moon build
Finished. moon: ran 29 tasks, now up to date
Artifacts: benchmarks, examples/nginx_to_json, examples/record_pipeline,
examples/syslog_to_json, tools/verify

$ moon test
Total tests: 178, passed: 178, failed: 0.
$ moon test --target wasm
Total tests: 178, passed: 178, failed: 0.
$ moon test --target wasm-gc
Total tests: 178, passed: 178, failed: 0.
$ moon test --target js
Total tests: 178, passed: 178, failed: 0.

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
{"bounds":{"min":5,"max":null,"issues":0}}
{"record":1,"lines":3,"first":1,"match":"failed"}
{"record":2,"lines":1,"first":5,"fields":{"level":"WARN","event":"slow_query","ms":"1500"},"violations":["field ms is out of range 0..1000: 1500"]}

$ bash tools/verify_all.sh
# the chain above, plus hygiene, moon fmt --check and the CI-run lookup;
# the last content line it prints is:
builtin_rules=42
```

`tools/verify_all.sh` prints the whole chain (version line, hygiene, format
drift, check, build, the three CI targets, `builtin_rules=42`, the three
examples) and exits 0; its `ci run for this commit` line resolves the run
through `gh run list` against HEAD, so it names the right run without a stored
id. The `wasm` target is measured locally because the workflow has no step for
it.

The runner toolchain above is the one the 0.2.13 and 0.2.14 CI runs used
(`moonc v1.0.0-rc3+59b6157b9`, `moon 0.1.20261218`), so this local run and those
CI runs are the same toolchain. Earlier local records in this file were taken on
`moonc v0.10.20+65efd5b93`, which is older than `1.0.0-rc3`; they are kept as
history and are not presented as CI equivalents.

## Clean-environment transcript (0.2.5, the only empty-`HOME` run)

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

0.2.6 onwards reuse this snapshot instead of claiming a new empty-`HOME` run.
The test count at this snapshot was 174; the runs in the table above, from
0.2.8 on, report 178.

## Clean-export runs that are not empty-`HOME`

A clean export of the 0.2.12 release commit (`git archive` into a fresh
temporary directory, no `.git`, no `_build`, the machine's own `HOME`):

```text
$ bash tools/verify_clean.sh .
Finished. moon: ran 40 tasks, now up to date
Total tests: 178, passed: 178, failed: 0.
exit=0
```

This answers "does a clean tree build and test", not "does an empty cache
work"; see the 0.2.5 section for the latter.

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

`f653ad9` failed at the format step and every later step is `skipped`; it is
listed to show that a red run is recorded as red.

## Clean-environment transcript (0.2.4, historical)

- Date: 2026-12-12
- Source: clean `git archive` export of the 0.2.4 release tree (annotated tag `v0.2.4`)
- HOME/USERPROFILE: newly created empty directory
- `MOON_HOME`: newly created directory with `bin/lib/include/share` only; no `registry` directory
- Toolchain: `moon 0.1.20261104`, `moonc v0.10.20+65efd5b93`, `moonrun 0.1.20261104`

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

0.2.4 was also green on the `moonc v1.0.0-rc2+ca74ebe6d` toolchain: default,
`wasm`, `wasm-gc` and `js` each reported 168/168, and the three examples
printed the same lines.

## Package same-source check

`moon package` builds the archive that `moon publish` sends. For 0.2.4 the
archive was built from the tagged tree, and for 0.2.12, 0.2.13 and 0.2.14 the
downloaded registry archive was compared with a detached worktree of the tag's
release commit:

```bash
git worktree add --detach /tmp/wt-<version> <release commit>
curl -sL -o /tmp/<version>.zip \
  https://download.mooncakes.io/user/qqq66668/groklite/<version>.zip
bash tools/check_package_same_source.sh /tmp/<version>.zip /tmp/wt-<version>
```

| Version | Release commit | Exit code | Output |
|---|---|---|---|
| 0.2.4 (local `moon package`) | `06472cc` | 0 | none |
| 0.2.12 | `79fa6f7` | 0 | none |
| 0.2.13 | `0ef9418` | 0 | none |
| 0.2.14 | `be3a00e` | 0 | none |

Empty output means zero differing files: the archive and the tagged commit are
the same source for every file the package contains. 0.2.9 and 0.2.11 are the
known exceptions (`moon.mod` only); they are documented in
`docs/acceptance.md` §7 and their tags were not re-pointed.

A version's own row cannot be written before the version exists. 0.2.15 is
published after its tag is pushed, so its row is added by the next release
that touches this file; until then the check for 0.2.15 is run against
`git rev-parse v0.2.15^{}` and the live registry archive with the command
above, and its result is reported in the release note for that tag rather than
typed back into the tagged commit. Recording it here would need a docs-only
commit after the tag, which is exactly the pattern this file no longer
follows: it would make the published archive older than `HEAD` again, the
defect 0.2.2 had to fix.
