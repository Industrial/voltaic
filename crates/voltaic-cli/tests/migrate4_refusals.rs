//! The refusals the whole-corpus dry run classed `open` (#505), each either
//! rewritten now with the Rust unchanged or refused as manual by name.
//!
//! Rewritten, each beside its expected `.migrated.vlt.md`:
//!
//! - `record/operands.vlt.md`: a construction followed by `and`, and a ladder
//!   as a field's value;
//! - `arrow_type/bracketed.vlt.md`: `Box (dyn Fn() -> v)` keeps its brackets,
//!   and a `rust` block is left as it is;
//! - `dotted/hole_call.vlt.md`: a path glued to its argument in a string hole;
//! - `macro_call/multi_line.vlt.md`: a last argument that runs onto the lines
//!   below, an indented block and a braced construction;
//! - `newtype/one_error.vlt.md`: an `errors` block whose `data` publishes a
//!   field row the block did not, run by the binary so the sidecar is gated;
//! - `dotted/manifest/app.vlt.md`: a head named by a `Cargo.toml` with no
//!   `Cargo.lock` beside it, run by the binary in a scratch workspace.
//!
//! - `unbuilt/same_diagnostics.vlt.md`: a file that does not compile, held to
//!   its diagnostics rather than to Rust; `unbuilt/other_diagnostics.vlt.md` is
//!   one whose diagnostic the rewrite changes, and is refused.
//!
//! Refused as manual: `dotted/unknown_head.vlt.md`, `lambda/typed_tuple.vlt.md`,
//! `lambda/newline_print.vlt.md` and `headers/class_below.vlt.md`.
//!
//! `VOLTAIC_UPDATE=1` rewrites the expected texts and then fails, so a changed
//! expectation is reviewed rather than absorbed.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

