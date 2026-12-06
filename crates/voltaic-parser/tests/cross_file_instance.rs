//! An `instance` whose `class` is in another file, measured at #185.
//!
//! AGENTS.md used to say such an instance fails with a `VLT0101` cascade,
//! because the parser learns a member's signature from a `class` it has
//! already read and every file gets a fresh `Parser`. That was plan 91 wave
//! 5's measurement. Since doc 97 §10.44 an unsigned member with no class
//! signature to borrow falls through to `unsigned_equations`, so the instance
//! parses and its members come out unsigned, for Lattice to infer. These tests
//! pin that, and pin the same-file case beside it so the difference stays
//! visible: with the class in the file, the parser still borrows.
//!
//! An integration test rather than a `#[cfg(test)]` module, per
//! `docs/06 - Voltaic Code Architecture.md` §7, and every source is a file
//! under `tests/cross_file_instance/`, per AGENTS.md.

use std::path::PathBuf;
use voltaic_ast::{ClassMember, FnDecl, InstanceDecl, Item, Program};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> String {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/cross_file_instance")
    .join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn parsed(name: &str) -> Program {
  parse_source(&fixture(name))
    .unwrap_or_else(|e| panic!("{name} should parse with no error, got {e:?}"))
}

fn instance(program: &Program) -> &InstanceDecl {
  program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Instance(decl) => Some(decl),
      _ => None,
    })
    .expect("the fixture declares one instance")
}

fn method<'a>(decl: &'a InstanceDecl, name: &str) -> &'a FnDecl {
  decl
    .members
    .iter()
    .find_map(|member| match member {
      ClassMember::Method(f) if f.name.text == name => Some(f),
      _ => None,
    })
    .unwrap_or_else(|| panic!("the instance has a member `{name}`"))
}

#[test]
fn an_instance_whose_class_is_elsewhere_parses_with_no_error() {
  let program = parsed("instance_only.vlt");
  assert!(
    !program
      .items
      .iter()
      .any(|item| matches!(item, Item::Class(_))),
    "the fixture must not declare the class, or it measures the same-file case"
  );
  let decl = instance(&program);
  assert_eq!(
    decl.r#class.as_ref().map(|c| c.head.text.as_str()),
    Some("Shape")
  );
  assert_eq!(decl.target.head.text, "Square");
  assert_eq!(
    decl.members.len(),
    3,
    "the constant and both methods stay members of the instance"
  );
}

#[test]
fn its_members_come_out_unsigned_for_inference() {
  let program = parsed("instance_only.vlt");
  let decl = instance(&program);
  for name in ["area", "describe"] {
    let sig = &method(decl, name).sig;
    assert!(
      sig.ret.is_none(),
      "`{name}` has no class to borrow a return type from"
    );
    assert!(
      sig.params.iter().all(|p| p.ty.is_none()),
      "`{name}` has no class to borrow parameter types from"
    );
  }
}

#[test]
fn with_its_class_in_the_file_the_member_borrows_the_signature() {
  let program = parsed("with_its_class.vlt");
  let decl = instance(&program);
  for name in ["area", "describe"] {
    let sig = &method(decl, name).sig;
    assert!(
      sig.ret.is_some(),
      "`{name}` borrows its return type from `class Shape`"
    );
  }
}
