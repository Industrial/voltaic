//! The `par` hint, #528 (doc 141 §8): the lint `VLT1007`, `allow` by
//! default, offers `par` on a sequential list comprehension whose body `par`
//! admits, whose types are known-sendable, and whose body is not trivial.
//!
//! The four cases live in `tests/lint/`, where `lint.rs` holds each to an
//! empty `.stderr`: being `allow`, the hint prints nothing in a build. This
//! file asks `voltaic_driver::par_hints` what it offers on each, given the
//! page's Voltaic text as the language server holds it, and applies
//! the language server's action to the one it offers, `par ` before the `[`,
//! then builds the result with rustc and runs it: the action must give a
//! program that builds and prints what the sequential one did.

use std::path::{Path, PathBuf};

mod support;

fn case(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/lint")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn offered(name: &str) -> Vec<(usize, usize)> {
  let path = case(name);
  voltaic_driver::par_hints(&path, &voltaic_driver::voltaic_text(&path, read(&path)))
}

#[test]
fn an_eligible_comprehension_is_offered_once() {
  let path = case("par_eligible.vlt.md");
  let found = offered("par_eligible.vlt.md");
  assert_eq!(found.len(), 1, "one comprehension, one hint: {found:?}");
  let text = voltaic_driver::voltaic_text(&path, read(&path));
  assert!(
    text[found[0].0..found[0].1].starts_with('['),
    "the hint spans the comprehension, from its `[`"
  );
}

#[test]
fn a_body_with_io_is_not_offered() {
  assert_eq!(offered("par_io.vlt.md"), Vec::new());
}

#[test]
fn an_rc_element_is_not_offered() {
  assert_eq!(offered("par_rc.vlt.md"), Vec::new());
}

#[test]
fn a_trivial_body_over_a_small_range_is_not_offered() {
  assert_eq!(offered("par_trivial.vlt.md"), Vec::new());
}

#[test]
fn the_hint_is_coded_vlt1007() {
  let path = case("par_eligible.vlt.md");
  let found =
    voltaic_driver::par_hint_diagnostics(&path, &voltaic_driver::voltaic_text(&path, read(&path)));
  assert_eq!(found.len(), 1);
  assert_eq!(found[0].code.text(), "VLT1007");
}

#[test]
fn applying_the_action_builds_and_prints_the_same() {
  if support::skip_without_rustc("applying_the_action_builds_and_prints_the_same") {
    return;
  }
  let path = case("par_eligible.vlt.md");
  let page = read(&path);
  let text = voltaic_driver::voltaic_text(&path, page.clone());
  let found = offered("par_eligible.vlt.md");
  // The Voltaic text keeps every code line at the page's line index, so a
  // line and column found in it are the page's too.
  let line = text[..found[0].0].matches('\n').count();
  let column = found[0].0 - text[..found[0].0].rfind('\n').map_or(0, |n| n + 1);
  let mut lines: Vec<String> = page.split('\n').map(str::to_owned).collect();
  lines[line].insert_str(column, "par ");
  let dir = std::env::temp_dir().join(format!("voltaic-par-hint-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let applied = dir.join("par_applied.vlt.md");
  std::fs::write(&applied, lines.join("\n")).expect("should write the applied page");
  assert!(read(&applied).contains("par [score"));
  let parallel = support::transpile_path(&applied).run();
  let sequential = support::transpile_path(&path).run();
  std::fs::remove_dir_all(&dir).ok();
  assert_eq!(parallel, sequential);
}
