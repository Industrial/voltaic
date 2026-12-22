//! `u128::MAX >> (128 - bits)` keeps its parentheses (#625).
//!
//! `clippy::precedence` rejects an arithmetic operand of a shift, or a shift
//! beside a bitwise operator, written without them, so the printer keeps the
//! parentheses the author wrote around such an operand, in either direction.
//! Parentheses around same-class operands still go.

use std::path::PathBuf;

fn fixtures() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/fmt")
}

#[test]
fn a_mixed_operand_keeps_its_parentheses() {
  let path = fixtures().join("bit_parens.vlt");
  let source = std::fs::read_to_string(&path).expect("the fixture should exist");
  let program = voltaic_parser::parse_source(&source).expect("the fixture should parse");
  let printed = voltaic_fmt::format(&program, &source);
  let canonical = fixtures().join("bit_parens.canonical.vlt");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&canonical, &printed).expect("should write the expectation");
    panic!("updated {} - review the diff", canonical.display());
  }
  let expected = std::fs::read_to_string(&canonical).expect("the expectation should exist");
  assert_eq!(printed, expected);
}
