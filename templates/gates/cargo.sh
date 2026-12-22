#!/bin/sh
# CodeFO gate for Rust: the format and clippy when the project sets rules for them, then every test of the workspace.
set -e
if [ -f rustfmt.toml ] || [ -f .rustfmt.toml ]; then cargo fmt --all --check; fi
if [ -f clippy.toml ] || [ -f .clippy.toml ] || grep -q '^\[\(workspace\.\)\{0,1\}lints' Cargo.toml; then cargo clippy --quiet --workspace --all-targets -- -D warnings; fi
cargo test --quiet --workspace
