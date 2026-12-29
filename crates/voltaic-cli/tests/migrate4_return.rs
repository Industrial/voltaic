//! The `return` rewrite, #526 (doc 141 §7.2, culled by the owner's ruling of
//! 2026-12-28): an early exit becomes a ladder row whose value is the result,
//! with the rest of the body under the row that lets it run, wherever the
//! `return` is in tail position; anywhere else the file is refused with the
//! site's class.
//!
//! The emitted Rust changes (`let … else { return v; }` becomes a `match`), so
//! the rewrite's gate is `Tests`, and this test holds it to behaviour: the
//! fixture and its migration are both compiled with rustc and run, and print
//! the same. `migrate4/return/shapes.vlt.md` is the input and
//! `shapes.migrated.vlt.md` the expected text; `VOLTAIC_UPDATE=1` rewrites it
//! and then fails. The rewrite is not in the default pass, so the test runs it
//! by its constant.

use std::path::{Path, PathBuf};

use voltaic_driver::{RETURN_TAIL, migrate_text, prose_of, voltaic_text};

mod support;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/return")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn names_return(text: &str) -> bool {
  text.lines().any(|line| {
    let trimmed = line.trim();
    if trimmed.starts_with("--") {
      return false;
    }
    trimmed == "return"
      || trimmed.starts_with("return ")
      || trimmed.contains(" return ")
      || trimmed.ends_with(" return")
  })
}

#[test]
fn every_tail_position_return_becomes_the_result() {
  let path = fixture("shapes.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[RETURN_TAIL], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["return"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture("shapes.migrated.vlt.md");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let code = voltaic_text(&path, outcome.text.clone());
  assert!(!names_return(&code), "no `return` is left in the code");
  let again = migrate_text(&path, &outcome.text, &[RETURN_TAIL], no_sidecar);
  assert!(
    again.applied.is_empty() && again.stopped.is_none(),
    "a migrated file is unchanged by a second run"
  );
}

#[test]
fn the_migrated_program_prints_what_the_original_did() {
  if support::skip_without_rustc("the_migrated_program_prints_what_the_original_did") {
    return;
  }
  let before = support::transpile_path(&fixture("shapes.vlt.md")).run();
  // rustc names the crate after the file, and `shapes.migrated` is not a name.
  let dir = std::env::temp_dir().join(format!("voltaic-return-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let copy = dir.join("shapes_migrated.vlt.md");
  std::fs::copy(fixture("shapes.migrated.vlt.md"), &copy).expect("should copy the migration");
  let after = support::transpile_path(&copy).run();
  std::fs::remove_dir_all(&dir).ok();
  assert_eq!(before, after);
  assert!(!before.is_empty(), "the fixture prints its results");
}

/// Each fixture holds one site no shape reaches, and the refusal names its
/// line and its class; the page is left as it was.
#[test]
fn a_return_out_of_tail_position_refuses_the_file_with_its_class() {
  let cases = [
    ("loop.vlt.md", 12, "out of a loop"),
    ("binding.vlt.md", 10, "a binding's value"),
    ("fallthrough.vlt.md", 11, "falls through"),
    ("nested.vlt.md", 12, "shape C"),
    ("guard_typed.vlt.md", 8, "a guard binding"),
  ];
  for (name, line, class) in cases {
    let path = fixture(name);
    let page = read(&path);
    let outcome = migrate_text(&path, &page, &[RETURN_TAIL], no_sidecar);
    let stopped = outcome
      .stopped
      .unwrap_or_else(|| panic!("{name}: the rewrite should refuse"));
    assert_eq!(stopped.rewrite, "return", "{name}");
    assert_eq!(
      stopped.refusal.line,
      Some(line),
      "{name}: {}",
      stopped.refusal.reason
    );
    assert!(
      stopped.refusal.reason.starts_with("manual: 1 `return`")
        && stopped.refusal.reason.contains(class),
      "{name}: {}",
      stopped.refusal.reason
    );
    assert_eq!(outcome.text, page, "{name}: the page is left as it was");
  }
}
