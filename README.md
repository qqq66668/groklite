# groklite

> Current release: 0.2.13 · 178 tests — https://mooncakes.io/docs/qqq66668/groklite@0.2.13
>
> Commit history: `docs/commits-by-period.md`, regenerated at each release.
>
> Provenance: GitHub owner/applicant mapping and AI-assistance scope are in `docs/provenance.md`.

> 中文一句话：把非结构化日志行按 grok 风格模式拆成命名字段，纯计算、无 IO、多目标可用。

A log line arrives as text and is wanted as strings keyed by name. Somewhere between
the process that prints it and the store that indexes it, somebody decides which part
of the line is the status code. That decision usually ends up inside a regular
expression the next person cannot read, cannot test, and cannot extend without
breaking three other services.

groklite keeps the decision in one place. A pattern names what to extract:

```
%{IP:client} %{WORD:method} %{NUMBER:status}
```

a registry gives each name a rule, and one call turns a line into fields. Patterns are
data, so adding a format is a table entry with a corpus line behind it, not a new
regular expression in a new service.

## Since the application

The application form quotes 0.2.0, 159 tests and 55 commits. Those were the numbers at
submission; the repository has moved on without changing the API:

| | At application (0.2.0) | Now (0.2.13) | What changed |
|---|---|---|---|
| Version | 0.2.0 | 0.2.13 | thirteen forward-compatible releases, no API change |
| Tests | 159 | 178 | 159 → 168 by 0.2.4, then 168 → 178: 25 real samples / 177 field assertions plus 20 differential cases (0.2.5), 4 line-ending cases (0.2.8) |
| Commits | 55 | 95 | +40, each tied to a code, evidence or release change (95 at table baseline `b5da44f`; the docs/GIF commits after that baseline are not rows) |
| Built-in rules | 42 | 42 | unchanged |
| Capability | four layers, 3 examples, 7 benchmark stages | the same, plus line-ending cases, upstream sample verification and a differential gate | superset: nothing removed |

The commit count is the one at the table baseline `b5da44f` (95); the 0.2.12
release commit `79fa6f7` had 91, and `docs/commits-by-period.md` lists every
commit up to that baseline. Documentation commits made after it are not rows.

Both counts are machine output — `git rev-list --count b5da44f` and `moon test` —
and `bash tools/verify_all.sh` prints the test total together with the current
version, rule count and example output. `docs/acceptance.md` §0 has the
item-by-item table, including the two releases whose `moon.mod` bump was published
without being committed (§7 there).

## Demo

One recording, captured from a real terminal session on the `b5da44f` checkout
(0.2.12):

![Three examples in one run](docs/demo.gif)

The session shows the version and toolchain, the `git` HEAD, then all three
examples: an access-log line with a contract violation, a syslog line from the
syslog family, and the record-pipeline JSON output. Nothing in the recording is
typed by hand.

The recording was made on commit `b5da44f` (2026-12-25, 0.2.12); what certifies
the current tree is `tools/check_example_output.sh`, which compares all three
examples against the output blocks in this file on every CI run. `docs/demo.md`
records the recording's commit, the commands to reproduce it live, and the
current output.

## Install

```
moon add qqq66668/groklite
```

Check the version the install landed on:

```
grep groklite moon.mod        #   "qqq66668/groklite@0.2.13",
```

`moon add` records an exact version, and it refreshes the registry index first.
When that refresh cannot reach the registry -- an offline machine, or a proxy
that blocks the index -- it keeps going and pins the newest version it has
cached instead. The install still succeeds, so the line above is the only place
that tells the two apart.

To find out whether the pinned version is behind, ask the registry directly:

```
MOON_REGISTRY_API=1 moon update
qqq66668/groklite@0.2.13: latest 0.2.13
```

This mode queries the registry over its API instead of cloning the index, so it
works where a plain `moon update` cannot: the index is a git repository, and a
machine that cannot reach it -- an offline one, or one whose proxy blocks the
clone -- keeps an index that is exactly then most likely to be stale. The API
mode marks an outdated pin with `(update available)`.

A plain `moon update` clones the index and therefore refreshes the local copy
as well, which is what `moon add --upgrade` reads. When the clone works, that is
the shorter path:

```
moon update
moon add --upgrade qqq66668/groklite
```

The module has one package with public exports, `qqq66668/groklite/src`. A consumer
declares it in `moon.pkg`:

```
import {
  "qqq66668/groklite/src" @groklite,
}
```

This is a library, not a command-line tool. There is no binary and no `--help`: the
entry points are the exported functions in `qqq66668/groklite/src`, and the three
examples under `examples/` are the runnable demonstrations.

