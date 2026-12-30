# Limits

This file states what the library does not do. Read it before the README example:
a wrong expectation costs more than a missing feature.

## Grammar

Supported: literals, the shorthand classes for digits, word characters and
whitespace, explicit character sets including negation, the quantifiers star, plus,
question mark and bounded repetition, non-capturing groups, alternation over those
elements, and start and end anchors.

Not supported, and rejected at compile time where the construct is recognised:

- lookahead and lookbehind;
- backreferences;
- lazy quantifiers;
- named capture groups inside a pattern body;
- inline flags such as case-insensitive mode. Use an explicit character set.

Five constructs that a PCRE user expects to be diagnosed are **not** rejected at
compile time in this release; they compile and are then interpreted literally, so
they match nothing and the line fails to match. Measured on 0.2.5
(`tag v0.2.5`, commit `d6823f1`) with the command below. 0.2.6 through 0.2.8 change
tooling, tests and documents only, so this measurement is inherited from 0.2.5 and
was not re-run:

```sh
git archive v0.2.5 | tar -x -C ../groklite-v025
cd ../groklite-v025
moon run tools/verify -- limits
```

```text
PASS limits pattern=[[z-a]] line=[z] compile=ok match=refused
PASS limits pattern=[[]] line=[] compile=ok match=refused
PASS limits pattern=[[^]] line=[x] compile=ok match=refused
PASS limits pattern=[(?=x)] line=[x] compile=ok match=refused
PASS limits pattern=[a*?] line=[aaa] compile=ok match=refused
PASS limits 5/5
```

| Pattern | Compile | Match |
|---|---|---|
| `[z-a]` (reversed range) | accepted | never matches |
| `[]` (empty class) | accepted | never matches |
| `[^]` (negated empty class) | accepted | never matches (it is not "any character") |
| `(?=x)` / `(?<=x)` (lookaround) | accepted | never matches |
| `a*?` (lazy quantifier) | accepted | never matches |

None of them silently matches something wrong: the failure is a refusal to match,
reported as `line does not match the pattern`, never as a partial field table.
Compile-time diagnosis covers only `%{NAME}` references and field names. These five
shapes are a known gap in this release, not a guarantee.

## Escaping

- `%%` emits one literal percent sign. It is useful when the input text itself
  contains a pattern-looking sequence: `%%{WORD}` matches the six characters
  `%{WORD}` instead of expanding a reference.
- A single `%` not followed by `{` is already literal, so `100% done` needs no
  change; `%%` is for the `%{` case specifically.
- A backslash escape names one character. `\t`, `\n`, `\r` and `\0` are the tab,
  newline, carriage return and NUL characters; `\d`, `\w` and `\s` (with their
  negations) are the shorthand classes; anything else is that character literally,
  so `\.` and `\*` mean a dot and a star.

## Migrating a grok pattern

- A grok type hint such as `%{NUMBER:n:int}` is not part of the grammar: the field
  name stops at `:`, so the hint is reported as an invalid field-name character.
  Types are checked by a contract after the match, not converted by the pattern.
  Delete the hint when migrating a pattern from logstash-patterns-core.
- `%{CJK}` matches a run of CJK ideographs (U+3400-U+4DBF, U+4E00-U+9FFF). The
  grok `WORD` rule stays ASCII by definition; use `CJK`, `NOTSPACE` or `DATA` for
  non-ASCII text.
## Input

- Matching is line oriented. A caller that needs multi-line matching splits input
  and merges results.
- Offsets reported in errors are character offsets into the pattern text, counted
  in code units rather than bytes.
- No normalisation happens. A full-width digit does not match a digit class.

## Output

- Field values are strings. Coercion to integers, timestamps or booleans stays
  outside the library.
- Field order follows pattern order. A consumer with another ordering requirement
  re-keys the result.
- A line that fails to match returns an error, never a partial map. There is no
  best-effort mode.
- `match_line` is whole-line by default, equivalent to an implicit `^...$`. The
  explicit `match_prefix` entry point returns the longest prefix instead, and its
  field table reports `matched_length`. Whole-line matching is not a separate
  pattern transform: the compiled instruction tree stays unchanged, so `analyze`
  sees the same tree the engine runs.
- A declared field is not necessarily present in a given match. `%{NAME:field}` is
  required; `%{NAME:field?}` is optional and is skipped when the rule does not
  match at that position (a zero-or-one repetition). `Fields::get` returns `None`
  for an absent field and `Some("")` for a present but empty capture.
  `Fields::absent_fields` lists the declared fields the chosen path skipped, and
  `Fields::has` reports participation rather than declaration. A required field
  that is missing on every complete path makes the match fail.
