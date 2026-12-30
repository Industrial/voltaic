//! Measures: structurally recursive functions over a `data`, usable in a
//! refinement (#134, the second slice).
//!
//! A measure is marked `@voltaic::measure` and admitted by a syntactic check:
//! one equation per constructor, recursion only on a field the equation binds,
//! an integer or `bool` result. The solver never sees a quantifier. It sees the
//! measure as an uninterpreted function, and the refinement stage adds one
//! equation for each constructor term in the query, which is Liquid Haskell's
//! encoding. These tests pin the reading, the refusals, the instances, and the
//! hypotheses a match or a construction now gives.

use std::path::PathBuf;

use voltaic_ast::{FnDecl, Item, Program};
use voltaic_lattice::{Comparison, Measure, Predicate, Term, hypotheses, measures};
mod support;

use support::parse_source;

fn fixture(name: &str) -> (String, Program) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/measures")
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

fn admitted(name: &str) -> Measure {
  let (_, program) = fixture("depth");
  measures(&program)
    .into_iter()
    .find(|pair| pair.0 == name)
    .unwrap_or_else(|| panic!("`{name}` is a measure"))
    .1
    .unwrap_or_else(|p| panic!("`{name}` should be admitted: {}", p.message))
}

fn refusal(name: &str) -> String {
  let (_, program) = fixture("refused");
  let found = measures(&program)
    .into_iter()
    .find(|pair| pair.0 == name)
    .unwrap_or_else(|| panic!("`{name}` is a measure"))
    .1;
  match found {
    Ok(_) => panic!("`{name}` should be refused"),
    Err(problem) => {
      assert!(problem.fragment, "`{name}`: a refused measure is VLT0801");
      problem.message
    }
  }
}

fn apply(function: &str, args: Vec<Term>) -> Term {
  Term::application(function, args)
}

fn shown(predicates: &[Predicate]) -> Vec<String> {
  predicates.iter().map(ToString::to_string).collect()
}

#[test]
fn a_measure_has_one_equation_per_constructor() {
  let depth = admitted("depth");
  let read: Vec<(String, usize, String)> = depth
    .equations
    .iter()
    .map(|e| (e.constructor.clone(), e.fields.len(), e.body.to_string()))
    .collect();
  assert_eq!(
    read,
    [
      ("Empty".to_string(), 0, "0".to_string()),
      ("Push".to_string(), 2, "depth rest + 1".to_string()),
    ]
  );
}

#[test]
fn a_field_and_a_bool_result_are_admitted() {
  assert_eq!(
    admitted("total").equations[1].body.to_string(),
    "x + total rest"
  );
  let blank: Vec<String> = admitted("blank")
    .equations
    .iter()
    .map(|e| e.body.to_string())
    .collect();
  assert_eq!(blank, ["1", "0"]);
}

#[test]
fn every_refusal_names_its_rule() {
  for (name, wanted) in [
    ("missing", "no equation for `Empty`"),
    ("indirect", "direct sub-term"),
    ("foreign", "direct sub-term"),
    ("named", "integer type or `bool`"),
    ("stranger", "may name only the fields"),
    ("nested", "naming each field or writing `_`"),
    ("outside", "a `data` declared in this file"),
    ("product", "outside the decidable fragment"),
    ("guess", "must be `true` or `false`"),
  ] {
    let message = refusal(name);
    assert!(
      message.contains(wanted),
      "`{name}` should be refused for `{wanted}`, got: {message}"
    );
  }
}

/// A measure is instantiated only at the constructor terms of the query, so
/// no quantifier is needed: `depth (Push 1 Empty)` gets its `Push` equation,
/// and `depth Empty` its `Empty` one. Each application the equations define is
/// also bounded by the measure's result type (Industrial/voltaic#612), because
/// an equation with arithmetic holds only where that arithmetic fits.
#[test]
fn the_instances_are_the_equations_at_each_constructor_term() {
  let depth = admitted("depth");
  let built = apply("Push", vec![Term::literal(1), Term::variable("Empty")]);
  let goal = Predicate::compare(
    apply("depth", vec![built]),
    Comparison::Above,
    Term::literal(0),
  );
  assert_eq!(
    shown(&depth.instances(&[goal])),
    [
      "depth Empty == 0",
      "depth (Push 1 Empty) >= i64::MIN",
      "depth (Push 1 Empty) <= i64::MAX",
      "depth (Push 1 Empty) == depth Empty + 1"
    ]
  );
}

#[test]
fn a_query_that_never_names_the_measure_gets_no_instance() {
  let depth = admitted("depth");
  let goal = Predicate::compare(Term::variable("i"), Comparison::Above, Term::literal(0));
  assert!(depth.instances(&[goal]).is_empty());
}

/// The point where `s` matched `Push _ rest` knows `s` is that constructor
/// applied to its fields, a field written `_` standing for `s.0`. The
/// refinement keeps `below`'s ladder a ladder: without one, the parser turns a
/// ladder that only matches its parameter into equations, whose parameter has
/// no name for a predicate to mention.
#[test]
fn a_constructor_pattern_is_a_hypothesis() {
  let (source, program) = fixture("depth");
  let at = source.find("probe rest").expect("a marker");
  assert_eq!(
    shown(&hypotheses(function(&program, "below"), at)),
    ["depth s > 1", "s == Push s.0 rest"]
  );
}

#[test]
fn a_binding_to_a_constructor_is_a_hypothesis() {
  let (source, program) = fixture("depth");
  let at = source.find("probe s").expect("a marker");
  assert_eq!(
    shown(&hypotheses(function(&program, "built"), at)),
    ["s == Push 1 Empty"]
  );
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