use voltaic_driver::{Outcome, migrate_text, prose_of, selected};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// The library run does not compare sidecars; that is the binary's.
fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn run_over(rewrite: &str, name: &str) -> (String, Outcome) {
  let path = fixture(name);
  let page = read(&path);
  let rewrites = selected(Some(rewrite), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  (page, outcome)
}

fn expect(name: &str, actual: &str) {
  let expected = fixture(&name.replace(".vlt.md", ".migrated.vlt.md"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, actual).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(actual, read(&expected), "{name}");
}

/// The rewrite passes its gate, the page becomes its expected text with the
/// prose untouched, and a second run changes nothing.
fn rewritten(rewrite: &str, name: &str) {
  let (page, outcome) = run_over(rewrite, name);
  assert_eq!(outcome.stopped, None, "{name}");
  assert_eq!(outcome.applied, vec![rewrite], "{name}");
  assert_eq!(
    prose_of(&fixture(name), &outcome.text),
    prose_of(&fixture(name), &page),
    "{name}: the prose is untouched"
  );
  expect(name, &outcome.text);
  let rewrites = selected(Some(rewrite), None).expect("the rewrite is registered");
  let again = migrate_text(&fixture(name), &outcome.text, &rewrites, no_sidecar);
  assert_eq!(again.text, outcome.text, "{name}: a fixpoint");
}

/// The rewrite refuses the file as manual, with `needle` in the reason, and
/// leaves it as it was.
fn refused(rewrite: &str, name: &str, needle: &str) {
  let (page, outcome) = run_over(rewrite, name);
  let stopped = outcome.stopped.expect("the file is refused");
  assert_eq!(stopped.rewrite, rewrite, "{name}");
  let reason = &stopped.refusal.reason;
  assert!(reason.starts_with("manual:"), "{name}: {reason}");
  assert!(reason.contains(needle), "{name}: {reason}");
  assert!(
    stopped.refusal.line.is_some(),
    "{name}: the refusal names a line"
  );
  assert_eq!(
    outcome.text, page,
    "{name}: a refused file is left as it was"
  );
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!(
    "voltaic-migrate4-refusals-{tag}-{}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  dir
}

fn voltaic(args: &[&str], dir: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

#[test]
fn a_construction_beside_and_and_a_ladder_field_are_labelled() {
  rewritten("record", "record/operands.vlt.md");
}

#[test]
fn a_bracketed_trait_object_keeps_its_brackets_and_rust_is_left_alone() {
  rewritten("arrow_type", "arrow_type/bracketed.vlt.md");
}

#[test]
fn a_path_glued_to_its_argument_in_a_hole_gains_a_space() {
  rewritten("dotted", "dotted/hole_call.vlt.md");
}

#[test]
fn a_last_argument_below_the_call_is_respelled() {
  rewritten("macro_call", "macro_call/multi_line.vlt.md");
}

#[test]
fn an_unresolved_head_is_refused_as_manual() {
  refused("dotted", "dotted/unknown_head.vlt.md", "`kin`");
}

#[test]
fn a_typed_tuple_parameter_is_refused_as_manual() {
  refused(
    "lambda",
    "lambda/typed_tuple.vlt.md",
    "typed tuple parameter",
  );
}

#[test]
fn a_newline_less_print_is_refused_as_manual() {
  refused("lambda", "lambda/newline_print.vlt.md", "print!");
}

#[test]
fn an_instance_of_a_class_declared_below_its_type_is_refused_as_manual() {
  refused(
    "headers",
    "headers/class_below.vlt.md",
    "declared below its type",
  );
}

/// The binary gates the sidecar too: the field row the merged `data` publishes
/// is forgiven, and nothing else.
#[test]
fn an_errors_block_becomes_data_with_its_sidecar_gated() {
  let dir = scratch("one-error");
  std::fs::copy(
    fixture("newtype/one_error.vlt.md"),
    dir.join("one_error.vlt.md"),
  )
  .expect("should copy the fixture");
  let out = voltaic(&["migrate", "--only", "newtype", "one_error.vlt.md"], &dir);
  let stdout = String::from_utf8_lossy(&out.stdout);
  assert!(out.status.success(), "{stdout}");
  expect(
    "newtype/one_error.vlt.md",
    &read(&dir.join("one_error.vlt.md")),
  );
  std::fs::remove_dir_all(&dir).ok();
}

/// A workspace never built has no `Cargo.lock`; the manifest above the page
/// names `kin`, so `kin.port` resolves and the rewrite goes through.
#[test]
fn a_head_a_manifest_names_resolves_without_a_lock() {
  let dir = scratch("manifest");
  std::fs::copy(
    fixture("dotted/manifest/app.vlt.md"),
    dir.join("app.vlt.md"),
  )
  .expect("should copy the fixture");
  std::fs::copy(
    fixture("dotted/manifest/manifest.toml"),
    dir.join("Cargo.toml"),
  )
  .expect("should copy the manifest");
  let out = voltaic(&["migrate", "--only", "dotted", "app.vlt.md"], &dir);
  let stdout = String::from_utf8_lossy(&out.stdout);
  assert!(out.status.success(), "{stdout}");
  let migrated = read(&dir.join("app.vlt.md"));
  assert!(
    migrated.contains("listen text = kin.port text"),
    "{migrated}"
  );
  std::fs::remove_dir_all(&dir).ok();
}

/// An original that does not compile is held to its diagnostics: the migrated
/// file reports the same ones, so the macro call is respelled.
#[test]
fn a_file_that_does_not_compile_migrates_when_its_diagnostics_are_kept() {
  rewritten("macro_call", "unbuilt/same_diagnostics.vlt.md");
}

/// A diagnostic the rewrite changes, here a byte range in its message, refuses
/// the file, and the reason still reads as the original not compiling.
#[test]
fn a_file_whose_diagnostics_change_is_refused() {
  let name = "unbuilt/other_diagnostics.vlt.md";
  let (page, outcome) = run_over("words", name);
  let stopped = outcome.stopped.expect("the file is refused");
  assert_eq!(stopped.rewrite, "words", "{name}");
  let reason = &stopped.refusal.reason;
  assert!(
    reason.starts_with(
      "the original does not compile, and the migrated source reports other diagnostics"
    ),
    "{name}: {reason}"
  );
  assert_eq!(
    outcome.text, page,
    "{name}: a refused file is left as it was"
  );
}
