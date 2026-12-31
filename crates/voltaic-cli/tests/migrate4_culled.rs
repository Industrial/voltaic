//! The three rewrites of the constructs #536's census removed
//! (`docs/CONSTRUCT_CENSUS.md`, `docs/DECLINED.md`): `operator` writes each use
//! of a declared operator as the call it lowered to and deletes the
//! declaration, `synonym` writes each pattern synonym out where it is used and
//! deletes it, and `over` writes the assignment through the place. Each is gated
//! on byte-identical Rust. The fourth construct, broadcasting, has no rewrite;
//! `over`'s walk names each broadcast as a manual site instead.
//!
//! The fixtures are `migrate4/culled/<name>.vlt.md`, copies of the examples the
//! constructs had, and `<name>.migrated.vlt.md` the expected text.
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails.

use std::path::{Path, PathBuf};

use voltaic_driver::{
  OPERATOR_CALL, OVER_ASSIGN, Rewrite, SYNONYM_INLINED, migrate_text, prose_of,
};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/culled")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn migrates(name: &str, rewrite: Rewrite, gone: &str) {
  let path = fixture(&format!("{name}.vlt.md"));
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[rewrite], no_sidecar);
  assert_eq!(
    outcome.stopped, None,
    "{name}: the rewrite should pass its gate"
  );
  assert_eq!(outcome.applied, vec![rewrite.name]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "{name}: the prose is untouched"
  );
  let expected = fixture(&format!("{name}.migrated.vlt.md"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let code: String = voltaic_driver::voltaic_text(&path, outcome.text.clone());
  assert!(
    !code.lines().any(|line| line.trim_start().starts_with(gone)),
    "{name}: no line of code starts with `{gone}`"
  );
  let again = migrate_text(&path, &outcome.text, &[rewrite], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "{name}: a migrated file is unchanged by a second run"
  );
}

#[test]
fn a_declared_operator_becomes_the_call_it_lowered_to() {
  migrates("operator", OPERATOR_CALL, "infix");
}

#[test]
fn a_pattern_synonym_is_written_out_where_it_is_used() {
  migrates("synonym", SYNONYM_INLINED, "pattern ");
}

/// #505: a binary-pattern synonym is written out unbracketed, since `<<…>>`
/// stands alone; `binary.vlt.md` is `examples/binary_pattern.vlt.md` at 3.1.0.
#[test]
fn a_binary_pattern_synonym_is_written_out_unbracketed() {
  migrates("binary", SYNONYM_INLINED, "pattern ");
}

/// A binary-pattern synonym used where `<<…>>` cannot stand is refused as
/// manual, naming the use's line, and the page is left as it was.
#[test]
fn a_binary_pattern_synonym_inside_another_pattern_is_manual() {
  let path = fixture("binary_nested.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[SYNONYM_INLINED], no_sidecar);
  let stopped = outcome.stopped.expect("the use is refused");
  assert_eq!(stopped.rewrite, "synonym");
  assert!(
    stopped.refusal.reason.starts_with("manual:"),
    "{}",
    stopped.refusal.reason
  );
  assert_eq!(stopped.refusal.line, Some(11));
  assert_eq!(outcome.text, page);
}

#[test]
fn over_becomes_the_assignment_through_the_place() {
  migrates("over", OVER_ASSIGN, "over (");
}

#[test]
fn a_broadcast_is_named_as_manual_and_left_as_written() {
  let path = fixture("broadcast.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[OVER_ASSIGN], no_sidecar);
  assert_eq!(outcome.stopped, None);
  assert_eq!(outcome.text, page, "nothing is rewritten");
  let lines: Vec<Option<usize>> = outcome
    .manual
    .iter()
    .map(|(rewrite, site)| {
      assert_eq!(*rewrite, "over");
      assert!(
        site.reason.starts_with("manual: a broadcast"),
        "{}",
        site.reason
      );
      site.line
    })
    .collect();
  assert_eq!(
    lines,
    [Some(11), Some(14)],
    "one site per broadcast, at its line"
  );
}
