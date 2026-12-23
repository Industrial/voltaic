//! Constructs `voltaic fmt` rewrote into a different program, or into one that
//! no longer parsed: two from Industrial/voltaic#18, one from #21, one from
//! #170 and one from #672.
//!
//! 1. **A `data` field's type variable.** The parser stores the Rust generic in
//!    a field's text (`t` becomes `T`, and the declaration gains `<T>`), and the
//!    printer wrote that text back. The formatted file then declared a struct
//!    with no type parameter and a field of an unknown type `T`. The printer now
//!    writes the type as the source spells it, as it already did for a
//!    signature.
//! 2. **A guard whose body is an indented block.** The block was printed through
//!    the statement printer, which padded its first line once for the statement
//!    and again for the block, so the output had an inconsistent dedent and did
//!    not re-parse.
//! 3. **A typed lambda parameter** (Industrial/voltaic#21). The printer wrote
//!    `\x : u32 ->` as `\(x : u32) ->`, which the parser refuses, so the
//!    formatted file no longer built. It now writes the spelling the parser
//!    reads.
//! 4. **An unsigned published definition** (Industrial/voltaic#170). A signed
//!    definition's `export` lives on its signature line, which the printer
//!    copies from the source. An unsigned one has no such line, so the marker
//!    was dropped and `pub fn` became `fn`. The printer now writes the
//!    visibility before the first equation when there is no signature line.
//! 5. **A row body that is a pattern test** (Industrial/voltaic#672). The
//!    printer dropped the parentheses of `| cond = (x is P)`, and the parser's
//!    look-ahead for `is` then ran from the plain condition into the body and
//!    refused the row (`VLT0101`). #672 had the printer keep them wherever that
//!    look-ahead would reach the body's `is`; #675 stopped the look-ahead at the
//!    row's `=`, so the bare body parses and the printer drops them everywhere.
//!    The fixture is written bare, as the printer writes it, because a dropped
//!    `Paren` is a difference in the tree this test compares.
//!
//! Each fixture is checked three ways: it reaches its `.canonical.vlt`, the
//! output re-parses to the same program, and a second run changes nothing.

use std::path::PathBuf;

const FIXTURES: [&str; 7] = [
  "assoc_generic",
  "generic_fields",
  "guard_blocks",
  "lambda_params",
  "section_prefix",
  "shielded_rows",
  "unsigned_exports",
];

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

/// A program's debug form with every labelled span blanked. These fixtures hold
/// no positional span (`Pattern::Wildcard`), so the labelled ones are all of
/// them.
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
  out
}

#[test]
fn every_fixture_reaches_its_canonical_form() {
  let mut updated = Vec::new();
  for stem in FIXTURES {
    let (_, printed) = formatted(stem);
    let path = fixtures().join(format!("{stem}.canonical.vlt"));
    if std::env::var_os("VOLTAIC_UPDATE").is_some() {
      std::fs::write(&path, &printed).expect("should write the expectation");
      updated.push(path.display().to_string());
      continue;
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
  assert!(
    updated.is_empty(),
    "updated {} — review the diff",
    updated.join(", ")
  );
}

#[test]
fn formatting_preserves_the_program() {
  for stem in FIXTURES {
    let (source, printed) = formatted(stem);
    let before = voltaic_parser::parse_source(&source).expect("the fixture should parse");
    let after = voltaic_parser::parse_source(&printed)
      .unwrap_or_else(|e| panic!("{stem}'s output should re-parse: {e:?}\n{printed}"));
    assert_eq!(
      without_spans(&before),
      without_spans(&after),
      "formatting {stem} changed the program"
    );
  }
}

#[test]
fn formatting_is_idempotent() {
  for stem in FIXTURES {
    let (_, once) = formatted(stem);
    let reparsed = voltaic_parser::parse_source(&once).expect("should re-parse");
    let twice = voltaic_fmt::format(&reparsed, &once);
    assert_eq!(once, twice, "formatting {stem} is not idempotent");
  }
}

/// The formatted text itself keeps every variable lowercase: a `T` anywhere in
/// the output is the parser's spelling leaking back into the source.
#[test]
fn a_data_fields_type_variable_keeps_its_spelling() {
  let (_, printed) = formatted("generic_fields");
  let code: Vec<&str> = printed
    .lines()
    .filter(|l| !l.trim_start().starts_with("--"))
    .collect();
  for line in &code {
    assert!(
      !line.contains("T,")
        && !line.contains("T>")
        && !line.contains("(T")
        && !line.contains("-> T"),
      "`{line}` holds the Rust generic rather than the type variable as written"
    );
  }
  assert!(
    code.iter().any(|l| l.contains("pub value t")),
    "the record field `value t` should survive as written:\n{printed}"
  );
}

/// Every `export` in the source is still in the output: the fixture's unsigned
/// definitions have no signature line to carry it, so it must reach the first
/// equation.
#[test]
fn an_unsigned_definition_keeps_its_export() {
  let (source, printed) = formatted("unsigned_exports");
  let exports = |text: &str| -> Vec<String> {
    text
      .lines()
      .map(str::trim_start)
      .filter(|l| l.starts_with("pub"))
      .map(|l| l.split_whitespace().take(2).collect::<Vec<_>>().join(" "))
      .collect()
  };
  assert_eq!(
    exports(&source),
    exports(&printed),
    "formatting dropped or changed an `pub`:\n{printed}"
  );
}
