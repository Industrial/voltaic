//! Erasure: a higher-kinded class and its instances never reach the `.vrs`,
//! and the comments above them do.
//!
//! Plan 105 leaf-instances (`docs/103 - 105 - Specialised Classes.md` §3.4 and
//! §4). A higher-kinded class has no Rust counterpart and its instances are
//! read as lowering oracles, so `analyse_at` removes both from the `Program`
//! before the emitter sees it. Doc 02 §10.1 makes comments trivia that must
//! reach the generated file, so an erased item's leading comments move to the
//! next emitted item; only its attributes — the `voltaic::lowering` one among
//! them — are dropped, because an attribute belongs to the item it was written on.
//!
//! The fixture is a file under `tests/erasure/` with its expected `.vrs` beside
//! it. `VOLTAIC_UPDATE=1` rewrites the expectation and then fails, so a changed
//! expectation is always reviewed.

use std::path::{Path, PathBuf};

use voltaic_driver::{Lowering, analyse, check, emit_file, erase};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/erasure")
    .join(format!("{name}.vlt.md"))
}

fn emitted(path: &Path) -> String {
  let label = path
    .file_name()
    .expect("a fixture has a name")
    .to_string_lossy();
  match emit_file(path, &label) {
    Ok(out) => out.rust,
    Err(diagnostics) => panic!("{} should build: {diagnostics:#?}", path.display()),
  }
}

#[test]
fn the_emitted_rust_matches_its_expectation() {
  let source = fixture("commented_instance");
  let expected_path = voltaic_lexer::replace_suffix(&source, "vrs");
  let actual = emitted(&source);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &actual).expect("should write the expectation");
    panic!(
      "rewrote {} — review the diff rather than absorbing it",
      expected_path.display()
    );
  }
  let expected = read_page(&expected_path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
  assert_eq!(actual, expected, "the erased program's Rust changed");
}

#[test]
fn no_trait_or_impl_reaches_the_rust() {
  let rust = emitted(&fixture("commented_instance"));
  for absent in ["trait", "impl", "Monad", "voltaic::lowering"] {
    assert!(
      !rust.contains(absent),
      "`{absent}` reached the generated Rust:\n{rust}"
    );
  }
}

#[test]
fn every_comment_above_an_erased_item_survives() {
  let path = fixture("commented_instance");
  let source = read_page(&path).expect("should read the fixture");
  let rust = emitted(&path);
  for line in source.lines().filter_map(|l| l.strip_prefix("-- ")) {
    assert!(
      rust.contains(line),
      "the comment {line:?} was dropped:\n{rust}"
    );
  }
}

#[test]
fn the_erased_program_compiles() {
  let path = fixture("commented_instance");
  let source = read_page(&path).expect("should read the fixture");
  let outcome = check(&path, &source).expect("voltaic check should run");
  assert!(
    !outcome.failed,
    "rustc rejected the erased program: {:#?}",
    outcome.diagnostics
  );
}

/// The table leaf-specialise reads: one row per higher-kinded instance, keyed
/// by constructor, with its lowering, its `pure` and its remaining arguments.
#[test]
fn each_instance_is_read_into_the_table() {
  let source = read_page(fixture("commented_instance")).expect("should read");
  let mut program = parse_source(&source).expect("the fixture should parse");
  let analysis = analyse(&mut program);
  assert!(
    analysis.open.is_empty(),
    "nothing here is refused: {:#?}",
    analysis.open
  );

  let rows: Vec<(&str, &str, Vec<String>)> = analysis
    .instances
    .iter()
    .map(|o| (o.class.as_str(), o.constructor.as_str(), o.rest.clone()))
    .collect();
  assert_eq!(
    rows,
    vec![
      ("Monad", "Option", Vec::new()),
      ("Monad", "Result", vec!["E".to_string()])
    ]
  );

  assert_eq!(analysis.instances[0].lowering, Lowering::Statement);
  match &analysis.instances[1].lowering {
    Lowering::Closure(method) => assert_eq!(method.text, "and_then"),
    other => panic!("`Result`'s instance is closure form, not {other:?}"),
  }
  for oracle in &analysis.instances {
    let pure = oracle.pure.as_ref().expect("both instances write a `pure`");
    assert_eq!(pure.param, "a");
  }
}

/// `class Scale t` applies no parameter, so it is not higher-kinded and erasure
/// leaves the program it is in exactly as it was.
#[test]
fn an_ordinary_class_is_not_erased() {
  let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../examples/receiver.vlt.md");
  let source = read_page(&path).expect("should read examples/receiver.vlt.md");
  let program = parse_source(&source).expect("the example should parse");
  let mut erased = program.clone();
  erase(&mut erased);
  assert_eq!(erased, program);
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
