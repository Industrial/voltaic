#!/usr/bin/env bash
# Industrial/voltaic#58, doc 123 §5: run Kani over what `voltaic build --kani`
# exports from tests/refine/.
#
# For every program there, build it with `--kani`. A program with no `pub`
# refined function exports nothing and is skipped. Each one that does becomes
# a scratch crate whose `src/main.rs` is the generated Rust, and
# `cargo kani -Z function-contracts` checks every `#[kani::proof_for_contract]`
# harness in it. Function contracts are unstable in Kani, which is why this
# runs nightly and gates nothing.
#
# Needs: a built `target/debug/voltaic`, Z3 (`z3` on PATH or VOLTAIC_SOLVER),
# and `cargo kani` (`cargo install --locked kani-verifier && cargo kani setup`).
set -euo pipefail

cd "$(dirname "$0")/.."
root=$(pwd)
voltaic="$root/target/debug/voltaic"
scratch="${KANI_SCRATCH:-$root/target/kani-nightly}"
rm -rf "$scratch"
mkdir -p "$scratch"

checked=0
failed=()
for source in tests/refine/*.vlt; do
    stem=$(basename "$source" .vlt)
    crate="$scratch/$stem"
    mkdir -p "$crate/src"
    "$voltaic" build "$source" --plain --kani -o "$crate/src/main.rs"
    if ! grep -q '^mod __vlt_kani' "$crate/src/main.rs"; then
        echo "kani-nightly: $stem exports nothing, skipped"
        continue
    fi
    cat >"$crate/Cargo.toml" <<EOF
[package]
name = "kani_$stem"
version = "0.0.0"
edition = "2024"
publish = false

[workspace]

[lints.rust]
unexpected_cfgs = { level = "warn", check-cfg = ["cfg(kani)"] }
EOF
    checked=$((checked + 1))
    echo "kani-nightly: $stem"
    if ! (cd "$crate" && cargo kani -Z function-contracts); then
        failed+=("$stem")
    fi
done

if [ "$checked" -eq 0 ]; then
    echo "kani-nightly: tests/refine/ exported nothing, so nothing was checked" >&2
    exit 1
fi
if [ "${#failed[@]}" -gt 0 ]; then
    echo "kani-nightly: Kani refuted or could not check: ${failed[*]}" >&2
    exit 1
fi
echo "kani-nightly: $checked program(s) checked"