- A caller that wants to accept only a complete format asserts
  `absent_fields().length() == 0`; a caller that wants optional fields to be
  reported rather than silently treated as empty reads the same list.

## Anchoring, prefixes and optional fields

- The default entry point cannot accept a prefix as a full line. This is what
  stops a pattern whose trailing `.*` can match the empty string from "parsing"
  every line by leaving the tail empty. A caller that really wants a prefix asks
  for it with `match_prefix`, which is a separate call rather than a flag on the
  default one.
- The optional marker belongs to the field, not to the rule body: `%{QS:q?}` may
  skip the whole quoted-string reference. A `?` inside a rule body is still the
  regex quantifier (`a?`), and the two are parsed by different parsers.
- An optional field that was skipped is absent, not empty. It is not put in the
  field table's present set, `get` returns `None`, and `absent_fields` names it.
  A present capture of the empty string remains `Some("")`; the two cases are
  deliberately different because a log format often treats "field missing" and
  "field present but blank" differently.

## Static analysis

- **Analysis is a necessary but not a sufficient condition.** `analyze` computes
  width, step and field bounds and reports five structural findings. A pattern can
  pass every bound and every finding and still reject a particular line: the
  bounds describe what is possible, not what this input does, and a pattern can be
  satisfiable in principle while the line's actual characters do not arrange
  themselves into a match. Never treat a clean `analyze` report as proof that a
  line will match.
- `analyze_for(program, input_length)` resolves an unbounded maximum against a
  concrete input length and subtracts what the rest of a sequence must still
  consume from a field's bound. It is still a necessary-condition report: the
  actual line can be shorter than the maximum and can fail for character reasons
  the width algebra cannot see.
- `structure_steps` and `Fields::steps_used` are the same quantity: every
  instruction visit costs one, counted by the shared `instr_step_cost` function.
  `structure_steps` is the static count for the whole tree; a backtracking search
  can visit a node more than once, so a measured run is bounded by, not equal to,
  the static figure when branches multiply.
- The findings are warnings in the default `compile`. `compile_strict` /
  `compile_builtin_strict` turn any finding into a `StaticIssues` compile error.
  Strict mode is opt-in because a pattern that is merely expensive is still a
  pattern existing callers may rely on.

## Performance

- A single pass is bounded by a step budget, not by wall-clock time. Exhaustion is
  an error, not a hang and not a partial result.
- A second, separate limit bounds how many partial matches are kept at once. It is
  derived per construct: the number of source branches times the largest number of
  stops one source can produce, multiplied with a division guard so the 32-bit
  product saturates instead of wrapping negative. The old fixed "line length times
  top-level branch count" still underestimated a nested alternation whose branches
  each produced several stops, and the branch that could finish the line was
  dropped with the tail. When the ceiling is hit the match returns
  `BranchOverflow(keep, drop, failure)`, not `NoMatch`: the answer is unknown, the
  error carries how many branches were kept and dropped, and a caller can raise the
  branch ceiling with `match_line_with_limits` and retry. This is distinct from a
  step-budget error, where raising the branch ceiling cannot help.
- A step-budget error and a branch-overflow error are never collapsed into a
  "does not match" result. `MatchError::is_incomplete` tells the unknown-answer
  case apart, and `MatchError::branch_counts` exposes the kept/dropped counts.
- To shorten the default budget for one call, pass an explicit step limit; to
  shorten or lengthen the branch ceiling, pass the fourth argument of
  `match_line_with_limits`. A ceiling of zero or less means "use the derived one".
- A step limit must be positive. Zero or a negative number is rejected as an
  argument rather than reported as an exhausted budget, because telling a caller to
  raise a limit that is already invalid sends them the wrong way.
- The default budget is 1000000 steps, roughly 1 MB of input at one step per
  character. A longer line fails with a step-budget error rather than being read as
  a miss; pass an explicit limit with `match_line_with_limit` when the input is
  larger.
- A grok type hint such as `%{NUMBER:n:int}` is not part of the grammar: the field
  name stops at `:`, so the hint is reported as an invalid field-name character.
  Types are checked by a contract after the match, not converted by the pattern;
  delete the hint when migrating a pattern from logstash-patterns-core.
- A repetition whose body consumes no characters is not repeated, so a starred empty
  group cannot loop forever.
- Matching is whole-line by default. A pattern that matches only a prefix reports
  no match; a caller that wants a prefix match calls `match_prefix`, which returns
  the longest prefix and its `matched_length`.
