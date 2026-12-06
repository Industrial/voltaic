//! The formatter's two tree rewrites keep the Rust the same
//! (Industrial/voltaic#122).
//!
//! F5 prints `g (h x)` as `g $ h x` and E4 prints `.len xs` as `xs.len ()`.
//! Each re-parses to a different tree, so the formatter's own tests cannot
//! show the program is unchanged by comparing trees. This file does it the way
//! that matters: every fixture pair under `crates/voltaic-fmt/tests/fmt/rewrites/`
//! — one per rewrite, and one per position where a rewrite would change the
//! program and so is not made — lowers to byte-identical Rust from its input
//! and from its `.canonical.vlt`. It lives here rather than beside the fixtures
//! because it needs the emitter, which `voltaic-fmt` does not depend on.
//!
//! The emitter alone runs, without the driver's passes, so a fixture holds no
//! construct that needs one.

use std::path::PathBuf;

fn fixtures() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../voltaic-fmt/tests/fmt/rewrites")
}

/// The Rust the emitter writes for one fixture file.
fn rust_of(name: &str) -> String {
  let path = fixtures().join(name);
  let source =
    std::fs::read_to_string(&path).unwrap_or_else(|_| panic!("{} should exist", path.display()));
  let program = voltaic_parser::parse_source(&source)
    .unwrap_or_else(|e| panic!("{} should parse: {e:?}", path.display()));
  voltaic_emit::emit(&program)
}

#[test]
fn each_rewrite_lowers_to_the_same_rust() {
  let mut checked = 0;
  for entry in std::fs::read_dir(fixtures()).expect("the fixture directory should exist") {
    let path = entry.expect("should read an entry").path();
    let Some(name) = path.file_name().and_then(|n| n.to_str()) else {
      continue;
    };
    let Some(stem) = name.strip_suffix(".vlt") else {
      continue;
    };
    if stem.ends_with(".canonical") {
      continue;
    }
    assert_eq!(
      rust_of(name),
      rust_of(&format!("{stem}.canonical.vlt")),
      "{name} and its canonical form lower to different Rust"
    );
    checked += 1;
  }
  assert!(
    checked >= 17,
    "only {checked} fixture pairs were checked, which is fewer than exist"
  );
}
