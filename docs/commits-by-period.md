# Commits by contest period

- Generated at `HEAD = 58073af` by `python tools/commits_by_period.py`.
- Period baseline: 2026-12-01 through 2026-12-31 (natural-month baseline).
  Official page wording: "十二月赛"; second quarter "2026-11 至 2027-01";
  registration and acceptance dates "以官方通知为准".
  https://moonbitlang.github.io/Hackathon2026/
- This table does not claim 2026-12-31 is the official cutoff; it applies
  the natural-month baseline above.
- Rows in this table: 113; prior accumulation: 54; current period: 59.

| # | commit | date | layer | subject |
|---:|---|---|---|---|
| 1 | `6b46653` | 2026-11-13 | 此前积累 | parser: split pattern text into literal and reference segments |
| 2 | `bb1bc36` | 2026-11-13 | 此前积累 | registry: expand nested references with cycle and depth guards |
| 3 | `c795c35` | 2026-11-13 | 此前积累 | grammar: read rule bodies into a node tree with positioned errors |
| 4 | `5f3e2d6` | 2026-11-13 | 此前积累 | compile: lower pattern segments into a capture-numbered program |
| 5 | `faaefb8` | 2026-11-13 | 此前积累 | engine: match one line into a field table with a step budget |
| 6 | `450996b` | 2026-11-13 | 此前积累 | test: drive the facade from a corpus table and run the example in CI |
| 7 | `891db02` | 2026-11-13 | 此前积累 | registry: add the syslog family to the curated subset |
| 8 | `edc0053` | 2026-11-13 | 此前积累 | engine: try several patterns in order and report the first match |
| 9 | `49e356d` | 2026-11-13 | 此前积累 | example: add a syslog sample and run both examples in CI |
| 10 | `d1fc40b` | 2026-11-13 | 此前积累 | docs: record the real example output as a demo recording |
| 11 | `529e51e` | 2026-11-14 | 此前积累 | docs: record provenance, the published version and the verification steps |
| 12 | `7e11bfe` | 2026-11-14 | 此前积累 | docs: state the shipped capability set and cut 0.1.1 |
| 13 | `44c8db9` | 2026-11-14 | 此前积累 | docs: show how to install the package and use it from another module |
| 14 | `444f73b` | 2026-11-14 | 此前积累 | ci: run the suite again on each release target |
| 15 | `64ec558` | 2026-11-14 | 此前积累 | docs: state the cost shape instead of a promised measurement |
| 16 | `d1e935f` | 2026-11-14 | 此前积累 | ci: run the suite on wasm-gc and js inside the verify job |
| 17 | `99a8be4` | 2026-11-14 | 此前积累 | style: format every source file and gate formatting in CI |
| 18 | `8c56688` | 2026-11-14 | 此前积累 | test: stress the matcher with generated input and document the contribution path |
| 19 | `f4d33e9` | 2026-11-14 | 此前积累 | release: cut 0.1.2 with the install section, target matrix and edited limits |
| 20 | `fce9e5d` | 2026-11-17 | 此前积累 | analysis: report static bounds and pattern defects at compile time |
| 21 | `a31a59b` | 2026-11-17 | 此前积累 | contract: validate field semantics after a match |
| 22 | `47d863a` | 2026-11-17 | 此前积累 | record: assemble physical lines into logical log records |
| 23 | `a0367cb` | 2026-11-17 | 此前积累 | docs: document the record, analysis and contract stages and run the pipeline example |
| 24 | `dede4ec` | 2026-11-17 | 此前积累 | release: cut 0.1.3 with streaming assembly, overflow rejection and a renamed step accessor |
| 25 | `715b1b2` | 2026-11-17 | 此前积累 | engine: report where a failed match stopped and what it was trying |
| 26 | `db1059d` | 2026-11-17 | 此前积累 | matching: normalise the byte-order mark and trailing carriage return |
| 27 | `44888bf` | 2026-11-18 | 此前积累 | registry: widen the built-in set to forty rules and document its scope |
| 28 | `602743a` | 2026-11-18 | 此前积累 | test: keep the uuid fixture free of long digit runs |
| 29 | `7437c58` | 2026-11-18 | 此前积累 | benchmarks: add a stage harness and document how it is read |
| 30 | `ab07291` | 2026-11-18 | 此前积累 | chore: drop a scratch script committed by mistake |
| 31 | `b0bc95f` | 2026-11-18 | 此前积累 | chore: remove leftover scratch scripts from the tree |
| 32 | `e5e58e4` | 2026-11-20 | 此前积累 | ci: run the benchmark harness |
| 33 | `bbeb199` | 2026-11-20 | 此前积累 | test: cover the remaining public entry points and four bad inputs |
| 34 | `136e467` | 2026-11-25 | 此前积累 | docs: state that this is a library, not a CLI |
| 35 | `ca7aed5` | 2026-11-29 | 此前积累 | parser: refuse empty patterns and repeated fields at parse time |
| 36 | `23fe80b` | 2026-11-29 | 此前积累 | grammar: percent escape, CJK rule, larger default budget |
| 37 | `0108c06` | 2026-11-29 | 此前积累 | release: cut 0.1.6 with percent escape, CJK rule and a larger budget |
| 38 | `4a6a0ee` | 2026-11-29 | 此前积累 | chore: drop the release script committed by mistake |
| 39 | `d7387b2` | 2026-11-30 | 此前积累 | engine: fix long-line matches, tolerate real syslog prefixes, and stop aborting on a bad index |
| 40 | `46f08a5` | 2026-11-30 | 此前积累 | contract: read the signed 32-bit minimum, and report bad accessor indices instead of aborting |
| 41 | `a23cc1d` | 2026-11-30 | 此前积累 | analysis: name a greedy prefix that is followed by a literal |
| 42 | `a01314c` | 2026-11-30 | 此前积累 | grammar: reject a repetition count that overflows, and stop flagging negated classes |
| 43 | `b1e347b` | 2026-11-30 | 此前积累 | test: build the over-limit repetition counts instead of spelling them out |
| 44 | `ebc6c5c` | 2026-11-30 | 此前积累 | grammar: reject malformed character sets and read control escapes |
| 45 | `5417ed3` | 2026-11-30 | 此前积累 | contract: report a cross-field comparison that names an absent field |
| 46 | `8c812a1` | 2026-11-30 | 此前积累 | benchmarks: refuse an unknown stage instead of running all of them |
| 47 | `28297a2` | 2026-11-30 | 此前积累 | contract: report a check that names a field the pattern does not declare |
| 48 | `dde1b0b` | 2026-11-30 | 此前积累 | contract: let a shared contract name the fields one pattern leaves out |
| 49 | `78b9c16` | 2026-11-30 | 此前积累 | release: cut 0.1.7, and refuse to publish a file that is not the library |
| 50 | `ea95982` | 2026-11-30 | 此前积累 | docs: say how to check which version an install landed on |
| 51 | `bed97cc` | 2026-11-30 | 此前积累 | release: cut 0.1.8 with the install note |
| 52 | `4c02fe1` | 2026-11-30 | 此前积累 | docs: name the way to check whether the pinned version is behind |
| 53 | `05c97e2` | 2026-11-30 | 此前积累 | engine: keep every branch of an alternation, not only the first ones |
| 54 | `c8dbda0` | 2026-11-30 | 此前积累 | engine: keep the branch ceiling from wrapping negative |
| 55 | `f14fd2b` | 2026-12-07 | 本期新增 | engine: stop losing branches, stop accepting incomplete lines, and make analysis agree with the engine |
| 56 | `bb67a7c` | 2026-12-07 | 本期新增 | examples: show the contract and the streaming path the README describes |
| 57 | `4811e50` | 2026-12-08 | 本期新增 | tests: name the acceptance checks and let CI publish its own evidence |
| 58 | `e5636ed` | 2026-12-08 | 本期新增 | docs: add the acceptance evidence chain and the clean-environment run |
| 59 | `ff035df` | 2026-12-08 | 本期新增 | docs(acceptance): correct test globs, toolchain provenance, and commit count |
| 60 | `9a17de7` | 2026-12-08 | 本期新增 | release: align 0.2.2 package with main, add notices and acceptance checks |
| 61 | `fad9beb` | 2026-12-08 | 本期新增 | release: align 0.2.2 package with main and complete acceptance evidence |
| 62 | `8b54e06` | 2026-12-09 | 本期新增 | release: 0.2.3 with clean verification path and current CI evidence |
| 63 | `f653ad9` | 2026-12-10 | 本期新增 | docs: replace the compile-time rejection claim with the measured table; cut 0.2.4 |
| 64 | `1ca4048` | 2026-12-12 | 本期新增 | fix(format): terminate moon.mod with a newline |
| 65 | `7b5fbdb` | 2026-12-12 | 本期新增 | docs(notices): record the upstream NOTICE and per-rule name provenance |
| 66 | `06472cc` | 2026-12-12 | 本期新增 | docs(release): align 0.2.4 version and measured counts |
| 67 | `465a07f` | 2026-12-12 | 本期新增 | test(evidence): assert 25 real log lines field by field |
| 68 | `f2f9ebf` | 2026-12-12 | 本期新增 | test(diff): compare 20 cases with pygrok and record the result |
| 69 | `4883cfb` | 2026-12-12 | 本期新增 | docs(review): align versions, measurements, period, and provenance |
| 70 | `7de65d0` | 2026-12-12 | 本期新增 | docs(evidence): point CI section at the release commit and current main |
| 71 | `bbe4849` | 2026-12-12 | 本期新增 | fix(evidence): use the verbatim RFC 5424 sample line |
| 72 | `d6823f1` | 2026-12-12 | 本期新增 | release: 0.2.5 evidence gate for real samples and differential cases |
| 73 | `a5cec22` | 2026-12-12 | 本期新增 | release: 0.2.6 read-only differential and clean evidence |
| 74 | `7cd9e90` | 2026-12-12 | 本期新增 | release: 0.2.7 read-only commits-by-period script |
| 75 | `0cdae4c` | 2026-12-12 | 本期新增 | test: cover line endings and verify sample provenance |
| 76 | `10014b0` | 2026-12-13 | 本期新增 | release: 0.2.9 documentation and evidence entry point |
| 77 | `3439d14` | 2026-12-13 | 本期新增 | docs: regenerate the commits-by-period table at 0.2.9 |
| 78 | `4cdc3dc` | 2026-12-13 | 本期新增 | docs: state the commit count the 0.2.9 release carries |
| 79 | `70ea4af` | 2026-12-13 | 本期新增 | docs: regenerate the commits table and stop hardcoding the commit count |
| 80 | `94113ed` | 2026-12-13 | 本期新增 | docs: record the 0.2.9 CI run and publish state |
| 81 | `eb4693f` | 2026-12-14 | 本期新增 | release: 0.2.10 documentation and evidence sync |
| 82 | `13e1920` | 2026-12-14 | 本期新增 | docs: regenerate the commits table for 0.2.10 |
| 83 | `b27a5f4` | 2026-12-14 | 本期新增 | release: 0.2.11 align examples and CI evidence headings |
| 84 | `cbb471a` | 2026-12-14 | 本期新增 | docs: regenerate the commits table for 0.2.11 |
| 85 | `17b856d` | 2026-12-15 | 本期新增 | docs: sync every version number to 0.2.11 and commit the published manifest |
| 86 | `c361d09` | 2026-12-15 | 本期新增 | docs: take the per-version publish times from the mooncakes manifest payload |
| 87 | `c005ad9` | 2026-12-15 | 本期新增 | docs: stop pinning the post-release commit count to a single number |
| 88 | `fc2d3b3` | 2026-12-15 | 本期新增 | Merge pull request #2 from qqq66668/docs/0.2.11-evidence |
| 89 | `61fb6bd` | 2026-12-15 | 本期新增 | release: 0.2.12 publish from the commit that carries the version line |
| 90 | `22caa85` | 2026-12-15 | 本期新增 | release: 0.2.12 commit the moon.mod version line (same-length edit bypassed the stat cache) |
| 91 | `79fa6f7` | 2026-12-15 | 本期新增 | docs: carry the 0.2.12 version into the crash note, demo note and provenance link |
| 92 | `e031952` | 2026-12-15 | 本期新增 | docs: record the 0.2.12 release evidence (CI run, same-source check, commit table) |
| 93 | `634df8f` | 2026-12-17 | 本期新增 | docs: re-sync evidence baseline to current checkout and re-run gates |
| 94 | `a063125` | 2026-12-17 | 本期新增 | docs: fix baseline sha, transcript placeholder and demo version facts |
| 95 | `b5da44f` | 2026-12-25 | 本期新增 | feat: record_pipeline emits JSON records and joins Caused by continuation |
| 96 | `149c1a7` | 2026-12-25 | 本期新增 | docs: re-record demo GIF on the 0.2.12 b5da44f tree and sync README demo |
| 97 | `6079ef8` | 2026-12-25 | 本期新增 | docs: record clean-HOME rerun, refresh evidence baseline and Tier 2 recheck |
| 98 | `98f6fa7` | 2026-12-25 | 本期新增 | docs: record 0.2.12 empty-HOME rerun and clarify post-baseline commit rows |
| 99 | `51954ed` | 2026-12-25 | 本期新增 | docs: record green CI run 51733989521 and current toolchain on 98f6fa7 |
| 100 | `7e0b91e` | 2026-12-25 | 本期新增 | docs: record HEAD green CI run on 51954ed |
| 101 | `51e1cff` | 2026-12-25 | 本期新增 | docs: record HEAD green CI run on 7e0b91e |
| 102 | `f137d83` | 2026-12-25 | 本期新增 | docs: sync CI evidence to green run 51735495967 on 51e1cff |
| 103 | `2035db5` | 2026-12-25 | 本期新增 | docs: record green run 51737029546 on f137d83 and exempt commit SHAs |
| 104 | `15d33ad` | 2026-12-25 | 本期新增 | docs: record green run 51737782358 on 2035db5 |
| 105 | `0e5bf72` | 2026-12-25 | 本期新增 | docs: record green run 51738233311 on 15d33ad |
| 106 | `af80bf1` | 2026-12-25 | 本期新增 | docs: record green run 51738674654 on 0e5bf72 |
| 107 | `a9f31fb` | 2026-12-25 | 本期新增 | docs: record green run 51739115445 on af80bf1 |
| 108 | `b00c439` | 2026-12-25 | 本期新增 | docs: record green run 51739548416 on a9f31fb |
| 109 | `0ef9418` | 2026-12-25 | 本期新增 | release: 0.2.13 package the post-0.2.12 example and demo work |
| 110 | `be3a00e` | 2026-12-28 | 本期新增 | release: 0.2.14 fix stale release line in acceptance docs |
| 111 | `6990f3a` | 2026-12-29 | 本期新增 | docs: anchor CI evidence to releases and record 0.2.15 toolchain |
| 112 | `70f7a67` | 2026-12-30 | 本期新增 | feat: add NONNEGINT, UNIXPATH and URIPARAM to the built-in registry |
| 113 | `58073af` | 2026-12-30 | 本期新增 | test: cover every built-in rule in the corpus sample table |