- No throughput figure is published. A number would describe one machine and one
  backend, while this repository tests several targets rather than one measurement
  host, so a figure in this file could not be reproduced from the repository.
  What is published instead is the shape of the cost: matching backtracks over the
  compiled program, the search is bounded by the step budget, and that budget is a
  parameter a caller can lower.


### How the numbers are produced

- `moon run benchmarks -- <stage>` runs one stage per process: `noop`, `parse`,
  `compile`, `match`, `analysis`, `validate`, `assemble`. `noop` exists so an
  external timer can be read net of process startup. `all` runs the short form of
  every stage in one process, and no argument does the same.
- A stage name the harness does not know is an error: it prints one line and exits
  non-zero. It used to fall into the `all` branch, print six stages of numbers and
  exit zero, so a timer that asked for `analisys` recorded a figure that belonged
  to no stage at all.
- The harness is a debug wasm build, one machine, run once, without warm-up. A
  reading from it orders the stages against each other; it is not a throughput
  claim about any other machine, which is why this file still publishes none.
- The shape it shows is the shape of the design: validating a field table is far
  cheaper than matching a line, and analysing a compiled program is the most
  expensive stage because it walks the whole instruction tree.

## Scope

- No file input, no network input, no log shipping. The library takes a string and
  returns a value.
- No pattern discovery from a directory at runtime. Patterns are compiled from text
  the caller already holds.
## Post-match stages

- Record assembly is line oriented: a record is a run of physical lines, and the
  only continuation signals are indentation and literal prefixes. Detecting that a
  line is a stack frame by parsing the language it came from is out of scope.
- Static analysis reports bounds, not performance. A step bound is the number of
  instructions the search may visit, not a wall-clock estimate.
- Field contracts validate the text a pattern produced. They do not coerce types:
  an integer check reports whether the text parses, it does not rewrite the map.
- A cross-field comparison runs only when both sides parse as integers; a
  non-integer side is reported, not skipped silently.
- A check that names a field the pattern does not produce is reported. The field
  table holds exactly the fields the pattern declares, so a name outside it means
  the contract and the pattern disagree. Every check reports it the same way: a
  length bound, a range, an enumeration, an integer check, `require` and a
  cross-field comparison alike. Passing it quietly would make a typo look like a
  validated line.
- One contract is often shared by several patterns of one stream, and the
  narrower patterns leave fields out. `optional` marks such a field: it is skipped
  when the pattern does not produce it and checked normally when it does. Without
  it, a shared contract reports every field a narrower pattern happens to omit.
- A field the pattern does declare is always in the table, even when its capture
  is empty, so an empty value is checked against the bounds rather than reported
  as an unknown field.
## Numbers and streams

- A field is read as a signed 32-bit integer. A magnitude that does not fit is
  reported, never wrapped; wrapping would let an out-of-range value satisfy a
  range check.
- `structure_steps` counts instruction visits in the compiled tree with the same
  per-visit cost the engine spends (`instr_step_cost`). A backtracking search can
  visit more instructions than the tree contains, so the number compares patterns
  and is not a budget for the engine; for a bounded pattern the measured
  `Fields::steps_used` is the same order of magnitude, not necessarily the same
  number.
- Stream assembly holds one record in memory at a time. A record that never ends
  (no blank line, no new header) grows without bound; that is the caller's input,
  not a library limit.
## Failure reports

- A failed match reports the furthest position the search reached and the
  instruction it was trying there. That is a diagnostic, not a proof: with
  alternation, the deepest point may belong to a branch that could never have
  completed.
- The summary line of a failure is stable; the detail line is meant for a person
  writing a pattern.
## Line endings

- A line is normalised before it is matched: one trailing carriage return and a
  leading byte-order mark are removed. Windows input and the first line of a file
  would otherwise fail for a reason pattern authors cannot see.
- Nothing else is normalised. A pattern that must match a carriage return in the
  middle of a line still can, and inner whitespace is untouched.
- Record assembly applies the same cleaning per line, so a carriage return only
  line closes a record instead of starting a new one.
## Rule set scope

- The built-in registry ships 45 curated rules. They cover the families the
  bundled corpus exercises: access logs, RFC 3164 syslog, and the common field
  shapes (free text, quoted fields, numbers, addresses, paths and query strings,
  timestamps, levels, ids).
- The set is curated, not a copy: it does not claim equivalence with the upstream
  grok pattern collection, and a pattern written against that collection may need
  rules this registry does not ship. Adding one is a call to `registry.add`.
- A rule body is limited to the grammar stated above. That is what keeps every
  rule readable and identical across the default, wasm-gc and js targets.