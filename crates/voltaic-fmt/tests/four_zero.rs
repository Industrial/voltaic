//! The Voltaic 4 spellings, printed in their canonical form (doc 138 §3.4,
//! batch 6 A).
//!
//! In the additive window the parser builds one node for both spellings of
//! each construct batches 3 to 5 added, so the formatter reads the spelling it
//! was given from the source and keeps it. `four_zero.vlt` is written in the
//! 4.0 spelling with a layout the formatter changes, and
//! `four_zero.canonical.vlt` is what it prints: every 4.0 spelling survives,
//! and only the layout moves. Each line of the fixture is one of the defects
//! batches 3 to 5 reported:
//!
//! - `(head is None) or s > 2` keeps its brackets, since after `is` an `or`
//!   continues the pattern;
//! - dotted paths stay dotted, in an import, an expression and a pattern;
//! - `Counter.start` is not printed `Counter.Counter::start`;
//! - a place's `=` is not printed `:=`, and a member that assigns its field
//!   with `=` is formatted;
//! - an inferred module value `MAX : usize = 1024` keeps no `const`;
//! - `from` in a variant, and `data Meters f64` for a newtype;
//! - a class block under its type stays under it, its member without the
//!   receiver the parser adds;
//! - `!` calls, `and`/`or`/`not`, bare lambdas and labelled records.
//!
//! `handler_do`'s `do h` and the rest are held by the corpus `vlt-fmt.sh`
//! checks, which no longer exempts them.

use std::path::PathBuf;

#[allow(dead_code)]
mod support;

fn fixtures() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/fmt")
}

fn read(name: &str) -> String {
  let path = fixtures().join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|_| panic!("{} should exist", path.display()))
}

fn format(source: &str) -> String {
  let program = voltaic_parser::parse_source(source).expect("the fixture should parse");
  voltaic_fmt::format(&program, source)
}

/// A program's debug form with every span blanked, labelled or bare.
fn without_spans(program: &voltaic_ast::Program) -> String {
  let text = format!("{program:?}");
  let mut out = String::with_capacity(text.len());
  let chars: Vec<char> = text.chars().collect();
  let mut i = 0;
  while i < chars.len() {
    if chars[i] == '(' {
      let rest: String = chars[i..].iter().take(48).collect();
      if let Some(close) = rest.find(')') {
        let inner = &rest[1..close];
        let parts: Vec<&str> = inner.split(", ").collect();
        if parts.len() == 2 && parts.iter().all(|p| p.parse::<usize>().is_ok()) {
          out.push_str("(_)");
          i += close + 1;
          continue;
        }
      }
    }
    out.push(chars[i]);
    i += 1;
  }
  out
}

#[test]
fn every_four_zero_spelling_reaches_its_canonical_form() {
  let printed = format(&read("four_zero.vlt"));
  let path = fixtures().join("four_zero.canonical.vlt");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &printed).expect("should write the expectation");
    panic!("updated {} — review the diff", path.display());
  }
  assert_eq!(printed, read("four_zero.canonical.vlt"));
}

#[test]
fn the_canonical_form_is_a_fixed_point() {
  let canonical = read("four_zero.canonical.vlt");
  assert_eq!(format(&canonical), canonical);
}

#[test]
fn formatting_keeps_the_program() {
  let source = read("four_zero.vlt");
  let printed = format(&source);
  let before = voltaic_parser::parse_source(&source).expect("the fixture should parse");
  let after = voltaic_parser::parse_source(&printed).expect("the output should re-parse");
  assert_eq!(without_spans(&before), without_spans(&after));
}

