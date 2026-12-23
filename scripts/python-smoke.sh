#!/usr/bin/env bash
# Builds tests/python_smoke/lib.vlt.md into a PyO3 module and imports it from real
# Python (#575). Needs network (crates.io) and `nix`; it is opt-in, not a gate.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cp "$root/tests/python_smoke/Cargo.toml" "$root/tests/python_smoke/pyproject.toml" "$root/tests/python_smoke/check.py" "$work/"
mkdir "$work/src"
cp "$root/tests/python_smoke/lib.vlt.md" "$work/lib.vlt.md"
(cd "$root" && cargo run --quiet -p voltaic-cli -- build "$work/lib.vlt.md")
cp "$work/lib.vrs" "$work/src/lib.rs"

cd "$work"
nix shell nixpkgs#python3 nixpkgs#maturin --command bash -euo pipefail -c '
  python3 -m venv .venv
  . .venv/bin/activate
  maturin develop
  python3 check.py
'
