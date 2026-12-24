//! Both spellings of #506 and #507 parse to one tree (doc 139 §3.2, §4.2).
//!
//! In the 4.0 window the parser reads `&&`, `||`, `!` and the backslash lambda
//! as 3.x wrote them, and `and`, `or`, `not` and the bare lambda as 4.0 writes
//! them, and builds the same nodes from each, which is what keeps the generated
//! Rust byte-identical. Each pair under `tests/both_spellings/` spells one
//! program both ways and must parse to the same tree, spans aside. The lambda
//! pair also holds row 8 of doc 139 §4.1, an ascription to an arrow type, which
//! the slot scan must leave an ascription.

use std::path::PathBuf;
use voltaic_ast::Program;

fn parsed(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/both_spellings")
    .join(name);
  let source = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let source = voltaic_lexer::voltaic_text(&path, source);
  voltaic_parser::parse_source(&source)
    .unwrap_or_else(|e| panic!("{} should parse: {e:?}", path.display()))
}

/// A tree's debug form with every span blanked: the named `span` fields, and
/// the bare span a `Wildcard` pattern carries.
fn without_spans(program: &Program) -> String {
  let text = format!("{:?}", program.items);
  blanked(&blanked(&text, "span: ("), "Wildcard((")
}

fn blanked(text: &str, marker: &str) -> String {
  let mut out = String::with_capacity(text.len());
  let mut rest = text;
  while let Some(at) = rest.find(marker) {
    out.push_str(&rest[..at]);
    out.push_str(marker);
    out.push('_');
    rest = &rest[at + marker.len()..];
    match rest.find(')') {
      Some(close) => rest = &rest[close..],
      None => break,
    }
  }
  out.push_str(rest);
  out
}

fn same_tree(old: &str, new: &str) {
  let before = without_spans(&parsed(old));
  let after = without_spans(&parsed(new));
  assert_eq!(before, after, "{old} and {new} should parse to one tree");
}

#[test]
fn the_boolean_words_parse_as_the_symbols() {
  same_tree("words_3x.vlt.md", "words_40.vlt.md");
}

#[test]
fn a_bare_lambda_parses_as_the_backslash_lambda() {
  same_tree("lambda_3x.vlt.md", "lambda_40.vlt.md");
}

#[test]
fn an_ascription_to_an_arrow_type_stays_an_ascription() {
  let tree = without_spans(&parsed("lambda_40.vlt.md"));
  assert!(
    tree.contains("Ascribe { inner: Ident(Ident { text: \"twice\", span: (_) }), ty: TypeExpr { text: \"fn(u32) -> u32\""),
    "row 8 is an ascription:\n{tree}"
  );
}
