//! Receiver patterns: an equation attaches to a type by `(s Square)`.
//!
//! Plan 98 leaf 2 (`docs/96 - 98 - Structural Classes.md` §4, doc 87 §3.2).
//! The parser reads `(s Square)` in a parameter position as
//! `Pattern::Receiver`; the driver's `attach`, which `settle_members` runs
//! first, turns every top-level equation carrying one into a member of an
//! `instance` block: the class one when a class declared earlier in the file
//! requires the name, the inherent one otherwise. The binder becomes `self`
//! everywhere it is not shadowed, and equations for the same class and type
//! share one block, placed where the first of them was.
//!
//! What makes that safe is that the result is the program the `instance`
//! header would have produced, so the emitter, Lattice and rustc see nothing
//! new. The first test holds that byte for byte; the rest pin the attachment
//! rule. Every source is a file under `tests/attach/`, per AGENTS.md.

use std::path::{Path, PathBuf};

use voltaic_ast::{InstanceDecl, Item, Program};
use voltaic_driver::{settle_members, transpile};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> (PathBuf, String) {
  let path = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/attach")
    .join(name);
  let source = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  (path, source)
}

fn settled(name: &str) -> Program {
  let (_, source) = fixture(name);
  let mut program = parse_source(&voltaic_lexer::translate(&source))
    .unwrap_or_else(|e| panic!("{name} should parse, got {e:?}"));
  settle_members(&mut program);
  program
}

fn rust(name: &str) -> String {
  let (path, source) = fixture(name);
  let text = transpile(&path, &voltaic_lexer::translate(&source))
    .unwrap_or_else(|e| panic!("{name} should transpile, got {e:?}"));
  text
    .lines()
    .filter(|line| !line.starts_with("//!") && !line.trim_start().starts_with("///"))
    .collect::<Vec<_>>()
    .join("\n")
}

fn without_blank_lines(text: String) -> String {
  text
    .lines()
    .filter(|line| !line.trim().is_empty() && !line.trim_start().starts_with("//"))
    .collect::<Vec<_>>()
    .join("\n")
}

fn instances(program: &Program) -> Vec<&InstanceDecl> {
  program
    .items
    .iter()
    .filter_map(|item| match item {
      Item::Instance(decl) => Some(decl),
      _ => None,
    })
    .collect()
}

fn heads(program: &Program) -> Vec<(Option<&str>, &str)> {
  instances(program)
    .into_iter()
    .map(|decl| {
      (
        decl.r#class.as_ref().map(|c| c.head.text.as_str()),
        decl.target.head.text.as_str(),
      )
    })
    .collect()
}

#[test]
fn receiver_equations_emit_what_the_instance_headers_emit() {
  assert_eq!(
    rust("receivers.vlt.md"),
    rust("instances.vlt.md"),
    "a receiver pattern changes the source and not the output (doc 96 §5.4)"
  );
}

/// Owner decisions Q7 and Q8 on #31: `SIDES Square = 4` for a class's
/// constant, `type Item Square = f64` for an associated type,
/// `const CORNERS Square : u32 = 4` for an inherent constant, and a receiver
/// with a lifetime, `(r Reader<'a>)`.
#[test]
fn constants_types_and_lifetimes_emit_what_the_headers_emit() {
  assert_eq!(
    rust("members_receivers.vlt.md"),
    rust("members_instances.vlt.md")
  );
}

#[test]
fn equations_group_by_class_and_type_in_order_of_first_appearance() {
  assert_eq!(
    heads(&settled("receivers.vlt.md")),
    [
      (Some("Shape"), "Square"),
      (Some("Shape"), "Circle"),
      (None, "Square"),
    ],
    "a name the class requires goes to its impl, any other name to the inherent one"
  );
}

#[test]
fn no_receiver_pattern_survives_settling() {
  let program = settled("receivers.vlt.md");
  assert!(
    !program
      .items
      .iter()
      .any(|item| matches!(item, Item::Fn(f) if f.name.text != "main")),
    "every equation with a receiver became a member"
  );
}

#[test]
fn a_class_declared_after_the_equation_does_not_attach_it() {
  assert_eq!(
    heads(&settled("class_after.vlt.md")),
    [(None, "Square")],
    "the class must be read before the equation, the order `settle_members` lends in"
  );
}

#[test]
fn a_nested_class_block_may_name_a_class_declared_after_the_data() {
  assert_eq!(
    heads(&settled("class_block_after.vlt.md")),
    [(Some("Shape"), "Square")],
    "the block header names its class, so order does not matter"
  );
}

#[test]
fn of_two_classes_requiring_a_name_the_later_one_takes_it() {
  assert_eq!(
    heads(&settled("two_classes.vlt.md")),
    [(Some("Sized"), "Square")],
    "the latest earlier declaration wins, as it does for lending a signature"
  );
}

/// Adjacent equations of one name parse as one group, so `area (self Square)`
/// directly above `area (self Circle)` used to become a single two-clause
/// function in whichever impl came first. `attach` splits a group wherever the
/// receiver type changes, which is also what lets `voltaic migrate --headers`
/// remove the header from two instances whose members meet at the seam.
/// `(self u8)` is a receiver of a primitive type.
#[test]
fn adjacent_equations_for_different_receivers_split_into_their_impls() {
  assert_eq!(
    without_blank_lines(rust("adjacent_receivers.vlt.md")),
    without_blank_lines(rust("adjacent_instances.vlt.md"))
  );
  assert_eq!(
    heads(&settled("adjacent_receivers.vlt.md")),
    [
      (Some("Shape"), "Square"),
      (Some("Shape"), "Circle"),
      (Some("Describe"), "u8"),
    ]
  );
}
