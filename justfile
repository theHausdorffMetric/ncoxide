# ncoxide — terminal file manager. `just check` is the gate; CI runs the same steps.

# show available recipes
default:
    @just --list

# the gate: formatting, lints, build, tests, docs (warnings denied), strict dependency audit, package
check:
    cargo fmt --check
    cargo clippy --locked --all-targets -- -D warnings
    cargo build --locked --all-targets
    cargo test --locked
    RUSTDOCFLAGS="-D warnings" cargo doc --locked --no-deps
    cargo audit --deny warnings
    cargo package --locked --allow-dirty

fmt:
    cargo fmt

# tests on the declared rust-version (installs it if missing)
msrv:
    #!/usr/bin/env bash
    set -euo pipefail
    v=$(sed -n 's/^rust-version = "\(.*\)"/\1/p' Cargo.toml)
    rustup toolchain list | grep -q "^$v" || rustup toolchain install "$v" --profile minimal
    CARGO_TARGET_DIR=target/msrv cargo "+$v" test --locked
