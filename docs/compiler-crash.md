# Unreproduced compiler internal error (2026-12-12)

## Observation

During a local reproduction of the differential check on 0.2.5 (`d6823f1`), after
`tools/differential.py` had rewritten `tools/verify/differential_cases.mbt`, one
`moon test` run printed this fragment:

```text
Oops, the compiler has encountered an unexpected situation. This is a bug in the ...
```

A second run of the same command at the same HEAD returned:

```text
Total tests: 174, passed: 174, failed: 0.
```

## What was not preserved

The original full stdout of the failing run was not retained by the command that
captured it; only the fragment above survived in the session record. This file
does not reconstruct or invent the missing lines. The original log is still
needed if the exact compiler backtrace is to be analyzed.

The toolchain available for the reproduction attempts below was:

```text
$ moon version --all
moon 0.1.20261104 (940aa18 2026-11-04)
moonc v0.10.20+65efd5b93 (2026-11-05)
moonrun 0.1.20261104 (940aa18 2026-11-04)
```

The earlier failing run may have used a different toolchain; that version line
was part of the lost stdout and is therefore not claimed here.

## Reproduction attempt with the rewritten fixture

A clean `v0.2.5` worktree was used. The compact `differential_cases.mbt` was
generated from `docs/fixtures/differential_cases.tsv` in the same shape as the
legacy `--emit` output. Only that file was rewritten in this attempt:

```text
tools/verify/differential_cases.mbt | 20 insertions(+), 56 deletions(-)
```

The user-observed 23 insertions / 63 deletions is the same rewrite plus the
regenerated `docs/differential.md` report. Five consecutive `moon test` runs
were then executed:

```text
===== RUN 1 =====
Total tests: 174, passed: 174, failed: 0.
EXIT=0
===== RUN 2 =====
Total tests: 174, passed: 174, failed: 0.
EXIT=0
===== RUN 3 =====
Total tests: 174, passed: 174, failed: 0.
EXIT=0
===== RUN 4 =====
Total tests: 174, passed: 174, failed: 0.
EXIT=0
===== RUN 5 =====
Total tests: 174, passed: 174, failed: 0.
EXIT=0
```

No compiler internal error occurred in these five runs. The temporary worktree
was restored with `git restore`; it is not part of the release tree.

## Stability runs on the clean 0.2.5 tree

The clean `v0.2.5` tree was then run three times on each of the three targets.
All nine runs returned the same top-level result:

| target | run 1 | run 2 | run 3 |
|---|---|---|---|
| `--target wasm` | 174/174, exit 0 | 174/174, exit 0 | 174/174, exit 0 |
| `--target wasm-gc` | 174/174, exit 0 | 174/174, exit 0 | 174/174, exit 0 |
| `--target js` | 174/174, exit 0 | 174/174, exit 0 | 174/174, exit 0 |

The raw log is the `stability-025.txt` artifact used during this evidence round.
The run does not prove the absence of a compiler bug; it only shows that the
failure did not recur in 5 default runs on the rewritten fixture and 9 clean
target runs.

## Status

- Reproducible: no.
- Original full stdout: not available.
- Known surviving text: the `Oops, the compiler has encountered ...` fragment.
- Stability runs quoted above were taken on 0.2.5, where the count was 174/174 on
  `wasm`, `wasm-gc` and `js`, three runs each.
- The current release tree (0.2.17) is 180/180 on `default`, `wasm`, `wasm-gc` and `js`
  (see `docs/acceptance.md` §5.1, the 0.2.17 local rerun; the 0.2.15 transcript is in `docs/ci-evidence.md`); that is a
  different test count on a different tree,
  so it does not supersede the 0.2.5 stability record — it replaces the number, not
  the experiment.
