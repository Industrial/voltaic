//! The `hatch` rewrite, #524 (doc 141 §5.5): `union`, `extern` blocks,
//! `static` and every `unsafe` move into `rust` blocks holding the Rust the
//! compiler already emitted for them.
//!
//! `migrate4/hatch/unsafe.vlt.md` has one of each construct plus an exported
//! `extern "C"` function, which stays; `unsafe.migrated.vlt.md` is the
//! expected text. `raw.vlt.md` reads through a raw pointer twice: by `*p`,
//! which moves with no other change, and by a method call, which is the one
//! named difference: the local whose method the `rust` block calls gains a
//! `mut`.
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails. The library
//! tests run the rewrite by its constant and pass no sidecar; the binary's run
//! compares the sidecars too, and a moved item is no longer one a sidecar
//! lists, so the rewrite names what it moved in `dropped`.

use std::path::{Path, PathBuf};
use std::process::Command;

use voltaic_driver::{HATCH, migrate_text, prose_of};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/hatch")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn hatched(name: &str, migrated: &str) {
  let path = fixture(name);
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[HATCH], no_sidecar);
  assert_eq!(outcome.stopped, None, "the rewrite should pass its gate");
  assert_eq!(outcome.applied, vec!["hatch"]);
  assert_eq!(
    prose_of(&path, &outcome.text),
    prose_of(&path, &page),
    "the prose is untouched"
  );
  let expected = fixture(migrated);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, &outcome.text).expect("should write the expectation");
    panic!("rewrote {}: review it", expected.display());
  }
  assert_eq!(outcome.text, read(&expected));
  let again = migrate_text(&path, &outcome.text, &[HATCH], no_sidecar);
  assert!(
    again.applied.is_empty(),
    "a migrated file is unchanged by a second run"
  );
}

#[test]
fn every_unsafe_construct_moves_into_a_rust_block_and_the_export_stays() {
  hatched("unsafe.vlt.md", "unsafe.migrated.vlt.md");
}

#[test]
fn a_raw_pointer_method_call_gains_only_the_named_mut() {
  hatched("raw.vlt.md", "raw.migrated.vlt.md");
}

fn passes_with_its_sidecar(path: &Path) {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["migrate", "--only", "hatch", "--dry-run", "--json"])
    .arg(path)
    .output()
    .expect("should run the voltaic binary");
  let report: serde_json::Value =
    serde_json::from_slice(&out.stdout).expect("the report should be JSON");
  let entry = &report["files"][0];
  assert!(
    entry.get("refused").is_none(),
    "{}: {}",
    path.display(),
    entry["refused"]
  );
  assert_eq!(entry["rewrites"], serde_json::json!(["hatch"]));
}

#[test]
fn a_moved_item_leaves_the_sidecar_and_the_gate_forgives_exactly_it() {
  passes_with_its_sidecar(&fixture("unsafe.vlt.md"));
}

/// `unsafe_class.vlt.md` and `reachability.vlt.md` are the 3.x text of the
/// examples of those names, kept here as the rewrite's input once the examples
/// themselves moved to the 4.0 spelling (batch 9).
#[test]
fn an_unsafe_class_and_a_union_leave_the_sidecar_with_their_members() {
  passes_with_its_sidecar(&fixture("unsafe_class.vlt.md"));
  passes_with_its_sidecar(&fixture("reachability.vlt.md"));
}

/// #708: a `static` whose type names `Mutex` bare gets an implied
/// `use std::sync::Mutex;`, which the `rust` block it would move into does
/// not. The gate used to resolve the migrated text's names against the file
/// on disk, which still named `Mutex` outside a block, so both sides had the
/// `use` and the page was written without it. It is refused and left as it was.
#[test]
fn a_move_that_loses_an_implied_use_is_refused() {
  let path = fixture("implied.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[HATCH], no_sidecar);
  let stopped = outcome
    .stopped
    .expect("the move changes the Rust, so the gate refuses it");
  assert_eq!(stopped.rewrite, "hatch");
  assert!(
    stopped.refusal.reason.contains("use std::sync::Mutex;"),
    "the refusal names the lost line: {}",
    stopped.refusal.reason
  );
  assert_eq!(outcome.text, page, "a refused page is left as it was");
}
