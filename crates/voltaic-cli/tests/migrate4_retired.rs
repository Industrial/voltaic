//! Each spelling batch 10 refuses (doc 142 §9 OQ5, doc 138 batch row C), as
//! a `retired_*` fixture under `tests/migrate4/retired/`: the 3.x page is
//! refused by the compiler's entry point, `voltaic migrate`'s 4.0 rewrites
//! turn it into `<name>.migrated.vlt.md`, and that text is accepted.
//!
//! The refusal is a check after parsing that the migrator never runs, so the
//! fixture is read here and nowhere else: `voltaic_driver::parse_at` is the
//! entry point every build, check and sidecar reads a file through.
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails.

use std::path::{Path, PathBuf};

use voltaic_diag::Code;
use voltaic_driver::{CONTINUE_GUARD, DEFAULT_PASS, RETURN_TAIL, Rewrite, migrate_text, prose_of};
use voltaic_parser::ParseFailure;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/migrate4/retired")
    .join(name)
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_sidecar(_: &Path, _: &str) -> Result<String, String> {
  Ok(String::new())
}

/// The retired spellings in a page: those its parse refuses, and the
/// propagation attribute, which is refused after the file's analysis.
fn refused(path: &Path, page: &str) -> Vec<String> {
  let text = voltaic_driver::voltaic_text(path, page.to_string());
  match voltaic_driver::parse_at(path, &text) {
    Err(ParseFailure::Parse(errors)) => errors
      .into_iter()
      .filter(|e| e.code == Code::RetiredSpelling)
      .map(|e| e.message)
      .collect(),
    Err(other) => panic!("{}: does not lex: {other:?}", path.display()),
    Ok(mut program) => {
      let _ = voltaic_driver::analyse_at(&mut program, path);
      voltaic_driver::propagation_refusals(path, &text, &program)
        .into_iter()
        .map(|d| d.message)
        .collect()
    }
  }
}

fn retires(name: &str, wanted: &str, rewrites: &[Rewrite]) {
  let path = fixture(&format!("{name}.vlt.md"));
  let page = read(&path);
  let before = refused(&path, &page);
  assert!(
    before.iter().any(|m| m.contains(wanted)),
    "{name}: the 3.x page is refused with `{wanted}`; got {before:?}"
  );
  let outcome = migrate_text(&path, &page, rewrites, no_sidecar);
  assert_eq!(
    outcome.stopped, None,
    "{name}: every rewrite passes its gate"
  );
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
  assert_eq!(outcome.text, read(&expected), "{name}");
  let after = refused(&expected, &outcome.text);
  assert!(
    after.is_empty(),
    "{name}: the migrated page is accepted; got {after:?}"
  );
}

#[test]
fn retired_logical_operators() {
  retires("retired_logical_operators", "`&&` is retired", DEFAULT_PASS);
}

#[test]
fn retired_backslash_lambda() {
  retires(
    "retired_backslash_lambda",
    "the backslash is retired",
    DEFAULT_PASS,
  );
}

#[test]
fn retired_empty_call() {
  retires(
    "retired_empty_call",
    "`()` as an empty argument list",
    DEFAULT_PASS,
  );
}

#[test]
fn retired_bare_empty_call() {
  retires(
    "retired_bare_empty_call",
    "`()` as an empty argument list",
    DEFAULT_PASS,
  );
}

#[test]
fn retired_must() {
  retires("retired_must", "a bare `.must` is retired", DEFAULT_PASS);
}

fn sources(dir: &Path, found: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    let name = path.to_string_lossy();
    if path.is_dir() {
      sources(&path, found);
    } else if name.ends_with(".vlt") || name.ends_with(".vlt.md") {
      found.push(path);
    }
  }
}

/// #509's third criterion: no `()` call remains in `examples/` or in the
/// compiler's crates. Each source is read through `parse_at`, the entry point
/// that refuses `f ()`, and none may be refused for it (doc 139 §6.6).
#[test]
fn no_empty_argument_list_remains_in_the_examples_or_the_crates() {
  let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../..");
  let mut found = Vec::new();
  sources(&root.join("examples"), &mut found);
  for entry in std::fs::read_dir(root.join("crates"))
    .expect("should list the crates")
    .flatten()
  {
    sources(&entry.path().join("vlt"), &mut found);
  }
  assert!(
    found.len() > 100,
    "should find the sources, found {}",
    found.len()
  );
  let mut calls = Vec::new();
  for path in &found {
    let text = voltaic_driver::voltaic_text(path, read(path));
    if let Err(ParseFailure::Parse(errors)) = voltaic_driver::parse_at(path, &text) {
      for e in errors {
        if e.message.contains("`()` as an empty argument list") {
          calls.push(format!("{}: {:?}", path.display(), e.span));
        }
      }
    }
  }
  assert!(calls.is_empty(), "`f ()` remains:\n{}", calls.join("\n"));
}

#[test]
fn retired_bang_macro() {
  retires(
    "retired_bang_macro",
    "`name! \\->` is retired",
    DEFAULT_PASS,
  );
}

#[test]
fn retired_colon_equals() {
  retires("retired_colon_equals", "`:=` is retired", DEFAULT_PASS);
}

#[test]
fn retired_double_colon() {
  retires("retired_double_colon", "`::` is retired", DEFAULT_PASS);
}

#[test]
fn retired_propagate_attribute() {
  retires(
    "retired_propagate_attribute",
    "delete the attribute",
    DEFAULT_PASS,
  );
}

#[test]
fn retired_newtype() {
  retires("retired_newtype", "`newtype` is retired", DEFAULT_PASS);
}

#[test]
fn retired_errors() {
  retires("retired_errors", "`errors` is retired", DEFAULT_PASS);
}

#[test]
fn retired_hatch_words() {
  retires("retired_hatch_words", "`unsafe` is retired", DEFAULT_PASS);
}

#[test]
fn retired_fn_type() {
  retires("retired_fn_type", "`fn(…)` is retired", DEFAULT_PASS);
}

#[test]
fn retired_with() {
  retires("retired_with", "`with` is retired", DEFAULT_PASS);
}

#[test]
fn retired_move() {
  retires("retired_move", "`move` is inferred", DEFAULT_PASS);
}

#[test]
fn retired_written_question() {
  retires("retired_written_question", "delete `?`", DEFAULT_PASS);
}

#[test]
fn retired_continue() {
  let rewrites: Vec<Rewrite> = DEFAULT_PASS
    .iter()
    .copied()
    .chain([CONTINUE_GUARD])
    .collect();
  retires("retired_continue", "`continue` is removed", &rewrites);
}

#[test]
fn retired_return() {
  let rewrites: Vec<Rewrite> = DEFAULT_PASS
    .iter()
    .copied()
    .chain([CONTINUE_GUARD, RETURN_TAIL])
    .collect();
  retires("retired_return", "`return` is removed", &rewrites);
}

#[test]
fn retired_braced_record() {
  retires(
    "retired_braced_record",
    "a record built with braces is retired",
    DEFAULT_PASS,
  );
}
