#!/bin/sh
# Format, warnings (when rustfmt and clippy are installed) and tests. Arguments go to cargo test: sh check.sh --test cli
set -e
cd "$(dirname "$0")"
if cargo fmt --version >/dev/null 2>&1; then cargo fmt --check; fi
if cargo clippy --version >/dev/null 2>&1; then cargo clippy --quiet --all-targets -- -D warnings; fi
cargo test --quiet "$@"
