#!/usr/bin/env bash
# `cargo test` with the known-flake protocol (scripts/flaky-tests.txt,
# docs/agents/flaky-tests.md owns the list): the parallel sweep is the
# load that trips the flakes, so skip them there and run each one
# serially afterwards. A flake that fails serially is a real failure
# — the gate still goes red. check.sh and ci.yml share this so the CI
# legs see exactly the local gate's behavior.
#
# Usage: test-with-flake-treatment.sh [cargo test args...]
#   scripts/test-with-flake-treatment.sh --workspace
#   scripts/test-with-flake-treatment.sh -p ait -p ait-testkit
#   scripts/test-with-flake-treatment.sh -p ait-gui --features test-driver
#
# The serial re-runs inherit the sweep's cargo args so feature-gated
# legs keep their feature set; a list entry outside the sweep's
# package scope simply matches no test and moves on.
set -euo pipefail
flaky_file="$(dirname "$0")/flaky-tests.txt"
flaky_skips=""
while read -r crate test_name _; do
    case "$crate" in ''|'#'*) continue ;; esac
    flaky_skips="$flaky_skips --skip $test_name"
done < "$flaky_file"
# shellcheck disable=SC2086
cargo test "$@" -- $flaky_skips
while read -r crate test_name _; do
    case "$crate" in ''|'#'*) continue ;; esac
    cargo test "$@" "$test_name" -- --exact --test-threads=1
done < "$flaky_file"