One call compiles a pattern against the curated rules; one call matches a line:

```moonbit
fn main {
  let pattern = "%{IP:client} %{WORD:method} %{STATUS:status}"
  match @groklite.compile_builtin(pattern) {
    Err(error) => println(@groklite.describe_compile_error(error))
    Ok(program) => {
      match @groklite.match_line(program, "10.0.0.7 GET 404") {
        Err(error) => println(@groklite.describe_match_error(error))
        Ok(fields) => {
          match @groklite.field_value(fields, "status") {
            Some(value) => println(value)
            None => println("no status field")
          }
        }
      }
    }
  }
}
```

It prints `404`. Those are the same three calls `examples/nginx_to_json` opens
with -- it then holds the fields to a contract -- and continuous integration runs
that example, so the shape of the call stays honest.

## Shape

Seven packages with one direction of dependency:

- `src/syntax` turns pattern text into ordered segments and reports offsets.
- `src/registry` maps a pattern name to a rule.
- `src/compile` expands references and lowers them into a matcher program.
- `src/engine` executes that program over one line.

`src` is the only package with public exports. `docs/design.md` states the invariants
and `docs/limits.md` states what the library refuses to do.

## What works today

Nine capabilities, each covered by tests and exercised by the examples:

1. `parse` turns pattern text into literal and reference segments, and reports a
   malformed pattern with an offset and a caret line. A trailing `?` on a field
   name marks that field optional; `%{NAME:field}` stays required.
2. `builtin` ships 42 curated rules: the access-log core, the syslog prefix, and
   the common field shapes.
3. `parse_rule` reads a rule body into a node tree: bracket classes, shorthand
   escapes, groups, alternation, anchors and bounded repetition.
4. `compile` lowers segments into a program with numbered capture slots and a field
   table, refusing a duplicate field, an unknown rule and a malformed body at
   compile time. `compile_strict` additionally refuses any construct the static
   analysis flags.
5. `match_line` runs a program over one line and returns a field table. Matching is
   whole-line by default, equivalent to an implicit `^...$`: a partial match is a
   failure, not a best-effort result. `match_prefix` is the separate opt-in prefix
   entry point. Every pass is bounded by a step budget, and running out is reported
   rather than hidden.
6. `match_first` tries compiled programs in order and reports the first whole-line
   match, so a stream that mixes formats needs one pass instead of one branch per
   format.
7. A match table separates an absent optional field (`None`) from a present empty
   capture (`Some("")`); `absent_fields` lists what the chosen path skipped.
8. `analyze` and `analyze_for` report width, step and per-field bounds, sharing one
   instruction semantics with the engine. The result is a necessary condition, not
   a guarantee that a line matches; `docs/limits.md` states the boundary.
9. A truncated search is reported as `BranchOverflow` with kept and dropped counts,
   never as a miss; `match_line_with_limits` can raise the branch ceiling and retry.

178 tests cover those paths: unit tests beside each package, a corpus table that
drives the public facade, a deterministic differential property test, four C16
line-ending cases, and the three examples continuous integration executes.

## Run the example

```
moon run examples/nginx_to_json
```

It parses one access-log line into four fields, then holds them to a contract. The
first line passes; the second carries a status no server sends, and the contract
rejects it before it can reach a warehouse:

