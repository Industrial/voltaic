//! One test per row of doc 142 §3.3's commutation table (batch 6 C): each runs
//! the pair over its fixture in both orders and shows whether the order matters.
//!
//! The stated order must always pass its gates with both rewrites applied. The
//! reverse is then either refused, or writes a different text, which is a row
//! whose order matters; or it writes the same text, which is a row whose order is
//! the review's and not the result's (doc 139 §2.2 says as much of `words` and
//! `bang_call`), and the test pins that, so a change that makes the order matter
//! is seen here first.
//!
//! The run itself now refuses a rewrite after a later one has changed the file
//! (`migrate4_order.rs`), so the reverse order here is two separate library runs, the
//! one route with no ledger between them; `shadow_rename_before_reassign` also shows
//! the single run's refusal.
//!
//! The fixtures are `migrate4/commute/<row>.vlt.md`, each saying in its prose what
//! the order protects; `propagate` then `propagate_default` reads `propagate`'s own
//! fixture. Every row has a test: `shadow_rename` then `return` and
//! `propagate` then `return` were the last two (#505), since `return` is outside
//! the default pass and is run by `--only`.

use std::path::{Path, PathBuf};

use voltaic_driver::{
  DEFAULT_PASS, GateShape, OUTSIDE_THE_PASS, Outcome, Rewrite, migrate_text, shaped,
};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// The library run compares no sidecars; the dry run's binary does.
fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn named(name: &str) -> Rewrite {
  *DEFAULT_PASS
    .iter()
    .chain(OUTSIDE_THE_PASS.iter())
    .find(|rewrite| rewrite.name == name)
    .unwrap_or_else(|| panic!("no rewrite is named {name}"))
}

/// `then` alone, and `first` alone over what it wrote: the reverse order as two
/// separate library runs with no ledger between them. One run in that order, or two
/// invocations of the binary, is refused instead (`migrate4_order.rs`); this asks what
/// the rewrites themselves would write, which is what the table records.
fn reversed(path: &Path, page: &str, first: &str, then: &str) -> Outcome {
  let earlier = migrate_text(path, page, &[named(then)], no_sidecar);
  if earlier.stopped.is_some() {
    return earlier;
  }
  let mut later = migrate_text(path, &earlier.text, &[named(first)], no_sidecar);
  let mut applied = earlier.applied;
  applied.append(&mut later.applied);
  later.applied = applied;
  later
}

/// The pair over `name` in the stated order, then in the reverse one.
fn both_orders(name: &str, first: &str, then: &str) -> (Outcome, Outcome) {
  let path = fixture(name);
  let page = read(&path);
  let stated = migrate_text(&path, &page, &[named(first), named(then)], no_sidecar);
  let reversed = reversed(&path, &page, first, then);
  assert_eq!(
    stated.stopped, None,
    "{name}: {first} then {then} passes its gates"
  );
  (stated, reversed)
}

/// The stated order applies `applied`, and the reverse writes the same text.
fn commutes(name: &str, first: &str, then: &str, applied: &[&str]) {
  let (stated, reversed) = both_orders(name, first, then);
  assert_eq!(stated.applied, applied, "{name}");
  assert_eq!(reversed.stopped, None, "{name}: {then} then {first}");
  assert_eq!(
    stated.text, reversed.text,
    "{name}: the order is the review's, not the result's"
  );
}

/// Both orders pass, and write different texts: the order matters.
fn differs(name: &str, first: &str, then: &str) -> (String, String) {
  let (stated, reversed) = both_orders(name, first, then);
  assert_eq!(stated.applied, [first, then], "{name}");
  assert_ne!(stated.text, reversed.text, "{name}: the order matters");
  (stated.text, reversed.text)
}

