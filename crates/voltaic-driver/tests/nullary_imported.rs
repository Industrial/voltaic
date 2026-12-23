//! #20 Q2, on the owner's ruling: a bare mention of a nullary name is a call.
//!
//! In one file the emitter already writes `modules()` for a nullary `modules`.
//! An imported name had no arity there, so the mention stayed a value. The
//! driver now reads the arity from the upstream `.vlt.sig` with #558's reader,
//! so a mention of an imported nullary function is a call, and a name whose
//! arity is unknown stays a value. The fixture is `tests/nullary_imported/vlt/`;
//! the expectation is `caller.vrs` beside the source.

use std::path::Path;

#[test]
fn a_bare_mention_of_an_imported_nullary_function_is_a_call() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/nullary_imported/vlt");
  let emitted = voltaic_driver::emit_file(&dir.join("caller.vlt.md"), "caller.vlt.md")
    .unwrap_or_else(|e| panic!("caller.vlt should compile: {e:?}"));
  let expected_path = dir.join("caller.vrs");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &emitted.rust).expect("should write the expectation");
  }
  let expected = std::fs::read_to_string(&expected_path).expect("should read caller.vrs");
  assert_eq!(emitted.rust, expected);
}
