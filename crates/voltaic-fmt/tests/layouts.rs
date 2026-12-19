//! The owner's layout decisions E5, E6, C1, C2 and C4 from
//! Industrial/voltaic#21, one fixture pair each (Industrial/voltaic#120).
//!
//! Each input is written in the layout the decision retired, and each
//! `.canonical.vlt` holds the one layout `voltaic fmt` now prints:
//!
//! - E5 `comprehension`: tight brackets, `[x * 2 | x in xs]`.
//! - E6 `ranges`: `0..10` and `0..=n`, except a right operand that starts with
//!   `.`, which keeps its spaces so `0 .. .count_ones 255` never becomes
//!   `0...count_ones 255`. Since E4, `.len xs` is printed `xs.len ()`, so the
//!   operand that still starts with `.` is one whose receiver is a number.
//! - C1 `else_if`: an `else` holding only an `if` is nested, never `else if`.
//! - C2 `case_arms`: a one-expression arm is indented under `->`.
//! - C4 `trailing_comments`: the trailing comments of one block share a column,
//!   two spaces past the longest code line that carries one.
//! - E3 `record_bindings`: a record pattern in a binding has one field per
//!   line with a trailing comma and `}` back at the binding's depth, as a
//!   record literal does; `..` is last and takes no comma. `P {}` and
//!   `P { .. }` stay on one line, and so does a pattern nested in the top one.
//! - E3 `record_patterns_inline`: every other position keeps a record pattern
//!   on one line, as the owner ruled on #120: a pattern row and any other `is`
//!   test, a parameter, and a nested or `or` pattern. `case` arms became
//!   pattern rows at row 99 wave 2, so their heads are `is` tests too.
//!
//! And D1, D2 and D5, the declarations family (Industrial/voltaic#121):
//!
//! - D1 `self_named_data`: a single constructor named after its type is
//!   headless, `data Point {`, even when the source broke the line before
//!   `= Point`. A constructor row carrying a comment keeps its own line, since a
//!   headless line has nowhere to put the comment.
//! - D2 `union_header`: a `union` is headless the same way, `union Bits {`.
//! - D5 `imports`: a run of imports becomes one brace group per module path,
//!   sorted. Only imports with the same visibility and no `as` alias merge, and
//!   each attached comment travels with its import. The comparison of programs
//!   sees through the merge by way of `support`.
//!
//! And F1, F2 and F3, functions, signatures and guards
//! (Industrial/voltaic#119):
//!
//! - F1 `signatures`: a signature line is normalised, not copied. Tokens keep
//!   their spelling and are joined by single spaces, and the name's `:`, every
//!   `->` and every `=>` have one space each side. A `:` after the first one (a
//!   bound inside `given <…>` or a `where`) keeps its spacing, since that text
//!   is Rust's.
//! - F2 `one_expression_bodies`: a body of one expression sits on the `=`
//!   line, wherever the author broke it; a body of more statements, or of one
//!   statement form (`if`, a binding, a loop), stays indented. A trailing
//!   comment on the lone expression travels to the `=` line, and the parser
//!   reads both layouts as the same clause.
//! - F3 `guard_rows`: a guard row's body is on the row, and the `=` signs of
//!   one guard list share a column. A block body stays indented under its row.
//!   The parser reads a lone indented expression in a row as that expression.
//! - F3 `ladder_rows`: a ladder (`x =` then `| c = e` rows) follows the same
//!   rule, as the owner ruled on Industrial/voltaic#119 (2b): a one-expression
//!   body moves onto its row and the `=` signs share a column. A block body or a
//!   statement stays indented, and so does the body of a last row that carries a
//!   comment, since a comment after an inline last row is the statement's.
//! - `const_ladder`: a `const` whose value is a ladder puts its rows on their
//!   own lines under the `=`, with the `=` signs aligned, like any other
//!   ladder (#543).
//! - `shadowed_receiver`: a binder named `it` inside a member never makes the
//!   printer write `self` (#497; a regression guard, not reproduced).
//! - F1 `type_text`: the signature rule reaches all type text, also ruled on
//!   #119: ` -> ` and ` => ` in aliases, constants, fields and ascriptions, and
//!   `, ` inside every type, signatures included.
//!
//! And one defect, Industrial/voltaic#192:
//!
//! - `head_comments`: a comment after a block's head (a `case` arm's `->`, an
//!   `if` condition, `else`, a loop head) is printed as the block's first
//!   line. The parser used to discard it, so formatting deleted it.
//!
//! And one defect, Industrial/voltaic#454:
//!
//! - `mut_it_borrow`: `&mut it.field` keeps its `it`. The pass that spells the
//!   receiver `it` again skipped every `self` after `mut `, which is right for a
//!   `mut self` binder and wrong for a `&mut` borrow of a field.