#[test]
fn shadow_rename_before_reassign() {
  commutes(
    "commute/shadow_reassign.vlt.md",
    "shadow_rename",
    "reassign",
    &["shadow_rename", "reassign"],
  );
  let (stated, _) = both_orders(
    "commute/shadow_reassign.vlt.md",
    "shadow_rename",
    "reassign",
  );
  assert!(
    stated.text.contains("    best = n * 3"),
    "the loop still assigns `best`"
  );
  assert!(
    stated.text.contains("    mut best_inner = n * 2"),
    "the guard's binding is renamed"
  );
  let path = fixture("commute/shadow_reassign.vlt.md");
  let one_run = migrate_text(
    &path,
    &read(&path),
    &[named("reassign"), named("shadow_rename")],
    no_sidecar,
  );
  let stopped = one_run
    .stopped
    .expect("one run in the reverse order is refused");
  assert_eq!(stopped.rewrite, "shadow_rename");
  assert!(
    stopped.refusal.reason.starts_with("out of order")
      && stopped.refusal.reason.contains("`reassign`"),
    "{}",
    stopped.refusal.reason
  );
  assert_eq!(one_run.applied, ["reassign"]);
}

#[test]
fn shadow_rename_before_continue() {
  commutes(
    "commute/shadow_continue.vlt.md",
    "shadow_rename",
    "continue",
    &["shadow_rename", "continue"],
  );
}

/// The shadow is at the outer `label`'s depth until `return` moves it, so run
/// first `shadow_rename` renames nothing and the moved binding keeps `mut`;
/// run after, it renames the moved binding. The order matters, and both texts
/// build: the stated one keeps `mut label`, which `mut` then cannot delete.
#[test]
fn shadow_rename_before_return() {
  let (stated, reversed) = both_orders("commute/shadow_return.vlt.md", "shadow_rename", "return");
  assert_eq!(stated.applied, ["return"]);
  assert!(
    stated
      .text
      .contains("  | found is Some n =\n    mut label = n * 2"),
    "{}",
    stated.text
  );
  assert_eq!(reversed.stopped, None);
  assert!(
    reversed.text.contains("    mut label_inner = n * 2"),
    "{}",
    reversed.text
  );
}

#[test]
fn propagate_before_return() {
  commutes(
    "commute/propagate_return.vlt.md",
    "propagate",
    "return",
    &["propagate", "return"],
  );
}

#[test]
fn reassign_before_mut() {
  commutes(
    "commute/reassign_mut.vlt.md",
    "reassign",
    "mut",
    &["reassign", "mut"],
  );
}

/// Run after `borrow`, `mut` sees no written `&mut` and keeps `mut ys`, which is
/// the conservative reading the row asks for. Run first, it deletes `mut` while
/// the `&mut` is still written, and `borrow` then deletes that too: the result
/// still builds to the same Rust, because the inferred `&mut` makes `ys` mutable
/// again, but it is a different text, so the order matters.
#[test]
fn borrow_before_mut() {
  let (stated, reversed) = both_orders("commute/borrow_mut.vlt.md", "borrow", "mut");
  assert_eq!(stated.applied, ["borrow"]);
  assert!(
    stated.text.contains("  mut ys : Vec i64"),
    "the binding keeps its `mut`"
  );
  assert!(stated.text.contains("  grow $ ys"));
  assert_eq!(reversed.stopped, None);
  assert!(reversed.text.contains("  ys : Vec i64"));
  assert!(!reversed.text.contains("  mut ys"));
}

#[test]
fn macro_call_before_bang_call() {
  let (stated, reversed) = differs("commute/macro_bang.vlt.md", "macro_call", "bang_call");
  assert!(stated.contains("  assert $ xs.is_empty!"));
  assert!(reversed.contains("  assert xs.is_empty!"));
}

#[test]
fn macro_call_before_lambda() {
  let (stated, reversed) = both_orders("lambda/macro_first.vlt.md", "macro_call", "lambda");
  assert_eq!(stated.applied, ["macro_call", "lambda"]);
  let stopped = reversed
    .stopped
    .expect("lambda first refuses the macro call it meets");
  assert_eq!(stopped.rewrite, "lambda");
}

