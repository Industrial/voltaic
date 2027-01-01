//! The `words` and `lambda` rewrites of #506 and #507 (doc 139 §3.4, §4.4),
//! each run alone over its fixtures in `tests/migrate4/words/` and
//! `tests/migrate4/lambda/` through the framework's gated run. Neither is
//! registered here: the integrator places them in the default pass in doc 142
//! §3's order, so these tests name the rewrite constants directly.
//!
//! A fixture `<name>.vlt.md` with a `<name>.migrated.vlt.md` beside it must
//! become exactly that text, pass its strict identity gate, and keep its prose;
//! a fixture with no expected text must be refused, naming the rewrite.

use std::path::{Path, PathBuf};

use voltaic_driver::{LAMBDA, Outcome, Rewrite, WORDS, migrate_text, prose_of};

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// The library run compares no sidecars; the binary's tests do that.
fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

fn run_over(name: &str, rewrite: Rewrite) -> (String, Outcome) {
  let path = fixture(name);
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[rewrite], no_sidecar);
  (page, outcome)
}

fn migrates(name: &str, rewrite: Rewrite) {
  let (page, outcome) = run_over(name, rewrite);
  assert_eq!(outcome.stopped, None, "{name}");
  assert_eq!(outcome.applied, vec![rewrite.name], "{name}");
  let expected = name.replace(".vlt.md", ".migrated.vlt.md");
  assert_eq!(outcome.text, read(&fixture(&expected)), "{name}");
  assert_eq!(
    prose_of(&fixture(name), &outcome.text),
    prose_of(&fixture(name), &page),
    "{name}: the prose is untouched"
  );
}

fn refuses(name: &str, rewrite: Rewrite, reason: &str) {
  let (page, outcome) = run_over(name, rewrite);
  let stopped = outcome.stopped.expect("the rewrite refuses");
  assert_eq!(stopped.rewrite, rewrite.name, "{name}");
  assert!(
    stopped.refusal.reason.contains(reason),
    "{name}: {}",
    stopped.refusal.reason
  );
  assert_eq!(
    outcome.text, page,
    "{name}: a refused file is left as it was"
  );
}

/// A migrated file is unchanged by a second run: every rewrite must be
/// idempotent, since `migrate` runs the whole pass over a file already 4.0.
fn idempotent(name: &str, rewrite: Rewrite) {
  let expected = name.replace(".vlt.md", ".migrated.vlt.md");
  let (page, outcome) = run_over(&expected, rewrite);
  assert_eq!(outcome.stopped, None, "{expected}");
  assert!(outcome.applied.is_empty(), "{expected}");
  assert_eq!(outcome.text, page, "{expected}");
}

#[test]
fn words_respells_the_boolean_symbols() {
  migrates("words/symbols.vlt.md", WORDS);
  idempotent("words/symbols.vlt.md", WORDS);
}

#[test]
fn words_brackets_a_pattern_test_before_or() {
  migrates("words/test_before_or.vlt.md", WORDS);
  idempotent("words/test_before_or.vlt.md", WORDS);
}

/// #505: a `!` glued after a keyword is a method call, `s.with!`, and is left
/// alone, where it was once respelled `s.withnot`.
#[test]
fn words_leaves_a_call_of_a_method_named_for_a_keyword() {
  migrates("words/keyword_methods.vlt.md", WORDS);
  idempotent("words/keyword_methods.vlt.md", WORDS);
}

#[test]
fn words_refuses_a_name_it_cannot_rename_identically() {
  refuses("words/named_not.vlt.md", WORDS, "rename it by hand");
}

#[test]
fn lambda_deletes_the_backslash_and_brackets_a_typed_parameter() {
  migrates("lambda/plain.vlt.md", LAMBDA);
  idempotent("lambda/plain.vlt.md", LAMBDA);
}

#[test]
fn lambda_refuses_a_file_whose_macro_arguments_are_not_yet_rewritten() {
  refuses(
    "lambda/macro_first.vlt.md",
    LAMBDA,
    "`macro_call` runs before `lambda`",
  );
}

/// Both rewrites in doc 139 §8's order, `words` then `lambda`, over one file
/// that needs each: they commute with each other, and the result gates.
#[test]
fn words_then_lambda_over_one_file() {
  let path = fixture("lambda/plain.vlt.md");
  let page = read(&path);
  let outcome = migrate_text(&path, &page, &[WORDS, LAMBDA], no_sidecar);
  assert_eq!(outcome.stopped, None);
  assert_eq!(outcome.text, read(&fixture("lambda/plain.migrated.vlt.md")));
}