use std::path::PathBuf;

mod support;

const DECISIONS: [&str; 26] = [
  "item_spacing",
  "attached_comments",
  "body_spacing",
  "comprehension",
  "ranges",
  "else_if",
  "case_arms",
  "trailing_comments",
  "self_named_data",
  "union_header",
  "imports",
  "signatures",
  "one_expression_bodies",
  "guard_rows",
  "ladder_rows",
  "const_ladder",
  "shadowed_receiver",
  "type_text",
  "head_comments",
  "lambda_tuple",
  "dot_chain_lines",
  "alignment",
  "alignment_cap",
  "mut_it_borrow",
  "record_bindings",
  "record_patterns_inline",
];

fn fixtures() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/fmt")
}

fn read(name: &str) -> String {
  let path = fixtures().join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|_| panic!("{} should exist", path.display()))
}

fn format(source: &str, name: &str) -> String {
  let program =
    voltaic_parser::parse_source(source).unwrap_or_else(|e| panic!("{name} should parse: {e:?}"));
  voltaic_fmt::format(&program, source)
}

/// A program's debug form with every span blanked, labelled or bare.
fn without_spans(program: &voltaic_ast::Program) -> String {
  let text = format!("{program:?}");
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
  blank_bare_spans(&out)
}

/// `Wildcard((2132, 2133))` becomes `Wildcard(_)`.
fn blank_bare_spans(text: &str) -> String {
  let mut out = String::with_capacity(text.len());
  let mut rest = text;
  while let Some(at) = rest.find('(') {
    out.push_str(&rest[..=at]);
    rest = &rest[at + 1..];
    let Some(close) = rest.find(')') else {
      continue;
    };
    let inner = &rest[..close];
    let is_span = inner.contains(", ")
      && inner
        .split(", ")
        .all(|part| !part.is_empty() && part.bytes().all(|b| b.is_ascii_digit()));
    if is_span {
      out.push('_');
      rest = &rest[close..];
    }
  }
  out.push_str(rest);
  out
}

#[test]
fn each_decision_reaches_its_canonical_form() {
  for stem in DECISIONS {
    let input = format!("{stem}.vlt");
    let expected_name = format!("{stem}.canonical.vlt");
    let printed = format(&read(&input), &input);
    if std::env::var_os("VOLTAIC_UPDATE").is_some() {
      std::fs::write(fixtures().join(&expected_name), &printed)
        .expect("should write the expectation");
      continue;
    }
    assert_eq!(
      printed,
      read(&expected_name),
      "{input} does not format to {expected_name}"
    );
  }
  assert!(
    std::env::var_os("VOLTAIC_UPDATE").is_none(),
    "updated the canonical layouts — review the diff"
  );
}

#[test]
fn each_canonical_form_is_a_fixed_point() {
  for stem in DECISIONS {
    let name = format!("{stem}.canonical.vlt");
    let canonical = read(&name);
    assert_eq!(
      format(&canonical, &name),
      canonical,
      "{name} is not canonical"
    );
  }
}

#[test]
fn each_layout_change_preserves_the_program() {
  for stem in DECISIONS {
    let input = format!("{stem}.vlt");
    let source = read(&input);
    let printed = format(&source, &input);
    let before = voltaic_parser::parse_source(&source).expect("the fixture should parse");
    let after = voltaic_parser::parse_source(&printed).expect("the output should re-parse");
    assert_eq!(
      support::without_rewrites(&without_spans(&before)),
      support::without_rewrites(&without_spans(&after)),
      "formatting {input} changed the program"
    );
  }
}

/// E6's hazard, stated on its own: a tight `..` before a `.`-led operand would
/// lex as `...`, which is a different token.
#[test]
fn a_range_never_runs_into_a_dot_led_operand() {
  let printed = format(&read("ranges.vlt"), "ranges.vlt");
  let code = printed
    .lines()
    .filter(|line| !line.trim_start().starts_with("--"));
  for line in code {
    assert!(!line.contains("..."), "a range ran into `...`: {line}");
  }
  assert!(printed.contains("0 .. .count_ones 255"), "{printed}");
  assert!(printed.contains("0..xs.len ()"), "{printed}");
  assert!(printed.contains("0..10"), "{printed}");
}
