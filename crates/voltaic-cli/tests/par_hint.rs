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

/// Run `voltaic check --hints par <args>` on a lint case, and answer its
/// stdout and stderr with the case's path replaced by its name.
fn check_with_hints(name: &str, extra: &[&str]) -> (String, String) {
  let path = case(name);
  let out = std::process::Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("check")
    .args(["--hints", "par", "--plain"])
    .args(extra)
    .arg(&path)
    .output()
    .expect("should run the voltaic binary");
  assert!(
    out.status.success(),
    "a hint is not fatal, so `check --hints par` must succeed on {name}: {}",
    String::from_utf8_lossy(&out.stderr)
  );
  let shown = path.display().to_string();
  let clean = |bytes: &[u8]| String::from_utf8_lossy(bytes).replace(&shown, name);
  (clean(&out.stdout), clean(&out.stderr))
}

/// Compare `actual` with the file beside the case, or rewrite that file under
/// `VOLTAIC_UPDATE`, failing so the change is reviewed.
fn expect_beside(name: &str, ext: &str, actual: &str) {
  let expected_path = support::beside(&case(name), ext);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, actual).expect("should write the expectation");
    panic!(
      "rewrote {}; re-run without VOLTAIC_UPDATE",
      expected_path.display()
    );
  }
  assert_eq!(
    actual,
    read(&expected_path),
    "{} differs",
    expected_path.display()
  );
}

#[test]
fn check_with_hints_par_lists_the_eligible_site() {
  if support::skip_without_rustc("check_with_hints_par_lists_the_eligible_site") {
    return;
  }
  let (stdout, stderr) = check_with_hints("par_eligible.vlt.md", &[]);
  assert!(
    stdout.is_empty(),
    "a diagnostic belongs on stderr: {stdout}"
  );
  expect_beside("par_eligible.vlt.md", "hints", &stderr);
}

#[test]
fn check_with_hints_par_reports_the_site_in_json() {
  if support::skip_without_rustc("check_with_hints_par_reports_the_site_in_json") {
    return;
  }
  let (stdout, _) = check_with_hints("par_eligible.vlt.md", &["--json"]);
  assert!(
    stdout.contains("VLT1007"),
    "the JSON report carries the hint: {stdout}"
  );
  expect_beside("par_eligible.vlt.md", "hints.json", &stdout);
}

#[test]
fn check_with_hints_par_is_silent_where_nothing_is_eligible() {
  if support::skip_without_rustc("check_with_hints_par_is_silent_where_nothing_is_eligible") {
    return;
  }
  for name in ["par_io.vlt.md", "par_rc.vlt.md", "par_trivial.vlt.md"] {
    let (stdout, stderr) = check_with_hints(name, &[]);
    assert!(
      stdout.is_empty() && stderr.is_empty(),
      "{name}: {stdout}{stderr}"
    );
  }
}
