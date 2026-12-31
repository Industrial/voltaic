//! The implied-subject spelling of a refined parameter, Industrial/voltaic#554
//! on the owner's #321 row 11c ruling.
//!
//! Inside a parameter's `where`, a bare lower-case name that is not a
//! parameter of the equation, and is not applied as a function, is a member of
//! the refined parameter: `(xs where len > 0)` is read as
//! `(xs where xs.len > 0)`. The parser rewrites it as it reads the head, so
//! every later stage sees only the spelled-out form. The two fixtures under
//! `tests/implied_subject/` spell the same program both ways and must parse to
//! the same tree, spans aside.

use std::path::PathBuf;
use voltaic_ast::{Expr, Item, Program};

fn parsed(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/implied_subject")
    .join(name);
  let source = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let source = voltaic_lexer::voltaic_text(&path, source);
  voltaic_parser::parse_source(&source)
    .unwrap_or_else(|e| panic!("{} should parse: {e:?}", path.display()))
}

/// Every refinement's predicate, in order.
fn predicates(program: &Program) -> Vec<&Expr> {
  let mut found = Vec::new();
  for item in &program.items {
    if let Item::Fn(f) = item {
      for clause in &f.clauses {
        for refinement in &clause.refinements {
          found.push(&refinement.predicate);
        }
      }
    }
  }
  found
}

/// A predicate's debug form with every span blanked.
fn without_spans(e: &Expr) -> String {
  let text = format!("{e:?}");
  let mut out = String::with_capacity(text.len());
  let mut rest = text.as_str();
  while let Some(at) = rest.find("span: (") {
    out.push_str(&rest[..at]);
    out.push_str("span: _");
    rest = &rest[at + "span: (".len()..];
    match rest.find(')') {
      Some(close) => rest = &rest[close + 1..],
      None => break,
    }
  }
  out.push_str(rest);
  out
}

#[test]
fn both_spellings_parse_to_the_same_predicates() {
  let implied = parsed("implied.vlt.md");
  let named = parsed("named.vlt.md");
  let left: Vec<String> = predicates(&implied)
    .into_iter()
    .map(without_spans)
    .collect();
  let right: Vec<String> = predicates(&named).into_iter().map(without_spans).collect();
  assert_eq!(left.len(), 2, "both fixtures refine two parameters");
  assert_eq!(left, right);
}

/// A parameter, a function's name in call position and an upper-case constant
/// keep their meaning: only `n` is refined in `fill`, and nothing there is
/// rewritten.
#[test]
fn a_parameter_a_callee_and_a_constant_are_not_members() {
  let implied = parsed("implied.vlt.md");
  let fill = without_spans(predicates(&implied)[0]);
  assert!(!fill.contains("Field"), "{fill}");
}

/// Voltaic 4 writes a no-argument call with `!`, `len!` included (#509, Q7 of
/// doc 138 §6.2): a bare `len!` in the `where` is the member call `xs.len!`.
#[test]
fn a_bare_bang_call_is_a_member_call() {
  let implied = parsed("implied_call.vlt.md");
  let found = predicates(&implied);
  assert_eq!(found.len(), 1);
  let shown = without_spans(found[0]);
  assert_eq!(
    shown
      .matches("Dot { recv: Ident(Ident { text: \"xs\"")
      .count(),
    2,
    "both `len!` should be `xs.len()`: {shown}"
  );
  assert!(!shown.contains("MacroCall"), "{shown}");
}
