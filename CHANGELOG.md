# Changelog

Unreleased work sits under `Unreleased` and moves under a version heading when a
version is cut.

## Unreleased

- No changes yet.

## 0.2.17 - 2026-12-30

- Fix: README code fences. The 0.2.16 quick look opened a `moonbit` fence and
  never closed it, so every fence after line 23 was off by one and the file
  rendered as code from the third line of the new section onward. The stray
  non-English line that sat inside that block is gone; the excerpt is now a
  closed three-line block and the file has 14 balanced pairs.
- Test: the corpus sample table now covers the whole registry (45 of 45, was
  27) and asserts `cases.length() == builtin_registry().size()`, so a rule
  added without a line behind it fails in `moon test` rather than shipping
  unexercised. `WORD`, `NOTSPACE`, `NUMBER`, `INT`, `SPACE`, `STATUS`, `USER`,
  `HOST`, `IP`, `IPORHOST`, `MONTH`, `MONTHDAY`, `TIME`, `SYSLOGTIMESTAMP`,
  `PROG`, `SYSLOGPROG`, `SYSLOGBASE` and `CJK` gained their first sample lines;
  the test is renamed `every builtin rule compiles and matches its corpus
  sample`. Test count is unchanged at 180; rule count is unchanged at 45.
- Docs: version references move to 0.2.17 in README, `docs/acceptance.md`,
  `docs/provenance.md`, `docs/demo.md` and `docs/compiler-crash.md`;
  `docs/ci-evidence.md` gains the 0.2.16 run row (`70f7a67`, success, 25 steps,
  180/180 on default, `wasm-gc` and `js`, `moonc v1.0.0-rc3+59b6157b9`) now that
  it is a completed earlier release.
- Release: 0.2.16 shipped with the broken README, so the fix needs its own
  patch version: 0.2.17 carries code-adjacent test change, docs and the manifest
  bump in one commit.

## 0.2.16 - 2026-12-30

- Feature: three curated built-in rules, all upstream-named and all written here
  in bracket-class form — `NONNEGINT` (`[0-9]+`), `UNIXPATH`
  (`(?:/[A-Za-z0-9_%!$@:.,+~-]+)+`) and `URIPARAM` (the `?`-prefixed query
  string). The registry goes 42 -> 45. This is the first change to `src/` outside
  test files since the 0.2.0 baseline `f14fd2b`; no exported function signature
  changed.
- Tests: each new rule gets its sample line in the existing corpus table, plus
  two field-table rows (`/api/v1/users?page=2 1234` and
  `/var/log/app.log started`). 178 -> 180 tests; the three assertions that pin
  the rule count now expect 45.
- Docs: README gains a ten-line quick look at the top (one-line scope, install,
  minimal call, the three `moon run examples/...` commands) and hands the
  built-in rule table and the evidence narrative to `docs/acceptance.md` §8 / §9,
  where they are kept current; README keeps the three verified example output
  blocks, which `tools/check_example_output.sh` compares on every CI run.
- Docs: counts updated to measured values in this same commit — 0.2.16, 180
  tests, 45 rules — including `docs/limits.md`, `THIRD_PARTY_NOTICES.md` (41 of
  45 names exist upstream; the three new bodies are written here) and the
  acceptance tables. `moon.mod` is bumped inside the commit, not around it: the
  0.2.9 / 0.2.11 manifest defect cannot repeat.
- Process: the documentation edits above ride along with this feature commit;
  no separate evidence commit is cut, so the tag, `HEAD` and the published tree
  stay the same source.

## 0.2.15 - 2026-12-29

- Release: documentation and evidence only. No library API, example output or
  test change (178 tests, 42 built-in rules).
