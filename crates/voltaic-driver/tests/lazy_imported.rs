//! #576: a `@lazy` binding used from another file is read through its cell.
//!
//! The sidecar of the file that declares the binding carries an `@lazy <name>`
//! line, and the importing file's driver reads it and marks the import, so the
//! emitter writes `&*primes` for a value use there, as it does beside the
//! declaration (doc 116 section 8). The fixture is `tests/lazy_imported/vlt/`,
//! and the expectation is `user.vrs` beside the source.

use std::path::Path;

#[test]
fn an_imported_lazy_binding_is_read_through_its_cell() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/lazy_imported/vlt");
  let emitted = voltaic_driver::emit_file(&dir.join("user.vlt.md"), "user.vlt.md")
    .unwrap_or_else(|e| panic!("user.vlt should compile: {e:?}"));
  let expected_path = dir.join("user.vrs");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &emitted.rust).expect("should write the expectation");
  }
  let expected = std::fs::read_to_string(&expected_path).expect("should read user.vrs");
  assert_eq!(emitted.rust, expected);
  assert!(emitted.rust.contains("(&*primes).to_vec()"));
}

#[test]
fn the_sidecar_names_the_lazy_binding() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/lazy_imported/vlt");
  let text =
    std::fs::read_to_string(dir.join("table.vlt.md.sig")).expect("should read the sidecar");
  assert!(text.lines().any(|l| l == "@lazy primes"), "{text}");
}
