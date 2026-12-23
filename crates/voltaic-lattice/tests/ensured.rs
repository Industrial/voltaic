//! A caller learns a function's postcondition (Industrial/voltaic#555, doc 95
//! §10.19).
//!
//! `ensured_in` reads every top-level function's `where result …` with the
//! position of each parameter it names; `hypotheses_known` adds it after a
//! binding `x = f a b` with `result` replaced by `x` and each named parameter
//! by its argument, when that argument is a name or a literal. Cross-file, the
//! same `Ensured` is read back from a sidecar's `f ensures …` lines by
//! `ensured_published`, through `read_linear`, which reads the linear form the
//! sidecar writes.
//!
//! The program is a file under `tests/ensured/`.

use std::path::PathBuf;

use voltaic_ast::{FnDecl, Item, Program};
use voltaic_lattice::{
  Comparison, Predicate, Term, ensured_in, ensured_published, hypotheses_known, read_linear,
  read_sidecar,
};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> (String, Program) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/ensured")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  (source, program)
}

fn function<'a>(program: &'a Program, name: &str) -> &'a FnDecl {
  program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Fn(f) if f.name.text == name => Some(f),
      _ => None,
    })
    .unwrap_or_else(|| panic!("the fixture declares `{name}`"))
}

fn rendered(held: &[Predicate]) -> Vec<String> {
  held.iter().map(ToString::to_string).collect()
}

#[test]
fn a_postcondition_is_read_with_the_positions_it_names() {
  let (_, program) = fixture("withdraw");
  let found = ensured_in(&program);
  assert_eq!(found.len(), 1);
  assert_eq!(found[0].function, "withdraw");
  assert_eq!(found[0].arity, 2);
  assert_eq!(found[0].names, vec![("balance".to_string(), 0)]);
}

#[test]
fn a_binding_to_the_call_learns_the_postcondition_of_its_arguments() {
  let (source, program) = fixture("withdraw");
  let ensured = ensured_in(&program);
  let rest = function(&program, "rest");
  let at = source.find("total - left").expect("the body's last line");
  let held = rendered(&hypotheses_known(rest, at, &[], &ensured));
  assert!(held.contains(&"left <= total".to_string()), "{held:?}");
  let without = rendered(&hypotheses_known(rest, at, &[], &[]));
  assert!(!without.iter().any(|p| p.contains("left")), "{without:?}");
}

#[test]
fn an_argument_that_is_not_a_name_or_a_literal_teaches_nothing() {
  let (source, program) = fixture("withdraw");
  let ensured = ensured_in(&program);
  let rest = function(&program, "rest");
  let at = source.find("total - left").expect("the body's last line");
  let held = rendered(&hypotheses_known(rest, at, &[], &ensured));
  assert!(!held.iter().any(|p| p.contains("above")), "{held:?}");
}

#[test]
fn the_linear_form_reads_back_as_the_predicate_it_prints() {
  let cases = [
    Predicate::compare(
      Term::variable("result"),
      Comparison::AtMost,
      Term::variable("balance"),
    ),
    Predicate::compare(
      Term::variable("i"),
      Comparison::Below,
      Term::length_of("xs"),
    ),
    Predicate::compare(
      Term::variable("result").plus(&Term::variable("n").scaled(-2)),
      Comparison::Different,
      Term::literal(-3),
    ),
  ];
  for case in cases {
    let shown = case.to_string();
    assert_eq!(read_linear(&shown), Some(case), "{shown}");
  }
  assert_eq!(read_linear("f x <= 1"), None);
  assert_eq!(read_linear("x <= 1 and y <= 2"), None);
}

#[test]
fn a_published_postcondition_is_read_from_the_sidecar() {
  let sidecar = read_sidecar(
    "withdraw : u64 -> u64 -> u64 @ balance shared, amount shared\nwithdraw ensures result <= balance\n",
  );
  let found = ensured_published(&sidecar);
  assert_eq!(found.len(), 1);
  assert_eq!(found[0].arity, 2);
  assert_eq!(found[0].names, vec![("balance".to_string(), 0)]);
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
