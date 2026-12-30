# groklite

> Current release: 0.2.17 · 180 tests · 45 built-in rules — https://mooncakes.io/docs/qqq66668/groklite@0.2.17
>
> Commit history: `docs/commits-by-period.md`; provenance and AI-assistance scope: `docs/provenance.md`.

## Quick look

groklite turns one log line into named fields from a grok-style pattern: text in, a
field table out, no IO, and the same behaviour on default, `wasm-gc` and `js`.

```sh
moon add qqq66668/groklite        # library, not a CLI; exports live in qqq66668/groklite/src
moon run examples/nginx_to_json   # one access log line, then a contract check
moon run examples/syslog_to_json  # two formats, first whole-line match wins
moon run examples/record_pipeline # assemble -> analyse -> match -> validate
```

A pattern names what to extract; one call compiles it against the 45 curated rules,
another matches a line. The excerpt below is the core of the verified snippet in
[Pattern and call](#pattern-and-call):

```moonbit
let pattern = "%{IP:client} %{WORD:method} %{STATUS:status}"
let program = @groklite.compile_builtin(pattern)   // Ok(program) or Err(compile error)
let fields = @groklite.match_line(program, "10.0.0.7 GET 404")
```

## Why the decision lives here

A log line arrives as text and is wanted as strings keyed by name. Somewhere between
the process that prints it and the store that indexes it, somebody decides which part
of the line is the status code. That decision usually ends up inside a regular
expression the next person cannot read, cannot test, and cannot extend without
breaking three other services.

groklite keeps the decision in one place: the pattern names the fields, a registry
gives each name a rule, and one call turns a line into fields. Patterns are data, so
adding a format is a table entry with a corpus line behind it, not a new regular
expression in a new service.

## Pattern and call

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

## Since the application

The application form quotes 0.2.0, 159 tests, 42 rules and 55 commits. Those were the
numbers at submission; the repository has moved on without changing the API:

| | At application (0.2.0) | Now (0.2.17) | What changed |
|---|---|---|---|
| Version | 0.2.0 | 0.2.17 | seventeen forward-compatible releases, no API change |
| Tests | 159 | 180 | 159 → 168 by 0.2.4, 168 → 178 by 0.2.8 (samples, differential cases, line endings), 178 → 180 in 0.2.16; the corpus table covers all 45 rules from 0.2.17 |
| Built-in rules | 42 | 45 | `NONNEGINT`, `UNIXPATH`, `URIPATH`'s query string partner `URIPARAM` added in 0.2.16; no rule changed in 0.2.17 |
| Commits | 55 | 95 | the count at table baseline `b5da44f`; later documentation commits are not rows |
| Capability | four layers, 3 examples, 7 benchmark stages | the same, plus line-ending cases, upstream sample verification and a differential gate | superset: nothing removed |

Both counts are machine output — `moon test` and `moon run tools/verify -- rules` —
and `bash tools/verify_all.sh` prints the test total together with the current
version, the rule count and the example output. `docs/acceptance.md` §0 has the
item-by-item table, including the two releases whose `moon.mod` bump was published
without being committed (§7 there).

## Install

```
moon add qqq66668/groklite
```

Check the version the install landed on:

```
grep groklite moon.mod        #   "qqq66668/groklite@0.2.17",
```

`moon add` records an exact version and refreshes the registry index first. On a
machine that cannot reach the index it pins the newest version it has cached instead,
so that `grep` line is the only place that tells the two apart;
`MOON_REGISTRY_API=1 moon update` asks the registry directly and marks a stale pin
with `(update available)`.

The module has one package with public exports, `qqq66668/groklite/src`. A consumer
declares it in `moon.pkg`:

```
import {
  "qqq66668/groklite/src" @groklite,
}
```

## Shape

Seven packages with one direction of dependency:

- `src/syntax` turns pattern text into ordered segments and reports offsets.
- `src/registry` maps a pattern name to a rule.
- `src/compile` expands references and lowers them into a matcher program.
- `src/engine` executes that program over one line.

`src` is the only package with public exports. `docs/design.md` states the invariants
and `docs/limits.md` states what the library refuses to do.

## What works today

Each capability below has a source location, a command and the observed output in
`docs/acceptance.md` §3:

1. `parse` reports a malformed pattern with an offset and a caret line; a trailing
   `?` on a field name marks that field optional.
2. `builtin` ships 45 curated rules — access-log core, syslog prefix, common field
   shapes; the full table is in `docs/acceptance.md` §8.
3. `parse_rule` reads a rule body into a node tree: classes, escapes, groups,
   alternation, anchors, bounded repetition.
4. `compile` refuses a duplicate field, an unknown rule and a malformed body at
   compile time; `compile_strict` also refuses what static analysis flags.
5. `match_line` is whole-line by default and bounded by a step budget;
   `match_prefix` is the separate opt-in prefix entry point.
6. `match_first` tries compiled programs in order and reports the first whole-line
   match, so a stream mixing formats needs one pass.
7. A match table separates an absent optional field (`None`) from a present empty
   capture (`Some("")`); `absent_fields` lists what the path skipped.
8. `analyze` reports width, step and per-field bounds as a necessary condition;
   a truncated search is `BranchOverflow`, never a miss.
9. `contract` validates the text a pattern produced — required, integer, range,
   enum, length, cross-field order — and reports each violation separately.

180 tests cover those paths: unit tests beside each package, a corpus table that
drives the public facade, a deterministic differential property test, four line-ending
cases, and the three examples continuous integration executes.

## Run the examples

`moon run examples/nginx_to_json` parses one access-log line into four fields, then
holds them to a contract. The first line passes; the second carries a status no
server sends, and the contract rejects it before it can reach a warehouse:

```
moon run examples/nginx_to_json
```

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

`examples/record_pipeline` walks the four stages on one input: assemble, analyse,
match, validate. Indented stack frames and the `Caused by:` prefix join into the
record they follow, and each record is printed as one JSON object ready to feed a
store:

```
moon run examples/record_pipeline
```

```
{"bounds":{"min":5,"max":null,"issues":0}}
{"record":1,"lines":3,"first":1,"match":"failed"}
{"record":2,"lines":1,"first":5,"fields":{"level":"WARN","event":"slow_query","ms":"1500"},"violations":["field ms is out of range 0..1000: 1500"]}
```

Continuous integration runs all three, and `tools/check_example_output.sh` compares
the three blocks above with the programs' actual stdout on every run, so this page
cannot drift away from the code.

## Beyond matching

Matching is one stage of a pipeline; the module ships the stages around it too.

```moonbit
let loader = assembler()                       // indented lines join the record
loader.continue_on("Caused by:")
let records = assemble(loader, lines)          // physical lines -> logical records

let state = stream(loader)                      // or push lines as they arrive
for line in lines {
  for record in feed(state, line) {
    // one record completed here
  }
}
let last = finish(state)                        // flush the open record
let program = compile_builtin(pattern)?
let report = analyze(program)                   // bounds and defects, no run needed
let spec = contract()
spec.between("status", 100, 599)
let problems = validate(fields, spec)           // semantic violations, not silence
```

`analyze` answers questions a general matcher cannot: how many characters the pattern
can consume, how many steps the search can take, how long each field can be, and
whether it contains a construct that cannot behave as written. `validate` turns "the
line matched" into "the fields mean what the caller needs".

## Boundaries

Six things this library deliberately does not do; `docs/limits.md` gives the measured
behaviour behind each one.

- **No multi-line matching.** Record assembly (`feed` / `finish`) is a separate layer.
- **No type coercion.** A field value is always a string; `contract` checks it.
- **No language-specific stack-trace parsing.** A caller writes those patterns.
- **No timezone normalisation.** Timestamps are captured as text, no offset applied.
- **No file or network IO.** The library takes strings; the examples own their input.
- **No parity claim with upstream grok.** A construct upstream relies on and this
  grammar refuses is listed in `docs/limits.md` rather than emulated.

## Verify the claims

```
moon check --deny-warn
moon test
moon run tools/verify -- real
moon run tools/verify -- rules
moon run tools/verify -- limits
```

The same flow, plus the three examples and their README comparison, is
`bash tools/verify_all.sh`; for a clean checkout `bash tools/verify_clean.sh` exports
`HEAD` to a temporary directory first, which sidesteps a stale `_build` lock. What
each step must print, the sample and differential counts, the rule table and the full
evidence narrative live in `docs/acceptance.md` §5 / §8 / §9, and CI records its own
runs in `docs/ci-evidence.md` anchored to release tags.

## Provenance and licences

Rule **names** follow the vocabulary of logstash-patterns-core (Apache-2.0); all rule
bodies are written here in the grammar `docs/limits.md` documents, and every one has a
corpus line. One thing *is* copied verbatim: the 25 test log lines in
`docs/fixtures/real_logs.md`, used as test input only. The four-field attribution, the
name-by-name upstream check and the upstream `NOTICE.TXT` are in
`THIRD_PARTY_NOTICES.md`; the per-name scope table moved to `docs/acceptance.md` §9.

## History and issue tracking

- Every commit is authored and pushed by `qqq66668`; there are no co-authors. For the
  first 84 commits there were no pull requests — the work went straight to `main`, and
  each release is recorded in `CHANGELOG.md`.
- Documentation repairs since 2026-12-15 are tracked openly: issue
  [#1](https://github.com/qqq66668/groklite/issues/1) lists the gaps found, pull request
  [#2](https://github.com/qqq66668/groklite/pull/2) carries the fix.

## Licence

Apache-2.0. See `LICENSE`; third-party attribution is in `THIRD_PARTY_NOTICES.md`.