```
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

The same example runs in continuous integration, so this snippet is verified output, not
a claim. `src/corpus_test.mbt` is the black-box test file: it drives the public facade from a corpus
table of input line plus expected field map.

A stream normally mixes formats, so `match_first` takes compiled programs in order and
returns the first that matches the whole line, or one failure for the whole list. A step
budget failure stops the search instead of being read as a miss.
## A second format

A stream rarely carries one format. `examples/syslog_to_json` pushes lines through
`feed`, flushes the last record with `finish`, and tries two compiled patterns in
order, printing the fields of the first one that matches the whole record:

```
moon run examples/syslog_to_json
```

```
pattern=0
ts=Jan  5 14:22:01
host=web-01
prog=sshd
msg=panic
```

Both examples run in continuous integration.

## The whole pipeline in one run

`examples/record_pipeline` walks the four stages on one input: assemble, analyse,
match, validate. Indented stack frames and the `Caused by:` prefix join into the
record they follow, and each record is printed as one JSON object ready to feed a
store: the static bounds, the matched fields, and the contract violations an
out-of-range `ms` produces:

```
moon run examples/record_pipeline
```

```
{"bounds":{"min":5,"max":null,"issues":0}}
{"record":1,"lines":3,"first":1,"match":"failed"}
{"record":2,"lines":1,"first":5,"fields":{"level":"WARN","event":"slow_query","ms":"1500"},"violations":["field ms is out of range 0..1000: 1500"]}
```

Continuous integration runs this example too, and `tools/check_example_output.sh`
compares all three printed blocks above with the programs' actual stdout.

## Provenance

The pattern syntax follows grok, the form Logstash popularised: a rule name in braces,
optionally followed by the field it should fill. Several rule names in the built-in
registry (`WORD`, `NUMBER`, `INT`, `SPACE`, `NOTSPACE`, `HOST`, `IP`, `IPORHOST`,
`USER`, `MONTH`, `MONTHDAY`, `TIME`, `SYSLOGTIMESTAMP`, `PROG`, `SYSLOGBASE`) come from
the vocabulary of logstash-patterns-core
(https://github.com/logstash-plugins/logstash-patterns-core, Apache-2.0). Names such as
`STATUS` are written for this project.

No code and no pattern body is copied from that collection. Every rule here is written
in this repository, restricted to the grammar in `docs/limits.md`, and exercised by a row
in `src/corpus_test.mbt`. What is shared is the vocabulary, not the implementation; where
this library refuses a construct that collection relies on, `docs/limits.md` records the
refusal. One thing *is* copied verbatim: the 25 test log lines in
`docs/fixtures/real_logs.md` come from that project's Apache-2.0 specification files
(`spec/patterns/{httpd,syslog,java}_spec.rb`), used as test input only. The attribution
table (and the upstream NOTICE text) is in `THIRD_PARTY_NOTICES.md`.

### What comes from upstream, and what does not

Two different things are involved, and they carry different obligations.

| | Rule vocabulary | Real-log samples |
|---|---|---|
| Upstream name | logstash-patterns-core | logstash-patterns-core |
| Link | https://github.com/logstash-plugins/logstash-patterns-core | same repository |
| Licence | Apache-2.0 | Apache-2.0 |
| Pinned reference | `patterns/legacy/grok-patterns` at commit `3b0ea51` | `spec/patterns/{httpd,syslog,java}_spec.rb` at commit `74a4098` |
| Reference scope | **Names only.** 38 of the 42 built-in names exist upstream; 4 are new. No rule body, test or document is copied. | **Sample text is copied verbatim** into `docs/fixtures/real_logs.md` as test input: 25 samples, 177 field assertions. No implementation is copied. |
| Obligation met | Attribution table in `THIRD_PARTY_NOTICES.md`; upstream `NOTICE.TXT` reproduced there | Same file records the samples, their source lines and the licence |

The rule bodies in `src/registry/builtin.mbt` are written here in bracket-class form
(`[0-9]` rather than `\d`), which is also why they read differently from the upstream
file. The samples are input data, not implementation: they are evidence that the engine
handles real lines, and they are copied rather than paraphrased so that the provenance
check can compare bytes.

## Verify the claims

If the working copy has a stale `_build` lock (`failed to acquire build lock` /
`os error 5`), run the checks from a clean export instead. These three lines work
in Git Bash or WSL:

```
tmp=$(mktemp -d)
git archive HEAD | tar -x -C "$tmp"
cd "$tmp" && moon check --deny-warn && moon test
```

The same flow is fixed in `tools/verify_clean.sh`; from the repository root:

```
bash tools/verify_clean.sh
```

The ordinary path is:

```
moon check --deny-warn
moon test
moon run tools/verify -- real
moon run tools/verify -- limits
moon run tools/verify -- differential
moon run examples/nginx_to_json
moon run examples/syslog_to_json
moon run examples/record_pipeline
bash tools/check_example_output.sh
bash tools/check_no_pii.sh
```

The 25 real log samples are now `moon test` cases in
`src/real_samples_*_test.mbt` (25 samples / 177 field assertions), and the 20
differential cases are the offline fixture test `src/differential_fixture_test.mbt`.
The standalone `tools/verify` commands remain available for per-sample detail:
`real` prints `samples=25 field_assertions=177`, `limits` re-checks the five known
grammar gaps on the current checkout, and `differential` prints the field tables
compared by `tools/differential.py`. `python tools/differential.py` is read-only
and prints the machine line; only `--write` regenerates `docs/differential.md`
and `tools/verify/differential_cases.mbt`. It needs `pygrok==1.0.0` from
`requirements-differential.txt` (recorded on Python 3.13.16) and is not a CI step.

Continuous integration runs those steps, compares the three example outputs with the
blocks above, and then runs the suite again on each target in the matrix, so a claim
that drifts away from the code fails the build instead of aging quietly in this file.

`docs/acceptance.md` maps every promised capability to its source location, a
reproducible command and the observed output; `docs/ci-evidence.md` records the CI
runs and a clean-environment transcript.
## Beyond matching

Matching is one stage of a pipeline; the module ships the stages around it too.

```
let loader = assembler()                       // indented lines join the record
loader.continue_on("Caused by:")
let records = assemble(loader, lines)           // physical lines -> logical records

