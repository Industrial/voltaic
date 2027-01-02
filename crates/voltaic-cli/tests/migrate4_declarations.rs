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

/// #523: the plain headers lose the word where they stand, and a `given`
/// header and an attributed inherent block move under their types.
#[test]
fn same_file_instances_lose_the_word_or_move_under_their_types() {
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

/// #523: a `given` header moves under its type, and the attribute is why this
/// one stays: `Describe` is this file's class, and the parser refuses an
/// attributed block of such a class under its type (`VLT0148`).
#[test]
fn an_attributed_given_instance_of_a_class_this_file_declares_is_manual() {
  refuses("headers", "headers", "attributed", "attribute");
}

/// #523: an attributed instance loses the word where it stands, and the
/// parser passes the attribute to the `impl`.
#[test]
fn an_attributed_instance_loses_the_word_with_its_attribute() {
  migrates("headers", "headers", "attributed_foreign");
}

/// #523, the owner's ruling of 2027-01-01: `headers/reordered.vlt.md` would
/// have put the `Display` impl above `Labelled::new`'s under its type, which
/// #698 refused. The block may stand where the header stood, so the word goes
/// there and the impls keep their order.
#[test]
fn an_instance_after_a_member_of_its_type_loses_the_word_where_it_stands() {
  migrates("headers", "headers", "reordered");
}

/// #523, the owner's ruling of 2027-01-01: the class is below the type, which a
/// block under the type could not read, so the word goes where the header stands.
#[test]
fn an_instance_of_a_class_declared_below_its_type_loses_the_word() {
  migrates("headers", "headers", "class_below");
}

/// #523: `Bifunctor (Tagged t)` fills a kinded class of this file with a type
/// this file declares, partly applied, so the word goes and the block stays
/// at the top level, which the parser reads as the instance it was.
#[test]
fn an_instance_of_a_kinded_class_over_a_partly_applied_type_loses_the_word() {
  migrates("headers", "headers", "applied");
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

/// #505: a ` : given <` in a string literal, which never closes on its line, is
/// not a signature; the rewrite used to refuse `given_retired.vlt.md` itself for
/// one.
#[test]
fn a_given_inside_a_string_is_left_and_the_signature_rewritten() {
  migrates("given", "given", "quoted");
}

/// #505: a bound on an inherent block has no 4.0 spelling, so the header stays
/// and the file is refused as manual, not by the Rust that would differ.
#[test]
fn a_bound_on_an_inherent_block_is_manual() {
  refuses("headers", "headers", "bounded_inherent", "inherent block");
}

/// #523: an `instance` header inside a function body is refused by `retired`,
/// and `headers` reaches only the top level, so it names the local one as manual
/// rather than leaving a file that no longer builds.
#[test]
fn an_instance_in_a_function_body_is_manual() {
  refuses("headers", "headers", "local", "function body");
}

/// #700: a block already under its type is left where it is; moving it again
/// put the `Display` impl after the memberless `Error` instance. #523: the
/// `Error` instance loses the word where it stands, as its header alone.
#[test]
fn a_block_already_under_its_type_stays_and_a_memberless_instance_loses_the_word() {
  migrates("headers", "headers", "nested");
}
