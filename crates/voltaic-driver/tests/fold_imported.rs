//! #558: `f a $ b` on an imported, unqualified callee is one call.
//!
//! The emitter knows the arity of a function declared in the same file, and
//! `crate::fold` joins a final `$` argument into its call. An imported name had
//! no arity, so `sum3 n 1 $ n * 2` became `sum3(n, 1)(n * 2)`. The driver now
//! reads the arity from the upstream `.vlt.sig` (or, for a dependency, #45's
//! signatures), so the call is `sum3(n, 1, n * 2)`.
//!
//! The fixture is `tests/fold_imported/vlt/`, a crate's `vlt/` directory, so
//! `import crate::arith::sum3` resolves against `arith.vlt.sig` beside it. The
//! expectation is `caller.vrs` beside the source.

use std::path::Path;

#[test]
fn an_imported_callee_takes_its_final_dollar_argument_in_one_call() {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fold_imported/vlt");
  let emitted = voltaic_driver::emit_file(&dir.join("caller.vlt.md"), "caller.vlt.md")
    .unwrap_or_else(|e| panic!("caller.vlt should compile: {e:?}"));
  let expected_path = dir.join("caller.vrs");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &emitted.rust).expect("should write the expectation");
  }
  let expected = std::fs::read_to_string(&expected_path).expect("should read caller.vrs");
  assert_eq!(emitted.rust, expected);
}
