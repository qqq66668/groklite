# Task entry points. Every recipe calls the toolchain directly; just only saves typing.
set shell := ["bash", "-uc"]

default:
    @just --list

# Type-check every package, treating warnings as errors.
check:
    moon check --deny-warn

# Build every target declared by the packages.
build:
    moon build

# Run the whole test suite.
test:
    moon test

# Run every benchmark stage once, so a stage that panics fails here.
bench:
    #!/usr/bin/env bash
    set -euo pipefail
    for stage in noop parse compile match analysis validate assemble; do
        moon run benchmarks -- "$stage"
    done
    # An unknown stage must be refused, not silently run as "all".
    if moon run benchmarks -- not_a_stage; then
        echo "an unknown stage must fail" >&2
        exit 1
    fi

# Refuse machine paths, personal identifiers and credentials in tracked files.
hygiene:
    bash tools/check_no_pii.sh

# Every number the README quotes, in one pass: version, three-target test
# totals, built-in rule count, the three examples' real output, and the CI run
# recorded for HEAD. This is the review entry point; `tools/verify_all.sh` is
# the same script, runnable without just.
verify:
    bash tools/verify_all.sh
# Refuse formatting drift: rewrite sources, then fail if anything moved.
fmt:
    moon fmt
    git diff --exit-code
