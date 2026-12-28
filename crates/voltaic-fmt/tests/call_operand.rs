//! `*m != (format "{x}")` keeps its parentheses (#705).
//!
//! The emitter writes the parentheses the author put around an operand, so
//! `*m != (format!(…))` and `*m != format!(…)` are different Rust. Dropping
//! them in the formatter changed the generated Rust of a formatted file. A
//! bracketed call or macro call that is an operator's operand keeps them; an
//! unbracketed one is not given any.

use std::path::PathBuf;

fn fixtures() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/fmt")
}

#[test]
fn a_bracketed_call_operand_keeps_its_parentheses() {
  let path = fixtures().join("call_operand.vlt");
  let source = std::fs::read_to_string(&path).expect("the fixture should exist");
  let program = voltaic_parser::parse_source(&source).expect("the fixture should parse");
  let printed = voltaic_fmt::format(&program, &source);
  let canonical = fixtures().join("call_operand.canonical.vlt");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&canonical, &printed).expect("should write the expectation");
    panic!("updated {} - review the diff", canonical.display());
  }
  let expected = std::fs::read_to_string(&canonical).expect("the expectation should exist");
  assert_eq!(printed, expected);
}