#[test]
fn no_four_zero_spelling_is_respelled() {
  let printed = format(&read("four_zero.vlt"));
  for kept in [
    "import std.collections.BTreeMap",
    "MAX : usize = 1024",
    "pub LIMIT : usize = 8",
    "data Meters f64",
    "    count = count + 1",
    "  std.fmt.Display",
    "    fmt f = write!",
    "Counter.start n = Counter count: n",
    "Parse from std.num.ParseIntError",
    "s is Shape.Circle r",
    "(head is None) or s > 2",
    "s > 1 and (head is Some 0) or s == 3",
    "loaded and not stale or forced",
    "(not mask) & flags",
    "o is Some n and n > 5",
    "d.bump!",
    "d.count = 7",
    "xs.iter!.copied!.sum!",
    "(x -> x * 2)",
    "((ch : char) -> ch.is_ascii!)",
    "BTreeMap.new!",
  ] {
    assert!(printed.contains(kept), "`{kept}` was respelled:\n{printed}");
  }
  for gone in [
    "const ",
    ":=",
    "instance",
    "::",
    "\\x",
    "&&",
    "||",
    "newtype",
    "d.bump ()",
  ] {
    assert!(!printed.contains(gone), "`{gone}` was printed:\n{printed}");
  }
}

/// #696: an owned function's equation head keeps the spelling it was written
/// in, `Type.name` or `Type::name`, whatever the signature says. Before, a
/// `pub` signature hid the dotted spelling from `dotted`, and every head was
/// printed `Type::name`, so the `dotted` rewrite and fmt never reached a fixed
/// point.
#[test]
fn an_equation_head_keeps_its_own_spelling() {
  let source = read("dotted_heads.vlt");
  assert_eq!(format(&source), source);
}

/// #749: a `type` alias keeps a function type in the arrow spelling, as a
/// signature does, rather than printing the tree's Rust `dyn Fn() -> v`; one
/// written in Rust's spelling keeps that.
#[test]
fn an_alias_keeps_the_arrow_spelling() {
  let source = read("arrow_alias.vlt");
  assert_eq!(format(&source), source);
}

/// #748: an attribute whose path is dotted, `@!voltaic.propagate`, is printed
/// dotted (doc 141 §1.1), and one written with `::` keeps `::`.
#[test]
fn an_attribute_keeps_its_dotted_path() {
  let source = read("dotted_attribute.vlt");
  assert_eq!(format(&source), source);
}

/// #777: a let-else record pattern and a type path keep the spelling they were
/// written in. `dotted_let_else.vlt` writes `Shape.Circle {…}`, `crate.Shape` in
/// an ascription and `std.primitive.i32` in a cast, which came back with `::`,
/// and then the same three with `::`, which keep it.
#[test]
fn a_record_pattern_and_a_type_path_stay_dotted() {
  let source = read("dotted_let_else.vlt");
  assert_eq!(format(&source), source);
}

/// #778: a labelled block that is a row's body stays on its own line under the
/// row, as `labelled_row.vlt` writes it, in a guard row and a pattern row.
/// Printed on the row header, `| n > 0 = 'done`, the rows after it no longer
/// parse.
#[test]
fn a_row_keeps_its_labelled_block_under_it() {
  let source = read("labelled_row.vlt");
  let printed = format(&source);
  assert_eq!(printed, source);
  let reparsed = voltaic_parser::parse_source(&printed).expect("the output should re-parse");
  assert_eq!(voltaic_fmt::format(&reparsed, &printed), printed);
}

/// #515: a labelled record too long for its row puts a field a line beneath
/// its name, so it starts on the line under the row's `=`, as
/// `record_row.vlt` writes it, in a guard row and a pattern row. Printed on
/// the row header, `| n > 0 = Pair`, its fields read as the row's body and the
/// rows after it no longer parse.
#[test]
fn a_row_keeps_its_long_record_under_it() {
  let source = read("record_row.vlt");
  let printed = format(&source);
  assert_eq!(printed, source);
  let reparsed = voltaic_parser::parse_source(&printed).expect("the output should re-parse");
  assert_eq!(voltaic_fmt::format(&reparsed, &printed), printed);
}

/// A labelled record laid out beneath its head runs its last value to the end of
/// the line, so a `,` after it would join that value: a list or tuple element
/// before the last is bracketed, and two such elements each take a line. A
/// statement opening with `*` after one would read as a multiplication, so the
/// record before it stays on one line (#515).
#[test]
fn a_record_beside_a_comma_or_before_a_star_stays_readable() {
  let source = read("record_elements.vlt");
  let printed = format(&source);
  assert_eq!(printed, source);
  let reparsed = voltaic_parser::parse_source(&printed).expect("the output should re-parse");
  assert_eq!(voltaic_fmt::format(&reparsed, &printed), printed);
}