- Docs: CI evidence is anchored to release tags instead of a moving HEAD.
  `docs/ci-evidence.md` drops the "newest commit / latest run" wording, adds a
  runs-by-release-tag table (`v0.2.8` through `v0.2.14`) and records the 0.2.13
  (`0ef9418`, https://github.com/qqq66668/groklite/actions/runs/51785512368) and
  0.2.14 (`be3a00e`, https://github.com/qqq66668/groklite/actions/runs/52324560780)
  runs with what the logs show: `success`, 25 steps, none skipped, `moon
  0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`, 178/178 on default, `wasm-gc` and
  `js`. The
  earlier claim that CI ran `rc3` pointed at a section that only held a `rc2`
  record; those toolchain lines now come from the runs themselves.
- Docs: `docs/acceptance.md` no longer names one run as "the latest". §0, §1.1
  and §5 point at the tag-anchored table, the 0.2.14 run, and
  `git rev-parse v0.2.15^{}` instead of a sha typed into the package. §7 gains
  the 0.2.12/0.2.13/0.2.14 same-source rows, re-run on Windows (exit 0, empty
  output), and states that a version's own row cannot live in its own tagged
  commit.
- Toolchain: the verification machine moved from `moonc v0.10.20+65efd5b93`
  (below `1.0.0-rc3`) to `moonc v1.0.0-rc3+59b6157b9` with `moon`/`moonrun
  0.1.20261218` — the same versions the 0.2.13 and 0.2.14 CI runs used.
  Verification on this tree: `moon check --deny-warn`, `moon build`, `moon test`
  on default, `wasm`, `wasm-gc` and `js` (178/178 each), the three examples and
  `bash tools/verify_all.sh` all exit 0; the transcript is in
  `docs/ci-evidence.md`.
- Process: this ends the "record the green run in a new docs commit" pattern.
  A docs commit after the tag is exactly what made 0.2.2 publish a tree that
  was not `HEAD`; from here the evidence file states the query (`gh run list
  --json headSha,url,conclusion`, `git rev-parse v0.2.15^{}`) rather than a
  number the next push would invalidate.

## 0.2.14 - 2026-12-28

- Release: docs-only. Correct the stale release line in `docs/acceptance.md`
  (it still named 0.2.12 as the latest publish) and align the version references
  in README and evidence docs with 0.2.14. No library API or test change
  (178 tests, 42 rules).

## 0.2.13 - 2026-12-25

- Release: cut 0.2.13 so the published package carries the example and demo work
  that landed after 0.2.12. No library API or test change (178 tests, 42 rules).
- Examples: `examples/record_pipeline` registers `Caused by:` as a continuation
  prefix and prints each record as one JSON object (record metadata, matched
  fields, contract violations), so the multi-line stack-trace scenario produces
  storable JSON. The example carries the small JSON writer it needs; the library
  still returns field tables and does not serialize JSON. README and
  `docs/demo.md` output blocks and `tools/check_example_output.sh` follow the
  new stdout.
- Docs: `docs/acceptance.md`, `docs/ci-evidence.md`, `docs/commits-by-period.md`,
  `docs/demo.md` and `docs/provenance.md` re-synced to the current checkout
  (0.2.12, 95 commits at baseline `b5da44f`, 178 tests, 42 built-in rules, latest
  green remote CI run https://github.com/qqq66668/groklite/actions/runs/51739548416 ,
  success; the prior green run on `af80bf1` is listed in the evidence file). The
  commit table records that baseline (95 rows); later doc commits are not rows.
- Docs: the 0.2.12 package same-source check against the release commit
  `79fa6f7` exits 0 with no output; the 0.2.9 and 0.2.11 `moon.mod` manifest
  defects were reproduced and are kept as published history, tags not
  re-pointed.
- Verification on this checkout (local, Windows): `bash tools/verify_all.sh`
  and `bash tools/verify_clean.sh .` exit 0; `moon test` on default, `wasm`,
  `wasm-gc` and `js` each reports `Total tests: 178, passed: 178, failed: 0.`.
  The hygiene gate treats commit URLs and bare 40-hex SHAs as public records
  alongside Actions run ids.
- Demo: `docs/demo.gif` re-recorded on the `b5da44f` tree (0.2.12): a real PTY
  session shows the `moon.mod` version, `moon version --all`, `git rev-parse
  --short HEAD`, and all three examples. The 0.1.0 recording from `d1fc40b` is
  replaced and remains only in git history.
- Evidence: an empty-`HOME`, no-registry-cache rerun was made on the current
  docs HEAD (code baseline `b5da44f`; fresh copied toolchain, fresh `HOME`);
  `moon check --deny-warn`, `moon test` and the three examples all exit 0,
  tests 178/178. Raw transcript is in the local evidence directory
  `30_clean_home_0.2.12.txt`.
- Open items, recorded honestly rather than filled in: the registration-form
  receipt, event-group join record and Tier 2 platform binding proof are not
  in the repository.

## 0.2.12 - 2026-12-15

- No API or behaviour change. Documentation, evidence and tooling only; tracked in
  issue #1 and pull request #2.
- Fix: commit the `moon.mod` version line that 0.2.11 was published with. It had
  been changed in the working tree but never committed, so tag `v0.2.11` declared
  0.2.10 while the mooncakes package declared 0.2.11. The same defect affects
  0.2.9. `docs/acceptance.md` §7 lists the per-version comparison.
- Fix: this release publishes from the commit that carries the version line, so
  tag, `HEAD` and the mooncakes package point at one tree again. `v0.2.11` is
  left as published; its defect is recorded rather than rewritten.
- Tooling: `tools/check_worktree_matches_head.py` compares every tracked file's
  bytes with `HEAD` instead of trusting `git status`, which stayed silent while
  the manifest differed (same size, same mtime). It reported `checked=100
  differs=1` before the fix.
- Tooling: `tools/verify_clean.sh` now returns the exit status of `moon check`/
  `moon test`, not of removing the temp export. On Windows `rm -rf` of a just-used
  export fails with "Device or resource busy" and used to turn a green run red.
- Docs: every version number in `docs/acceptance.md` moved to 0.2.12, the
  duplicated 0.2.9 paragraph is gone, and §7 adds the per-version package/tag
  table.
- Docs: `docs/ci-evidence.md` records the runs executed on this release commit
  and labels the 0.2.5 empty-`HOME` transcript as the latest such run rather
  than as the current one.
- Docs: `docs/commits-by-period.md` regenerated at the 0.2.12 release commit.
- Docs: `docs/design.md` repaired (the `engine` bullet ended mid-sentence, the
  `contract` bullet had an orphaned clause, "four packages" contradicted the
  seven listed); the analysis module is now described where it lives,
  `src/compile/analysis.mbt`.
- Docs: the mooncakes link in `README.md` and `docs/provenance.md` changed to
  https://mooncakes.io/docs/qqq66668/groklite@<version> — the old
  `https://mooncakes.io/qqq66668/groklite` renders "404 Page not found".
- Docs: `README.md` gains a "Since the application" table (0.2.0 → 0.2.12,
  159 → 178 tests, 55 → 93 commits at baseline `634df8f`; the release commit
  `79fa6f7` had 91, superset) and a "History and issue tracking"
  section stating that every commit is a direct push by one author and that
  Issues/PRs were empty until issue #1.
- Docs: `docs/demo.md` marks `docs/demo.gif` as a historical 0.1.0 recording and
  makes the current command list the authoritative demo.
- Docs: the 25 sample log lines are now named as copied text in the README
  provenance sentence and in the application form's §6, matching
  `THIRD_PARTY_NOTICES.md`.
- Verification on this commit (local, Windows): `bash tools/verify_all.sh` exits 0
  and prints `version = "0.2.12"`, three targets `Total tests: 178, passed: 178,
  failed: 0.`, `builtin_rules=42`, the three examples and the CI run URL;
  `moon test --target wasm` also prints `Total tests: 178, passed: 178, failed:
  0.`. Both transcripts are in `docs/ci-evidence.md`.

## 0.2.11 - 2026-12-14

- No API or behaviour change. Documentation patch on top of 0.2.10.
- Docs: README examples show the current version; `docs/acceptance.md` no longer
  names a moving HEAD and points at the tag instead; `docs/ci-evidence.md`
  records the 0.2.10 run and labels its sections by version, not "latest".

## 0.2.10 - 2026-12-14

- No API or behaviour change. Documentation and evidence patch on top of 0.2.9.
- Docs: `docs/ci-evidence.md` records the 0.2.9 CI run and the publish state;
  `docs/acceptance.md` points at the 0.2.10 release commit and keeps the
  0.2.9/0.2.8 history.
- Keeps HEAD, tag and the mooncakes package on the same tree after the
  post-0.2.9 evidence commits.

## 0.2.9 - 2026-12-13

- No API or behaviour change. Documentation and evidence patch on top of 0.2.8.
- Docs: README records the six deliberate non-goals and links each to
  `docs/limits.md`; `docs/demo.md` states what `docs/demo.gif` does and does
  not prove and gives the re-run commands.
- Docs: THIRD_PARTY_NOTICES states the four disclosure fields (name, link,
  licence, reference scope) in one table, so the reference to
  logstash-patterns-core is checkable without reading prose.
- Tooling: `moon run tools/verify -- rules` prints every built-in rule name and
  a final `builtin_rules=` count; `tools/verify_all.sh` is the single review
  entry point and re-prints version, three-target test totals, rule count, the
  three examples and the HEAD/tag identity.
- Tooling: the hygiene gate exempts a GitHub Actions run id only inside
  `actions/runs/<id>` and `gh run view <id>`; a bare long digit run is still
  refused.
- Counts: 178 tests, 42 built-in rules.

## 0.2.8 - 2026-12-12

- No API or behaviour change. This is a test and evidence patch on top of 0.2.7.
- Tests: `src/line_ending_test.mbt` adds four line-ending cases (leading BOM,
  CRLF split on LF, lone trailing CR, BOM with CRLF). Each case compares
  `field_total` and every `field_value` with `assert_eq`, so a normalisation
  regression fails the suite instead of merely panicking. Total 174 -> 178.
- Provenance: `tools/verify_samples_upstream.sh` fetches the three Apache-2.0
  spec files at pinned commit `74a4098` and compares all 25 samples byte for
  byte; 22 lines match verbatim, `tomcat-01` matches after joining two adjacent
  literals, `tomcat-03` is the first line of a two-line literal, and `java-03`
  is reported as a declared `tabs-vs-spaces` difference. CI runs it after
  `scripts default to read-only`.
- Docs: `docs/differential.md` states where the expected values come from (the
  tsv holds only `match`/`no_match`; field tables are computed by both engines at
  run time and never written back), `docs/commits-by-period.md` is regenerated
  at `HEAD = 7cd9e90`, and `docs/provenance.md` splits identity evidence into
  commit-author metadata and platform verification, the latter recorded as not
  provided.

## 0.2.7 - 2026-12-12

- No API or behaviour change. This is a tooling and evidence patch on top of 0.2.6.
- Tooling: `tools/commits_by_period.py` is read-only by default and prints the row
  split it would write; only `--write` rewrites `docs/commits-by-period.md`, matching
  the `--write` switch already used by `tools/differential.py`.
- CI: a new step, `scripts default to read-only`, runs `python tools/differential.py`
  and `python tools/commits_by_period.py` and then `git diff --exit-code`, so a script
  that writes by default fails the build instead of dirtying the tree.
- Docs: `docs/commits-by-period.md` regenerated with `--write` at `HEAD = a5cec22`
  (73 rows: 54 prior, 19 current); the old "one/two larger than the row count"
  explanation is gone.
- Counts: 0.2.7 / 174 tests / 74 commits.

## 0.2.6 - 2026-12-12

- No API or behaviour change. This is a tooling and evidence patch on top of 0.2.5.
- Differential: `tools/differential.py` is read-only by default; only `--write`
  rewrites `docs/differential.md` and `tools/verify/differential_cases.mbt`.
  CI uses the independent offline fixture in `src/differential_fixture_test.mbt`.
- Evidence: 0.2.5 clean-HOME run (174 tests, limits 5/5) is recorded in
  `docs/acceptance.md` §2 and `docs/ci-evidence.md`; the unreproduced compiler
  error and its 3x3 stability runs are in `docs/compiler-crash.md`.
- Provenance: `docs/provenance.md` separates the ownership declaration from a
  public commit-author binding on the `qqq66668` account.
- Docs: version and counts align at 0.2.6 / 174 tests / 73 commits.

## 0.2.5 - 2026-12-12

- No API or behaviour change. This release carries the five evidence commits that
  followed 0.2.4, so the default-branch HEAD, annotated tag `v0.2.5` and the
  mooncakes archive name one source.
- Tests: 25 real log samples (25 samples / 177 field assertions) now run in
  `moon test` via `src/real_samples_*_test.mbt`; 20 differential cases run as the
  offline fixture `src/differential_fixture_test.mbt`. `moon test` is 174 tests.
- Dependencies: `requirements-differential.txt` pins `pygrok==1.0.0` for the
  Python cross-check, recorded on Python 3.13.16; CI does not need Python.
- Period: `docs/commits-by-period.md` states the natural-month baseline
  (2026-12-01 onward) and the official wording; the application form cites the
  same source.
- Docs: version and counts align at 0.2.5 / 174 tests / 72 commits.

## 0.2.4 - 2026-12-12

- No API or behaviour change.
- `docs/limits.md` no longer claims that a reversed character range (`[z-a]`) and
  an empty class (`[]`, `[^]`) are rejected at compile time. Re-measured on 0.2.4
  (`tag v0.2.4`, commit `06472cc`), those shapes, lookaround and lazy quantifiers
  all compile and then match nothing; the file now states that in a table and
  records the exact `tools/verify -- limits` output. The failure mode is unchanged
  and still safe: a refused match, never a partial field table.
- Format: `moon.mod` now ends with a newline, so `moon fmt` followed by
  `git diff --exit-code` is clean; the previous CI run stopped at this step and
  skipped every later step.
- Notices: `THIRD_PARTY_NOTICES.md` records that upstream
  `logstash-patterns-core` ships `NOTICE.TXT`, reproduces its text, and maps all
  42 built-in rule names to the pinned upstream file (38 same-name, 4 with no
  upstream counterpart). Every rule body is written here in the `docs/limits.md`
  grammar.
- Release alignment: `moon.mod`, `README.md`, `CHANGELOG.md` and the application
  form all name 0.2.4; the measured counts at that release were 168 tests and 71
  commits.
- Release evidence: the release commit is tagged `v0.2.4`, the mooncakes archive
  is checked against the tag with `tools/check_package_same_source.sh`, and the
  CI `verify` job is required to finish with no skipped step.

## 0.2.3 - 2026-12-09

- Release provenance: 0.2.2 is already published and immutable; this release
  carries the README verification fallback, the clean-export script and the
  current CI evidence, so the download and `main` remain the same source. There
  is no API change.
- Verification: `README.md` documents the clean-export path for a stale `_build`
  lock, and `tools/verify_clean.sh` runs `moon check --deny-warn` and `moon test`
  from a fresh `git archive` export.
- CI evidence: `docs/ci-evidence.md` records the successful `fad9beb` run and
  the 168/168 results for default, wasm, wasm-gc and js targets.
- Docs: `docs/acceptance.md` now points at the 0.2.3 release while keeping the
  applicant name and shared-semantics line references unchanged.

## 0.2.2 - 2026-12-08

- Release provenance: the 0.2.1 archive on mooncakes was built before the
  example and test changes that landed on `main`; 0.2.2 republishes `main` as-is
  so the download and the repository are the same source. There is no API
  change.
- Compliance: `THIRD_PARTY_NOTICES.md` records the `logstash-patterns-core`
  naming reference, its Apache-2.0 license, and the fact that no code or rule
  body was copied; the upstream project ships `NOTICE.TXT`, whose text and
  rule-name mapping are recorded there.
- Tests: named checks cover the 42-rule registry, absent optional fields, all
  five analysis findings, all eight contract violation kinds, the single shared
  width/step implementation, a value beyond 32 bits rejected instead of wrapped,
  and BOM/trailing-CR normalisation. The suite was 168 tests at that release.
- Benchmarks: every stage prints its iteration count next to the accumulated
  metric, so `ops=0` on a clean sample reads as "nothing found", not "stage did
  not run".
- CI: a job summary records the toolchain, per-target test summaries, all three
  example outputs and all seven benchmark stages, and a new step compares the
  example stdout with the fenced blocks in `README.md`.
- Docs: the README names the current release and pins `moon add` output to 0.2.2.
- Docs: `docs/acceptance.md` traces each promised capability to its source
  location, a reproducible `moon test -f` command and the observed output, and
  records a clean-HOME run from the codeload tarball. `docs/ci-evidence.md`
  records the CI runs, the same transcript, and the post-publish same-source
  comparison.

## 0.2.1 - 2026-12-07

- Examples: `nginx_to_json` now holds its fields to a contract, so the access-log
  case shows a clean line passing and an impossible status being rejected instead
  of only printing fields.
- Examples: `syslog_to_json` pushes lines through `feed` and flushes with
  `finish`, so the streaming path the README describes is the one the example
  runs. Its output is unchanged.
- Docs: the README snippets for both examples match the new output.

## 0.2.0 - 2026-12-07

- Engine: the branch ceiling is now derived from the number of source branches
  times the largest number of stops one source can produce, not from the
  top-level branch count times the line length. A nested alternation whose
  earlier branches exploded into many stops no longer drops the later branch that
  answers the line. The product uses a division guard and saturates instead of
  wrapping negative.
- Engine: `BranchOverflow` carries the kept and dropped counts, and
  `match_line_with_limits` accepts a caller branch ceiling so a truncated search
  can be retried with a larger one. `MatchError::is_incomplete` separates "the
  answer is unknown" from "the line does not match"; a truncation is never
  reported as `NoMatch`.
- Engine: `match_line` is explicitly whole-line, equivalent to an implicit
  `^...$`; `match_prefix` is the separate opt-in prefix entry point and reports
  `matched_length`.
- Grammar: `%{NAME:field?}` marks a field optional (a zero-or-one capture).
  A plain field stays required. `Fields` distinguishes an absent field (`None`)
  from a present empty capture (`Some("")`), `absent_fields` lists the fields the
  chosen path skipped, and a required field missing from a complete path rejects
  that path.
- Analysis: width and step semantics now live in one shared
  `src/compile/semantics.mbt`; `analyze` and the engine both call it, so
  `structure_steps` counts the same per-visit cost the engine spends.
  `analyze_for` resolves an unbounded maximum against a concrete input length and
  subtracts the suffix a sequence must still consume from a field bound.
- Compile: `compile_strict` / `compile_builtin_strict` turn any analysis finding
  into a `StaticIssues` error; the default `compile` stays lenient.
- Docs: `docs/limits.md` states that analysis is a necessary but not sufficient
  condition and documents optional fields, anchoring and the retryable branch
  overflow.
- Tests: regression reproductions for all three defects, plus a deterministic
  differential property test over generated patterns and inputs.

## 0.1.11 - 2026-11-30

- Engine: the branch ceiling no longer wraps. It multiplies the line length by the
  number of branches, and the product can exceed the 32-bit range; a wrapped
  negative ceiling would truncate every branch and leave the search with nothing.
  The product is checked with a division first and saturates instead.

## 0.1.10 - 2026-11-30

- Engine: an alternation of nullable branches no longer loses the branch that could
  answer the line. The branch ceiling counted the stops of one repetition, but an
  alternation collects the stops of every branch, so the tail branches were
  dropped and a pattern that matched reported that it could not decide. The
  ceiling now scales with the number of branches that feed the set.
- Docs: the analysis findings are five, not four; the greedy-prefix finding is
  listed with the others.

## 0.1.9 - 2026-11-30

- Docs: the install section now names the way to check whether the pinned version
  is behind. `moon update` clones the registry index, so a machine that cannot
  reach that git repository keeps an index that is exactly then most likely to
  be stale; `MOON_REGISTRY_API=1 moon update` queries the registry over its API
  and reports `(update available)` instead.

## 0.1.8 - 2026-11-30

- Docs: the install section now says how to check which version an install landed
  on. `moon add` refreshes the registry index first, but when the refresh cannot
  reach the registry it keeps going and pins the newest version it has cached, so
  the install succeeds either way. The version is written into `moon.mod`, and
  that one line is what tells the two apart.

## 0.1.7 - 2026-11-30

- Engine: the branch ceiling that keeps a backtracking search bounded now scales
  with the line length instead of a fixed 64, and truncation is reported as its own
  `BranchOverflow` error. Previously any pattern with a greedy prefix and a
  following literal failed on a line of 64 characters or more, and the failure was
  reported as a step-budget exhaustion that raising the budget could not fix.
- Engine: `field_name` and `value_at` return the empty string for an index outside
  the field table instead of aborting the host process.
- Registry: the new `SYSLOGPROG` rule reads the `prog[pid]:` prefix a real RFC 3164
  line carries, and `SYSLOGBASE` uses it. The built-in set is 42 rules.
- Engine: `match_first` keeps the deepest failure across the programs it tried, so a
  caller that matched none of them still learns where the closest one stopped.
- Contract: an integer field equal to the signed 32-bit minimum (-2147483648) is
  read as that value. The magnitude was accumulated against the positive maximum,
  so the one legal negative value below -2147483647 was reported as too large.
- Accessors: `Analysis::issue_at`, `Analysis::field_bound`, `Program::field_at` and
  `Pattern::segment_at` report an out-of-range index instead of aborting the host,
  matching `field_name` and `value_at`.
- Contract: `optional` marks a field that some patterns do not produce. One
  contract is often shared by several patterns of a stream, and the narrower ones
  leave fields out; such a field is skipped when the pattern omits it and checked
  normally when it is there.
- Contract: a check that names a field the pattern does not produce is reported as
  `UnknownField`, whichever check mentions it. The field table holds exactly the
  fields the pattern declares, so such a name is a mistake in the contract. Only
  `require` and the cross-field comparison reported it before; a length bound, a
  range, an enumeration or an integer check passed such a line silently.
- Contract: `Missing` is gone. A field the pattern does not produce is one fact
  and now has one message, whether a bound, `require` or a comparison named it.
- Benchmarks: an unknown stage name is refused with a non-zero exit. It used to
  fall into the `all` branch and print six stages of numbers, so a timer that asked
  for a misspelled stage recorded a figure belonging to no single stage.
- Grammar: a repetition count that does not fit a 32-bit integer is rejected.
  `a{2147483648}` used to wrap to a negative minimum, which the engine reads as
  "any count at all", so the pattern matched lines it should not.
- Contract: a cross-field comparison that names a field the pattern does not
  declare is reported. It used to return no violation at all, so a typo in a
  contract name validated every line silently.
- Engine: a step limit of zero or less is reported as `BadLimit` instead of an
  exhausted budget, which used to send the caller to raise a number that was
  already invalid.
- Analysis: `has_slot` distinguishes a slot outside the field table from a slot
  with no upper bound, which `field_bound` reported as the same `None`.
- Grammar: a character range written backwards (`[z-a]`) is rejected. The engine
  compares code points, so such a range could never match and the pattern silently
  failed on every line.
- Grammar: an empty character class (`[]` or `[^]`) is rejected. The first matches
  nothing and the second matches everything, both without saying so.
- Grammar: `\t`, `\n`, `\r` and `\0` name the characters they spell. They used to
  be the letters t, n, r and 0, so a pattern for a tab separated line matched the
  wrong text and reported success.
- Analysis: a negated class that excludes at least one character no longer counts
  as "can consume anything". A following literal made of an excluded character
  stops the repetition at once, so `%{QUOTEDSTRING}` and `%{QS}` are not flagged.
- Analysis: a new finding names a greedy, unbounded repetition that is followed by
  a literal. That is the shape whose every stop the engine must try before the tail
  can match, and the one that used to fail on a long line as if it had not matched.
- README: the capability list said 16 built-in rules while the rule table said 42;
  both now name the shipped count.
- Release: the repository hygiene gate now refuses a file outside the published set.
  A release script once sat in the repository and was published with the library;
  the gate names the files the package may carry so that cannot happen again.

## 0.1.6 - 2026-11-29


- Grammar: `%%` now emits one literal percent sign, so `%%{WORD}` matches the text
  `%{WORD}` instead of expanding a reference. A lone `%` stays literal as before.
- Registry: the `CJK` rule matches runs of CJK ideographs (U+3400-U+4DBF,
  U+4E00-U+9FFF), taking the built-in set to 41 rules. `WORD` remains ASCII by
  definition, as in grok.
- Engine: the default step budget rises from 200000 to 1000000, so a single line
  up to about 1 MB is matched without an explicit limit.
- Documentation: `docs/limits.md` gains an Escaping section and a Migrating
  section covering grok `:type` hints and non-ASCII text.

- Parser: an empty pattern and a repeated field name are now refused by `parse`,
  so `parse` and `compile` reach the same verdict instead of disagreeing.
- Documentation: `docs/limits.md` states the default step budget (200000 steps,
  roughly 200 KB of input per line) and explains that a grok type hint such as
  `%{NUMBER:n:int}` is outside the grammar and should be dropped when migrating.

Nothing yet.

## 0.1.5 - 2026-11-18

- Registry: 24 rules added, taking the built-in set from 16 to 40. Free text
  (`DATA`, `GREEDYDATA`), quoted fields (`QS`, `QUOTEDSTRING`), numbers
  (`POSINT`, `BASE10NUM`, `FLOAT`, `BASE16NUM`), addresses (`IPV4`, `IPV6`,
  `HOSTNAME`, `HOSTPORT`, `SYSLOGHOST`), timestamps (`TIMESTAMP_ISO8601`, `YEAR`,
  `DAY`, `MONTHNUM`, `HTTPDATE`, `TZ`) and identifiers (`URIPATH`, `LOGLEVEL`,
  `UUID`, `MAC`, `EMAILADDRESS`).
- Tests: one corpus row per new rule, asserting the rule matches its own sample.
- Documentation: `docs/limits.md` states that the set is curated and carries no
  equivalence promise with the upstream pattern collection; `README.md` lists the
  rules by family.

- Benchmarks: a stage harness that runs one stage per process, with a `noop`
  baseline so an external timer can be read net of startup. `docs/limits.md`
  records how it runs and why it still publishes no throughput figure.

## 0.1.4 - 2026-11-17

- Matching: a leading byte-order mark and one trailing carriage return are removed
  before a line is matched, so Windows input and the first line of a file no longer
  fail for a reason that is invisible in the pattern.
- Record assembly: the same cleaning is applied per line, so a carriage return only
  line closes the open record instead of splitting it.
- Tests: four regressions pin the behaviour, two for matching and two for assembly.

## 0.1.3 - 2026-11-17

- Record assembly: a push-based stream assembler, with the batch entry point
  reimplemented on top of it so the two cannot drift.
- Contracts: a value that does not fit a signed 32-bit integer is reported as such
  instead of wrapping, because a wrapped value could satisfy a range check.
- Analysis: the step accessor is renamed `structure_steps` and documented as a tree
  count rather than a match budget, after a probe showed the engine can exceed it.
- Documentation: decision 0004 records why the depth of the project sits after the
  match rather than inside it.

## 0.1.2 - 2026-11-14

- Build: `moon fmt` is applied across the module and a formatting gate in CI and in
- Continuous integration: a target matrix runs the suite again on wasm-gc and js, so
- Documentation: `docs/limits.md` no longer promises a future throughput number and
- Documentation: `README.md` gained an install and usage section for
- Release: the published package carries the install section, the target matrix and
  the edited limits file, so the package and the repository no longer disagree.
## 0.1.1 - 2026-11-14

- Documentation: `README.md` now states the shipped capability set instead of the
  first milestone, records provenance against logstash-patterns-core (Apache-2.0)
  and lists the commands that verify the claims.
- Documentation: `CHANGELOG.md` gained a versioned section for the first release.

## 0.1.0 - 2026-11-13

- Published to mooncakes.io as `qqq66668/groklite@0.1.0`.
- Repository baseline: licence, line-ending policy, editor policy, decision log and
  the hygiene gate.
- Pattern syntax layer: parse pattern text into literal and reference segments.
- Pattern registry: curated built-in subset with recursive expansion, cycle, depth
  and nested-field errors.
- Rule grammar: bracket classes, shorthand escapes, groups, alternation, anchors and
  bounded repetition lowered into a node tree with positioned errors.
- Compilation: pattern segments lowered into a capture-numbered program plus a
  field table, with duplicate-field, unknown-rule and empty-pattern errors.
- Matching: one line executed against a compiled program into a field table, with a
  whole-line rule, a bounded step budget and named field lookups.
- Corpus: a black-box test package driving the facade from a table of input lines and
  expected field maps, plus one runnable example that continuous integration executes.
- Registry: the syslog family (month, month day, time, timestamp, program and a
  composite base rule) joins the curated subset, with corpus rows for the RFC 3164 prefix.
- Matching: `match_first` tries compiled programs in order and reports the first whole
  line match, with a per-program step budget and one failure for the whole list.
- Example: `examples/syslog_to_json` parses a syslog line with the first matching
  pattern, and continuous integration runs both examples.