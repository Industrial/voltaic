#!/usr/bin/env bash
# Checks, with Lean 4, the models `voltaic lean` emits and the proofs in this repository.
#
# Industrial/voltaic#65 and #67. `cargo test -p voltaic-lean` compares each
# fixture's model as text; this is the half that needs a Lean toolchain:
#
#   1. the prelude, crates/voltaic-lean/prelude/Voltaic.lean
#   2. every golden model, crates/voltaic-lean/tests/model/*.lean
#   3. every proof file, crates/*/proofs/*.lean
#
# Proof files may import one another and the models. They are checked in
# whatever order works: each pass compiles the files whose imports are already
# built, and the run fails when a pass builds nothing.
#
# It is in the push gate, and CI's `lean` job runs it: the devenv shell pins
# `pkgs.lean4`, and CI builds the same package from the nixpkgs revision in
# devenv.lock. It FAILS when Lean is missing rather than skipping: a check that
# passes without running reads as green (AGENTS.md, "Known tooling gotchas").
#
# Only core Lean is needed, no Mathlib, so the whole run takes seconds. Outside
# the shell, point LEAN at a binary:
#
#   LEAN="$(nix build nixpkgs#lean4 --no-link --print-out-paths)/bin/lean" scripts/lean-check.sh
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
crate="$root/crates/voltaic-lean"
lean="${LEAN:-lean}"

if ! command -v "$lean" >/dev/null 2>&1; then
    echo "error: Lean 4 not found (looked for '$lean')." >&2
    echo "       Install it, or point LEAN at the binary; the header of this script has a one-liner." >&2
    exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cp "$crate/prelude/Voltaic.lean" "$work/"
cp "$crate"/tests/model/*.lean "$work/"
cp "$root"/crates/*/proofs/*.lean "$work/"
cd "$work"

# The devenv shell exports an LD_LIBRARY_PATH whose libstdc++ is older than the
# one a nixpkgs Lean links against, and Lean then fails to start.
check() {
    env -u LD_LIBRARY_PATH LEAN_PATH=. "$lean" "$@"
}

check -o Voltaic.olean Voltaic.lean

models=0
for model in "$crate"/tests/model/*.lean; do
    name="$(basename "$model" .lean)"
    check -o "$name.olean" "$name.lean"
    models=$((models + 1))
done

pending=()
for proof in "$root"/crates/*/proofs/*.lean; do
    pending+=("$(basename "$proof" .lean)")
done
proofs=${#pending[@]}

while [ "${#pending[@]}" -gt 0 ]; do
    waiting=()
    for name in "${pending[@]}"; do
        if check -o "$name.olean" "$name.lean" >"$name.log" 2>&1; then
            :
        else
            waiting+=("$name")
        fi
    done
    if [ "${#waiting[@]}" -eq "${#pending[@]}" ]; then
        for name in "${waiting[@]}"; do
            echo "error: $name.lean does not check:" >&2
            cat "$name.log" >&2
        done
        exit 1
    fi
    pending=("${waiting[@]}")
done

echo "lean-check: the prelude, $models models and $proofs proof files check"