#[test]
fn words_before_bang_call() {
  commutes(
    "commute/words_bang.vlt.md",
    "words",
    "bang_call",
    &["words", "bang_call"],
  );
}

/// Within `words`: a test before `||` is bracketed before the `||` becomes `or`.
/// The unbracketed spelling, `head is None or s > 2`, does not build at all: after
/// `is`, `or` continues the pattern, and the compiler refuses it (`VLT0170`,
/// `ui/or_after_is`). So the gate shows the order: the bracketed text is the same
/// program, and the respelling without the brackets is no program.
#[test]
fn words_brackets_before_it_respells_or() {
  let path = fixture("words/test_before_or.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[named("words")], no_sidecar);
  assert_eq!(outcome.stopped, None);
  assert!(outcome.text.contains("(head is None) or s > 2"));
  let before = voltaic_driver::voltaic_text(&path, page.clone());
  let bracketed = voltaic_driver::voltaic_text(&path, outcome.text.clone());
  let naive = bracketed.replace("(head is None) or", "head is None or");
  assert_ne!(naive, bracketed);
  assert!(shaped(GateShape::Identical, &[], &[], &path, &before, &bracketed).passed());
  assert!(
    !shaped(GateShape::Identical, &[], &[], &path, &before, &naive).passed(),
    "unbracketed, the `or` is read into the pattern"
  );
}

#[test]
fn words_before_continue() {
  commutes(
    "commute/words_continue.vlt.md",
    "words",
    "continue",
    &["words", "continue"],
  );
}

#[test]
fn bang_call_before_dotted() {
  commutes(
    "commute/bang_dotted.vlt.md",
    "bang_call",
    "dotted",
    &["bang_call", "dotted"],
  );
}

#[test]
fn newtype_before_headers() {
  commutes(
    "commute/newtype_headers.vlt.md",
    "newtype",
    "headers",
    &["newtype", "headers"],
  );
}

/// `arrow_type` respells types, not bounds: `given` writes the bound's arrow
/// itself, so the bound is respelled once whichever runs first.
#[test]
fn arrow_type_before_given() {
  commutes(
    "commute/arrow_given.vlt.md",
    "arrow_type",
    "given",
    &["given"],
  );
}

#[test]
fn lambda_before_with() {
  commutes(
    "commute/lambda_with.vlt.md",
    "lambda",
    "with",
    &["lambda", "with"],
  );
}

/// Run first, `propagate_default` reads the 3.x file as 4.0 and deletes the `?` of
/// `(parse a)?`, which 4.0 supplies and 3.x does not. `propagate` then finds a file
/// rustc rejects as much read either way, cannot tell which it was written for, and
/// writes nothing, so the `Result` that `kept` tests is never marked with `~` and 4.0
/// propagates it: the order matters.
#[test]
fn propagate_before_propagate_default() {
  let (stated, reversed) = differs("propagate/calls.vlt.md", "propagate", "propagate_default");
  assert!(
    !stated.contains("@!voltaic::propagate"),
    "the attribute is gone"
  );
  assert!(stated.contains("r = ~parse a"), "{stated}");
  assert!(
    !reversed.contains("~parse a"),
    "the kept value is not marked: {reversed}"
  );
}

/// `headers` deletes the word where the header stands, and `dotted` respells
/// its path in either order, so a full run leaves no `::` for batch 10's
/// refusal to find (#505, #523).
#[test]
fn dotted_before_headers() {
  commutes(
    "commute/dotted_headers.vlt.md",
    "dotted",
    "headers",
    &["dotted", "headers"],
  );
  let (stated, _) = both_orders("commute/dotted_headers.vlt.md", "dotted", "headers");
  assert!(
    stated.text.contains("\nstd.fmt.Display Meters\n"),
    "{}",
    stated.text
  );
  let code = stated.text.split("```voltaic").nth(1).unwrap_or_default();
  assert!(!code.contains("::"), "{code}");
}
