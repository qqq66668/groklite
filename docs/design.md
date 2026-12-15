# Design

## Layers

Seven packages: one public facade and six internal packages, with one direction of
dependency:

- `syntax` turns pattern text into an AST and reports offsets. It knows nothing
  about matching.
- `registry` maps a pattern name to a pattern body. It knows nothing about parsing
  or matching.
- `compile` walks the AST, expands registry references recursively, detects cycles
  and lowers the result into a program with numbered slots plus a field table.
  Static analysis lives inside this package (`src/compile/analysis.mbt`), not in a
  package of its own, because it reads the same instruction tree the compiler builds.
- `engine` executes a program over one line and returns a field map or an error. It
  knows nothing about pattern syntax.
- `record` assembles physical lines into logical records before matching.
- `contract` validates matched fields against declared semantic constraints.

`src` is the seventh package and the only one with public exports: `src/lib.mbt`
re-exports every caller-visible name, and the six packages above reach callers only
through it.

## Why compilation is separate from matching

Compilation is where every static error can be caught: unknown pattern name,
unbalanced delimiter, duplicate field, expansion cycle, unsupported construct.
Doing that work once means the hot path carries no checks that can surprise a
caller, and every error is reported with a position in the pattern text instead of
a position in the input line.

## Invariants

1. No package performs input or output: no file system, no network, no clock.
2. `engine` never parses pattern text and never consults the registry.
3. Every failure is one error type carrying an offset, and the rendered form points
   at the offending position.
4. Compilation is deterministic: the same pattern and registry produce the same
   slot numbering on every run and every target.
5. Expansion depth and step count are both bounded; exceeding either is an error.

## Field numbering

Each capture slot is numbered in pattern order at compile time. The field table
maps slot number to field name, so a caller-facing map is built without relying on
engine support for named groups. This is the reason the project needs no
regular-expression package.

## Testing shape

- Unit tests sit next to the package they test.
- `src/corpus_test.mbt` is a black-box test file driven by a corpus table: one input line per case
  plus the expected field map, so a behaviour change appears as one row of data.
- The example under `examples/` is compiled and run in continuous integration,
  which keeps the README honest.

## Post-match stages

Three stages surround matching and none of them depends on the matcher internals.

- `record` owns the boundary between physical lines and a logical record. It is a
  state machine over one line at a time, so a caller can stream input through it
  without buffering the whole file.
- `analysis` (the module in `src/compile/analysis.mbt`) walks the compiled instruction
  tree and reports length bounds, a step bound and five defects: an unbounded
  repetition over a nullable body, an end anchor followed by a consumer, a start
  anchor after a consumer, a repeated alternation branch, and a greedy repetition
  followed by a literal. These need the tree, which is why they belong to this
  repository rather than to a matcher dependency.
- `contract` validates a field table against declared checks. It reads only the
  field map, so it works with any producer of that map.

The three stages are optional. A caller that already has whole records and trusts
its fields uses only syntax, registry, compile and engine.
