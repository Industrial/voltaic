//! #574: exports in a file that is not the crate root are gathered by the root.
//!
//! `shapes.vlt.sig` carries an `@export <crate> <name>` line for each exported
//! function and class, and the root file's `@!voltaic::export` module lists
//! them as `super::shapes::<name>`. The fixture is `tests/export_across/vlt/`
//! and the expectation is `lib.vrs` beside the root.

use std::path::Path;

#[test]
fn the_root_module_gathers_the_exports_of_a_sibling_file() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/export_across/vlt");
  let emitted = voltaic_driver::emit_file(&dir.join("lib.vlt.md"), "lib.vlt.md")
    .unwrap_or_else(|e| panic!("lib.vlt should compile: {e:?}"));
  let expected_path = dir.join("lib.vrs");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &emitted.rust).expect("should write the expectation");
  }
  let expected = std::fs::read_to_string(&expected_path).expect("should read lib.vrs");
  assert_eq!(emitted.rust, expected);
  assert!(emitted.rust.contains("use super::shapes::Point;"));
  assert!(emitted.rust.contains("use super::shapes::norm;"));
  assert!(emitted.rust.contains("use super::double;"));
}

#[test]
fn the_sibling_sidecar_names_its_exports() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/export_across/vlt");
  let text =
    std::fs::read_to_string(dir.join("shapes.vlt.md.sig")).expect("should read the sidecar");
  assert!(text.lines().any(|l| l == "@export pyo3 Point"), "{text}");
  assert!(text.lines().any(|l| l == "@export pyo3 norm"), "{text}");
}
