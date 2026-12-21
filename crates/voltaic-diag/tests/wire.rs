//! The shared `--json` and MCP diagnostic shape (Industrial/voltaic#38,
//! `docs/JSON_OUTPUT.md`), through the crate's public API.

use voltaic_diag::{Code, Diagnostic, Severity, WIRE_FIELDS, WIRE_SCHEMA, wire};

fn fixture() -> String {
  let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/wire/two_lines.txt");
  std::fs::read_to_string(&path).expect("the fixture should be readable")
}

fn diagnostic(source: &str, span: (usize, usize), severity: Severity) -> Diagnostic {
  Diagnostic {
    code: Code::ExpectedToken.into(),
    severity,
    message: "expected `=`".to_string(),
    span,
    related: Vec::new(),
    notes: vec!["a note".to_string()],
    help: None,
    path: "a.vlt".to_string(),
    source: source.to_string(),
  }
}

#[test]
fn a_span_becomes_one_based_lines_and_character_columns() {
  let source = fixture();
  let start = source.find("b").expect("the second line");
  let found = wire(&diagnostic(&source, (start, start + 1), Severity::Error));
  assert_eq!((found.line, found.column), (2, 3));
  assert_eq!((found.end_line, found.end_column), (2, 4));
  assert_eq!(found.severity, "error");
  assert_eq!(found.code, Code::ExpectedToken.text());
  assert_eq!(found.path, "a.vlt");
  assert_eq!(found.notes, vec!["a note".to_string()]);
  assert_eq!(found.help, None);
}

#[test]
fn a_warning_says_so() {
  let source = fixture();
  let found = wire(&diagnostic(&source, (0, 2), Severity::Warning));
  assert_eq!(found.severity, "warning");
  assert_eq!((found.line, found.column), (1, 1));
}

#[test]
fn the_schema_is_version_one_with_ten_fields() {
  assert_eq!(WIRE_SCHEMA, 1);
  assert_eq!(WIRE_FIELDS.len(), 10);
}
