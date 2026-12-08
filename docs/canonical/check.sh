#!/usr/bin/env bash
# The canonical-layout gate (Industrial/voltaic#21, #118).
#
# 1. `canonical.vlt` is a fixed point of `voltaic fmt`.
# 2. `variants.vlt` is what `make_variants.py` writes from it, and formats to
#    `canonical.vlt` byte for byte.
#
#     docs/canonical/check.sh
set -euo pipefail

cd "$(dirname "$0")/../.."

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

fmt() { cargo run -q -p voltaic-cli -- fmt "$@"; }

fmt --check docs/canonical/canonical.vlt

python3 docs/canonical/make_variants.py --check

cp docs/canonical/variants.vlt "$work/variants.vlt"
fmt "$work/variants.vlt"
if ! cmp -s "$work/variants.vlt" docs/canonical/canonical.vlt; then
    diff -u docs/canonical/canonical.vlt "$work/variants.vlt" >&2 || true
    echo "error: variants.vlt does not format to canonical.vlt." >&2
    exit 1
fi
echo "canonical corpus: ok"
