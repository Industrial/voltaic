//! Plain `do` — no `.method` — parses into `Expr::Do`, doc 103 §5.
//!
//! An integration test rather than a `#[cfg(test)]` module, per
//! `docs/06 - Voltaic Code Architecture.md` §7, and every source is a file
//! under `tests/do_block/`, per AGENTS.md.
//!
//! The parser cannot know which instance a `do` binds through, so every one
//! it builds is `DoForm::Unresolved`; resolving it is the driver's job. What
//! the parser does own is the span: it starts on the `do` keyword and runs to
//! the block's last row, which is what a refusal points at and what the
//! specialiser keys its rewrites by. Like `do .method`'s and every other block
//! expression's, it closes on the layout token that ends the block, so the
//! covered text is compared with its trailing whitespace trimmed.

use std::path::PathBuf;
use voltaic_ast::{Block, ClauseBody, DoForm, Expr, Item, Program};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> String {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/do_block")
    .join(name);
  std::fs::read_to_string(&path)
    .map(|text| voltaic_lexer::voltaic_text(&path, text))
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn body(program: &Program) -> &Block {
  let Item::Fn(f) = &program.items[0] else {
    panic!("the fixture's first item is a function")
  };
  let ClauseBody::Plain(block) = &f.clauses[0].body else {
    panic!("the fixture's body is a plain block")
  };
  block
}

/// Every `Expr::Do` reachable through bindings and `<-` rows, outermost first.
fn dos(block: &Block) -> Vec<&Expr> {
  let mut found = Vec::new();
  for stmt in &block.stmts {
    collect(&stmt.expr, &mut found);
  }
  found
}

fn collect<'a>(e: &'a Expr, into: &mut Vec<&'a Expr>) {
  match e {
    Expr::Do { body, .. } => {
      into.push(e);
      for stmt in &body.stmts {
        collect(&stmt.expr, into);
      }
    }
    Expr::Binding(b) => collect(&b.value, into),
    Expr::Await { value, .. } => collect(value, into),
    _ => {}
  }
}

/// The source text a `do`'s span covers and its row count, after checking
/// the node is unresolved.
fn covered<'a>(src: &'a str, e: &Expr) -> (&'a str, usize) {
  let Expr::Do { body, form, span } = e else {
    panic!("expected an `Expr::Do`, got {e:?}")
  };
  assert_eq!(
    *form,
    DoForm::Unresolved,
    "the parser cannot resolve an instance"
  );
  (src[span.0..span.1].trim_end(), body.stmts.len())
}

/// The fixture's last non-empty line at exactly `indent` spaces, trimmed.
fn last_row(src: &str, indent: usize) -> &str {
  src
    .lines()
    .rev()
    .find(|l| !l.trim().is_empty() && l.len() - l.trim_start().len() == indent)
    .expect("a row at that depth")
    .trim()
}

#[test]
fn a_plain_do_is_one_expression_over_its_rows() {
  let src = fixture("plain.vlt.md");
  let program = parse_source(&src).expect("should parse");
  let block = body(&program);
  assert_eq!(
    block.stmts.len(),
    1,
    "the `do` is the body's only statement"
  );
  let found = dos(block);
  assert_eq!(found.len(), 1);
  let (text, rows) = covered(&src, found[0]);
  assert_eq!(rows, 3, "two `<-` rows and the tail");
  assert!(
    text.starts_with("do\n"),
    "the span starts on the keyword: {text:?}"
  );
  assert!(
    text.ends_with(last_row(&src, 2)),
    "the span ends on the tail row: {text:?}"
  );
  let Expr::Do { body, .. } = found[0] else {
    unreachable!("checked by `covered`")
  };
  assert!(
    matches!(body.stmts[0].expr, Expr::Await { .. }),
    "a `<-` row is the same `Await` node `do .method` uses"
  );
}

#[test]
fn a_single_row_do_still_parses_as_a_do() {
  let src = fixture("single_row.vlt.md");
  let program = parse_source(&src).expect("should parse");
  let found = dos(body(&program));
  assert_eq!(found.len(), 1);
  let (text, rows) = covered(&src, found[0]);
  assert_eq!(rows, 1);
  assert!(text.starts_with("do\n"), "{text:?}");
  assert!(text.ends_with(last_row(&src, 2)), "{text:?}");
}

#[test]
fn a_do_nests_inside_another_and_each_has_its_own_span() {
  let src = fixture("nested.vlt.md");
  let program = parse_source(&src).expect("should parse");
  let found = dos(body(&program));
  assert_eq!(
    found.len(),
    2,
    "the outer `do` and the one under its second row"
  );
  let (outer, outer_rows) = covered(&src, found[0]);
  let (inner, inner_rows) = covered(&src, found[1]);
  assert_eq!((outer_rows, inner_rows), (3, 2));
  assert!(outer.starts_with("do\n") && inner.starts_with("do\n"));
  assert!(outer.ends_with(last_row(&src, 4)), "{outer:?}");
  assert!(inner.ends_with(last_row(&src, 6)), "{inner:?}");
  assert!(
    outer.contains(inner) && outer.len() > inner.len(),
    "the inner span lies strictly within the outer one"
  );
}
