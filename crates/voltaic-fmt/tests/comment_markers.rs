//! A line comment keeps the marker it was written with.
//!
//! `---` is a line comment whose text begins with a dash, and the lexer stores
//! its text as `- …` exactly as it stores `-- - …`. The printer used to put a
//! space after every `--`, so `---` came back as `-- -` above a class, an
//! instance, a `data` declaration, a function and a statement alike
//! (Industrial/voltaic#95). The comment's span tells the two spellings apart.

use std::path::PathBuf;

fn fixtures() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/fmt")
}

/// The fixture's source and its formatted form.
fn formatted(stem: &str) -> (String, String) {
  let path = fixtures().join(format!("{stem}.vlt"));
  let source =
    std::fs::read_to_string(&path).unwrap_or_else(|_| panic!("{} should exist", path.display()));
  let program = voltaic_parser::parse_source(&source)
    .unwrap_or_else(|e| panic!("{} should parse: {e:?}", path.display()));
  let printed = voltaic_fmt::format(&program, &source);
  (source, printed)
}

#[test]
fn every_comment_reaches_its_canonical_form() {
  let (_, printed) = formatted("comment_markers");
  let path = fixtures().join("comment_markers.canonical.vlt");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &printed).expect("should write the expectation");
    panic!("updated {} — review the diff", path.display());
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_else(|_| {
    panic!(
      "{} is missing; run with VOLTAIC_UPDATE=1 to create it",
      path.display()
    )
  });
  assert_eq!(
    printed,
    expected,
    "the output differs from {}",
    path.display()
  );
}

/// The fixture is already canonical, so formatting it must not change a byte:
/// every `---`, `-- -` and `-----` line comes back as it was written.
#[test]
fn every_comment_marker_is_kept_byte_for_byte() {
  let (source, printed) = formatted("comment_markers");
  for (before, after) in source.lines().zip(printed.lines()) {
    assert_eq!(before, after, "a comment line was rewritten");
  }
  assert_eq!(source, printed, "formatting a canonical file changed it");
}

#[test]
fn formatting_is_idempotent() {
  let (_, once) = formatted("comment_markers");
  let reparsed = voltaic_parser::parse_source(&once).expect("should re-parse");
  let twice = voltaic_fmt::format(&reparsed, &once);
  assert_eq!(once, twice, "formatting a comment is not idempotent");
}