let state = stream(loader)                       // or push lines as they arrive
for line in lines {
  for record in feed(state, line) {
    // one record completed here
  }
}
let last = finish(state)                         // flush the open record
let program = compile_builtin(pattern)?
let report = analyze(program)                    // bounds and defects, no run needed
let fields = match_line(program, record_text(records[0]))?
let spec = contract()
spec.between("status", 100, 599)
let problems = validate(fields, spec)            // semantic violations, not silence
```

`analyze` answers questions a general matcher cannot: how many characters the
pattern can consume, how many steps the search can take, how long each field can
be, and whether the pattern contains a construct that cannot behave as written.
`validate` turns "the line matched" into "the fields mean what the caller needs",
reporting a missing field, a non-integer, an out-of-range status, a value outside
an enum, a length bound and an inverted cross-field order separately.
## Boundaries

Six things this library deliberately does not do. `docs/limits.md` gives the measured
behaviour behind each one.

- **No multi-line matching.** A pattern is matched against one line; there is no regex
  mode that spans lines. Record assembly (`feed` / `finish`) is the layer that joins
  indented continuation lines, and it is separate from matching.
- **No type coercion.** A field value is a string, always. Ranges, enums and lengths are
  checked by `contract`, not by converting the value.
- **No language-specific stack-trace parsing.** No Java, Python or Go exception formats
  ship; a caller writes those patterns.
- **No timezone normalisation.** `TIMESTAMP_ISO8601` and `SYSLOGTIMESTAMP` capture text;
  no offset is applied and no local time is inferred.
- **No file or network IO.** The library takes strings. Reading lines, tailing files and
  shipping logs are the caller's job, which is why the examples own their input.
- **No parity claim with upstream grok.** The built-in set is 42 rules and each one
  carries a corpus line. A construct upstream relies on but this grammar refuses is
  listed in `docs/limits.md` rather than emulated.

A caller who hands in a string gets a value back; the library is not a drop-in
replacement for an upstream pattern collection.

## History and issue tracking

- Every commit is authored and pushed by `qqq66668`. There are no co-authors and, for
  the first 84 commits, no pull requests: the work went straight to `main`, and each
  release is recorded in `CHANGELOG.md`. `gh api repos/qqq66668/groklite/issues`
  returned `[]` for that whole period, and nothing was retro-fitted to make the record
  look more collaborative than it was.
- From 2026-12-15 the repairs to this documentation are tracked openly: issue
  [#1](https://github.com/qqq66668/groklite/issues/1) lists the gaps that were found
  (uncommitted `moon.mod` bump, stale version numbers, the 404 package link, the broken
  `docs/design.md` sentences), and pull request
  [#2](https://github.com/qqq66668/groklite/pull/2) carries the fix.

## Licence

Apache-2.0. See `LICENSE`; third-party attribution is in `THIRD_PARTY_NOTICES.md`.
## Built-in rules

42 rules ship with the library. Bodies live in `src/registry/builtin.mbt` and every
one has a corpus line asserting it matches its own sample. The count is computed from
the registry, not asserted:

```sh
moon run tools/verify -- rules   # prints all names, last line: builtin_rules=42
```

| Family | Rules |
|---|---|
| Text | `WORD` `NOTSPACE` `SPACE` `DATA` `GREEDYDATA` `QS` `QUOTEDSTRING` `USER` |
| Numbers | `NUMBER` `INT` `POSINT` `BASE10NUM` `FLOAT` `BASE16NUM` |
| Network | `IP` `IPV4` `IPV6` `HOST` `HOSTNAME` `HOSTPORT` `IPORHOST` `SYSLOGHOST` `MAC` |
| Time | `TIME` `MONTH` `MONTHNUM` `MONTHDAY` `DAY` `YEAR` `TIMESTAMP_ISO8601` `HTTPDATE` `SYSLOGTIMESTAMP` `TZ` |
| Request | `URIPATH` `STATUS` |
| Identity | `UUID` `EMAILADDRESS` |
| Logging | `PROG` `LOGLEVEL` `SYSLOGBASE` |

A rule that is missing for a format you have is two lines: `registry.add("NAME",
"body")`, then the name is available as `%{NAME}` in any pattern that shares the
registry.
