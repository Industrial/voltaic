#!/usr/bin/env bash
# Checks, with `tsc --strict`, the TypeScript `voltaic ts` prints.
#
# Industrial/voltaic#56. `cargo test -p voltaic-ts` compares each fixture's
# output as text; this is the half that needs a TypeScript toolchain:
#
#   1. every golden output, crates/voltaic-ts/tests/golden/*.ts, under
#      `tsc --strict` (the guard prelude is inside each one);
#   2. every decode check, crates/voltaic-ts/tests/decode/*.check.ts, compiled
#      the same way and then run with node: each runs the generated guards over
#      JSON in serde's default encoding and throws if one answers wrongly.
#
# It FAILS when tsc or node is missing rather than skipping: a check that passes
# without running reads as green (AGENTS.md, "Known tooling gotchas").
#
# The devenv shell has both. Outside it, point TSC and NODE at binaries:
#
#   TSC="$(nix build nixpkgs#typescript --no-link --print-out-paths)/bin/tsc" scripts/ts-check.sh
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
crate="$root/crates/voltaic-ts"
tsc="${TSC:-tsc}"
node="${NODE:-node}"

for tool in "$tsc" "$node"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "error: '$tool' not found; ts-check needs tsc and node." >&2
        echo "       Install them, or point TSC and NODE at the binaries; the header of this script has a one-liner." >&2
        exit 1
    fi
done

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

goldens=("$crate"/tests/golden/*.ts)
checks=("$crate"/tests/decode/*.check.ts)

# ES2015 is the floor the output states (docs/TYPESCRIPT.md): the prelude uses
# `Number.isSafeInteger` and `Array.from`. CommonJS so node runs the result
# without a package.json.
export VOLTAIC_TS_ROUNDTRIP="$crate/tests/roundtrip"

"$tsc" --strict --target es2015 --module commonjs --outDir "$work" --rootDir "$crate/tests" \
    "${goldens[@]}" "${checks[@]}"

for check in "${checks[@]}"; do
    name="$(basename "$check" .ts)"
    "$node" "$work/decode/$name.js"
done

echo "ts-check: ${#goldens[@]} golden outputs pass tsc --strict, ${#checks[@]} decode checks ran"
