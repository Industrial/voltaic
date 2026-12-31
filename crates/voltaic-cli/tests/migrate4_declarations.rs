//! The declaration rewrites of batch 5 B (doc 141 §3–§6): `newtype` (#522),
//! `headers` and `given` (#523) and `arrow_type` (#525), each gated as its
//! design says.
//!
//! - `migrate4/<topic>/<case>.vlt.md` holds the 3.x shapes a rewrite takes,
//!   and `<case>.migrated.vlt.md` beside it is its expected text.
//! - `newtype/renamed.vlt.md`, `headers/attributed.vlt.md` and
//!   `given/body_named.vlt.md` are the designs' manual cases, which each
//!   rewrite refuses.
//!
//! `VOLTAIC_UPDATE=1` rewrites the expected text and then fails, so a changed
//! expectation is reviewed rather than absorbed.

use std::path::{Path, PathBuf};
use std::process::Command;

use voltaic_driver::{migrate_text, prose_of, selected};

fn fixture(topic: &str, name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(topic)
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// The library run does not compare sidecars; that is the binary's.
fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

/// Runs `rewrite` over `topic/case.vlt.md` and compares it with its
/// `.migrated.vlt.md`, then checks a second run changes nothing.
fn migrates(rewrite: &str, topic: &str, case: &str) {
  let path = fixture(topic, &format!("{case}.vlt.md"));
  let page = read(&path);
  let rewrites = selected(Some(rewrite), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec![rewrite]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture(topic, &format!("{case}.migrated.vlt.md"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &rewrites, no_sidecar);
  assert_eq!(
    again.text, outcome.text,
    "a migrated file is unchanged by a second run"
  );
  assert!(again.applied.is_empty());
}

/// Runs `rewrite` over a manual case and checks it refuses, naming `needle`.
fn refuses(rewrite: &str, topic: &str, case: &str, needle: &str) {
  let path = fixture(topic, &format!("{case}.vlt.md"));
  let page = read(&path);
  let rewrites = selected(Some(rewrite), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  let stopped = outcome.stopped.expect("the case has no mechanical answer");
  assert_eq!(stopped.rewrite, rewrite);
  assert!(
    stopped.refusal.reason.starts_with("manual:"),
    "{}",
    stopped.refusal.reason
  );
  assert!(
    stopped.refusal.reason.contains(needle),
    "{}",
    stopped.refusal.reason
  );
  assert_eq!(outcome.text, page, "a refused file is left as it was");
}

#[test]
fn newtype_and_errors_become_data_with_the_rust_unchanged() {
  migrates("newtype", "newtype", "declarations");
}

#[test]
fn a_newtype_with_a_differently_named_constructor_is_manual() {
  refuses("newtype", "newtype", "renamed", "would be an enum");
}

#[test]
fn rust_function_types_become_arrows_with_the_rust_unchanged() {
  migrates("arrow_type", "arrow_type", "types");
}

#[test]
fn same_file_instances_move_under_their_types() {
  migrates("headers", "headers", "instances");
}

/// #789, #793: an instance for a type this file does not declare has its home
/// at the top level since #530, so the rewrite deletes the word `instance`
/// and leaves the block where it stands.
#[test]
fn an_instance_for_a_type_declared_elsewhere_loses_the_word() {
  migrates("headers", "headers", "elsewhere");
}

/// #789, #793: the word goes on `instance Monad Option`, and the block that is
/// top-level already, `Monad (Result e)`, is passed over rather than refused.
#[test]
fn instances_for_foreign_constructors_lose_the_word_and_a_top_level_block_stays() {
  migrates("headers", "headers", "constructors");
}

#[test]
fn an_attributed_instance_of_a_class_for_a_type_declared_here_is_manual() {
  refuses("headers", "headers", "attributed", "attribute");
}

/// #698: `headers/reordered.vlt.md` would put the `Display` impl above
/// `Labelled::new`'s, so the Rust would hold the same items in another order.
/// A crossing needs its Rust byte for byte (doc 142 §4.2), so the binary's run
/// refuses the file as manual, `keeps the impl order`, and writes nothing.
#[test]
fn an_instance_whose_move_would_reorder_the_impls_is_manual() {
  let path = fixture("headers", "reordered.vlt.md");
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["migrate", "--only", "headers", "--dry-run", "--json"])
    .arg(&path)
    .output()
    .expect("should run the voltaic binary");
  let report: serde_json::Value =
    serde_json::from_slice(&out.stdout).expect("the report should be JSON");
  let entry = &report["files"][0];
  let refused = entry["refused"].to_string();
  assert!(refused.contains("manual: keeps the impl order"), "{entry}");
  assert_eq!(entry["rewrites"], serde_json::json!([]), "{entry}");
}

#[test]
fn given_becomes_a_clause_a_where_and_synthesis() {
  migrates("given", "given", "signatures");
}

#[test]
fn a_body_that_names_a_type_parameter_is_manual() {
  refuses("given", "given", "body_named", "`U`");
}

/// #523: `given <B, F: FnOnce(A) -> Effect<B, E> + Send + 'static>`, the shape
/// of `run/effect_instance`. The `'static` goes in the `where`, and the gate
/// forgives the synthesized order `<F, B>` because no call names it.
#[test]
fn a_closure_bound_with_a_lifetime_becomes_a_clause_and_a_where() {
  migrates("given", "given", "closure_bound");
}

/// #505: a bound on an inherent block has no 4.0 spelling, so the header stays
/// and the file is refused as manual, not by the Rust that would differ.
#[test]
fn a_bound_on_an_inherent_block_is_manual() {
  refuses("headers", "headers", "bounded_inherent", "inherent block");
}

/// #700: a block already under its type is left where it is. `headers` run over
/// its own output must be a fixed point; moving the block again put the
/// `Display` impl after the memberless `Error` instance.
#[test]
fn a_block_already_under_its_type_stays() {
  let path = fixture("headers", "nested.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("headers"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  assert_eq!(outcome.stopped, None, "nothing to refuse");
  assert_eq!(outcome.text, page, "nothing to move");
}
