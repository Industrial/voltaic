//! #511's two rewrites (doc 140 §5.4), in the order they must run.
//!
//! `migrate4/shadow_inner/inner.vlt.md` holds an inner-scope shadow in each
//! position the 4.0 reading turns into an assignment: a loop body, a guard
//! row (with a same-depth rebinding after it), a closure body and a record
//! shorthand. `inner_shadow_rename` renames each, reading the file as 3.x
//! did; `inner.migrated.vlt.md` is the expected text. The registered
//! `shadow_rename` reads it as 4.0 does and leaves it (#775), renaming only
//! the `mut` rebinding of `assigned.vlt.md`. `nested.vlt.md` shadows a
//! shadow, which one new name cannot keep apart, so it is refused.
//! `migrate4/reassign/assigns.vlt.md` holds every `:=` whose target keeps its
//! meaning spelled `=` (an outer name, a field, a place, `_`), and
//! `reassign_same_depth/same_depth.vlt.md` the shape that does not: a `:=` at
//! the depth its name was bound, which is manual.
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails.

use std::path::{Path, PathBuf};

use voltaic_driver::{migrate_text, prose_of, selected};

fn fixture(dir: &str, name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(dir)
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

/// The rewrite of this name over `dir/name`, which must pass its gate, keep
/// the prose, match `name`'s `.migrated.vlt.md`, and be unchanged by a second
/// run.
fn migrated(rewrite: &str, dir: &str, name: &str) {
  let path = fixture(dir, name);
  let page = read(&path);
  let rewrites = selected(Some(rewrite), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  assert_eq!(
    outcome.stopped, None,
    "{rewrite} should pass its gate on {name}"
  );
  assert_eq!(outcome.applied, vec![rewrite]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture(dir, &name.replace(".vlt.md", ".migrated.vlt.md"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &rewrites, no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}

#[test]
fn every_inner_shadow_is_renamed_with_the_uses_it_reaches() {
  migrated("inner_shadow_rename", "shadow_inner", "inner.vlt.md");
}

/// #775: the registered `shadow_rename` reads an inner-scope `=` the way 4.0
/// does. `inner.vlt.md`'s shadows are all assignments to the compiler that
/// has #511, so it leaves the file as it is; `assigned.vlt.md` keeps the
/// loop's assignment and renames only the `mut` rebinding, which binds in
/// both readings.
#[test]
fn the_registered_shadow_rename_leaves_what_4_0_reads_as_an_assignment() {
  let path = fixture("shadow_inner", "inner.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("shadow_rename"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  assert_eq!(outcome.stopped, None);
  assert_eq!(outcome.text, page);
  migrated("shadow_rename", "shadow_inner", "assigned.vlt.md");
}

#[test]
fn a_shadow_inside_a_shadow_is_refused_at_its_line() {
  let path = fixture("shadow_inner", "nested.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("inner_shadow_rename"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  let stopped = outcome.stopped.expect("the rewrite should refuse");
  assert_eq!(stopped.rewrite, "inner_shadow_rename");
  assert_eq!(stopped.refusal.line, Some(13));
  assert!(stopped.refusal.reason.contains("`n`"));
  assert_eq!(outcome.text, page, "a refused file is left as it was");
}

#[test]
fn every_colon_eq_that_keeps_its_meaning_becomes_eq() {
  migrated("reassign", "reassign", "assigns.vlt.md");
}

#[test]
fn a_colon_eq_at_the_same_depth_is_refused_with_its_fixes() {
  let path = fixture("reassign_same_depth", "same_depth.vlt.md");
  let page = read(&path);
  let rewrites = selected(Some("reassign"), None).expect("the rewrite is registered");
  let outcome = migrate_text(&path, &page, &rewrites, no_sidecar);
  let stopped = outcome.stopped.expect("the rewrite should refuse");
  assert_eq!(stopped.rewrite, "reassign");
  assert_eq!(stopped.refusal.line, Some(13));
  assert!(stopped.refusal.reason.contains("same depth"));
  assert!(stopped.refusal.reason.contains("move the assignment"));
  assert_eq!(outcome.text, page, "a refused file is left as it was");
}
