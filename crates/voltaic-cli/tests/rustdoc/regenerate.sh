#!/usr/bin/env bash
# Regenerates probe.json, the rustdoc JSON `sig_import.rs` reads, from probe/.
#
# Needs the nightly devenv.nix pins, named by VOLTAIC_RUSTDOC_TOOLCHAIN (the
# devenv shell sets it). The output is trimmed to the probe crate's own items:
# the standard library's paths and the blanket and auto-trait impls rustdoc adds
# to every type are dropped, and so are the absolute store paths of the
# external crates, so the fixture is small and the same on every machine.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
toolchain="${VOLTAIC_RUSTDOC_TOOLCHAIN:?set VOLTAIC_RUSTDOC_TOOLCHAIN to the pinned nightly (the devenv shell does)}"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

(
    cd "$here/probe"
    unset RUSTC_WRAPPER
    RUSTC="$toolchain/bin/rustc" RUSTDOC="$toolchain/bin/rustdoc" \
        "$toolchain/bin/cargo" rustdoc --quiet --lib --target-dir "$scratch" \
        -- -Z unstable-options --output-format json
    rm -f Cargo.lock
)

jq --sort-keys '
  .index |= with_entries(select(
    .value.crate_id == 0
    and ((.value.inner.impl // null) == null
      or ((.value.inner.impl.blanket_impl == null) and (.value.inner.impl.is_synthetic | not)))))
  | .paths |= with_entries(select(.value.crate_id == 0
      or ((.value.path | join("::")) as $p
        | ["core::option::Option", "core::result::Result", "alloc::string::String",
           "alloc::vec::Vec", "alloc::boxed::Box", "std::path::Path", "core::convert::From",
           "core::iter::traits::iterator::Iterator"] | index($p) != null)))
  | .external_crates |= with_entries(.value.path = "")
  | .target.target_features = []
' "$scratch/doc/probe.json" >"$here/probe.json"

# The repository formats JSON, so write it the way `treefmt --fail-on-change` expects.
treefmt "$here/probe.json" >/dev/null
