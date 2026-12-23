//! An unsigned instance member takes its signature from its class's
//! requirement, in the driver rather than the parser.
//!
//! Plan 98 leaf 5, same-file part (#187, `docs/96 - 98 - Structural
//! Classes.md` §10.8). Until #187 the parser carried `class_heads`, filled
//! while it read a `class` and consulted while it read an `instance`, so a
//! member's signature depended on what that one `Parser` had already seen.
//! Now the parser leaves every unsigned member unsigned and keeps each class
//! member's head, as written, in `ClassDecl::heads`; Lattice's `Requirement`
//! carries it; and `settle_members` lends it to the instance member. The
//! lending repeats the parser's steps exactly, which
//! `voltaic-seed`'s `across_the_turn` checks byte for byte over every crate
//! and example; these tests pin the rule itself.
//!
//! Every source is a file under `tests/settle_members/`, per AGENTS.md.

use std::path::PathBuf;

use voltaic_ast::{ClassMember, FnDecl, InstanceDecl, Item, Program};
use voltaic_driver::settle_members;
use voltaic_parser::parse_source;

fn parsed(name: &str) -> Program {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/settle_members")
    .join(name);
  let source = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let source = voltaic_lexer::translate(&source);
  parse_source(&source).unwrap_or_else(|e| panic!("{name} should parse, got {e:?}"))
}

fn settled(name: &str) -> Program {
  let mut program = parsed(name);
  settle_members(&mut program);
  program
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

fn method<'a>(program: &'a Program, name: &str) -> &'a FnDecl {
  instance(program)
    .members
    .iter()
    .find_map(|member| match member {
      ClassMember::Method(f) if f.name.text == name => Some(f),
      _ => None,
    })
    .unwrap_or_else(|| panic!("the instance has a member `{name}`"))
}

fn returns(f: &FnDecl) -> Option<&str> {
  f.sig.ret.as_ref().map(|ret| ret.text.as_str())
}

#[test]
fn a_class_requirement_carries_the_members_head() {
  let declared = voltaic_lattice::collect(&parsed("with_its_class.vlt.md"));
  let shape = declared.requires("Shape");
  let heads: Vec<(&str, Option<usize>)> = shape
    .iter()
    .map(|r| (r.name.as_str(), r.head.as_ref().map(|h| h.types.len())))
    .collect();
  assert_eq!(
    heads,
    [("SIDES", None), ("area", Some(2)), ("describe", Some(2))],
    "a method requirement carries its spine; a constant has no head to lend"
  );
}

#[test]
fn the_parser_leaves_the_member_unsigned_and_settling_signs_it() {
  let before = parsed("with_its_class.vlt.md");
  assert_eq!(returns(method(&before, "area")), None);

  let after = settled("with_its_class.vlt.md");
  let area = method(&after, "area");
  assert_eq!(returns(area), Some("f64"));
  assert_eq!(
    area
      .sig
      .params
      .iter()
      .map(|p| (p.name.text.as_str(), p.ty.is_none()))
      .collect::<Vec<_>>(),
    [("&self", true)],
    "the class's `&self` becomes the receiver, as the parser's borrowed head made it"
  );
  assert_eq!(returns(method(&after, "describe")), Some("&'static str"));
}

#[test]
fn a_member_with_no_class_in_the_file_stays_unsigned() {
  let after = settled("instance_only.vlt.md");
  assert_eq!(
    returns(method(&after, "area")),
    None,
    "the class is in another file; publishing it through `.vlt.sig` is #33's"
  );
}

#[test]
fn a_class_declared_after_its_instance_lends_nothing() {
  let after = settled("class_after_instance.vlt.md");
  assert_eq!(
    returns(method(&after, "area")),
    None,
    "`class_heads` only knew classes already read; the driver keeps that order \
     so the generated Rust does not change"
  );
}

/// Every instance member's lent signature, as one line each:
/// `name : params -> return <generics>`.
fn lent(program: &Program) -> Vec<String> {
  let mut found = Vec::new();
  for item in &program.items {
    let Item::Instance(decl) = item else {
      continue;
    };
    for member in &decl.members {
      if let ClassMember::Method(f) = member {
        let params: Vec<&str> = f
          .sig
          .params
          .iter()
          .map(|p| p.ty.as_ref().map_or("?", |t| t.text.as_str()))
          .collect();
        found.push(format!(
          "{} : {} -> {} <{}>",
          f.name.text,
          params.join(" , "),
          returns(f).unwrap_or("?"),
          f.sig.generics.join(", ")
        ));
      }
    }
  }
  found
}

/// #282: an instance of a higher-kinded class is lent its class's requirement
/// at the instance's constructor, spelled the way a template's copy is, rather
/// than with the class's constructor variable left open as a generic `M`.
#[test]
fn a_higher_kinded_instance_is_lent_the_requirement_at_its_constructor() {
  assert_eq!(
    lent(&settled("higher_kinded.vlt.md")),
    [
      "pure : A -> Option<A> <A>",
      "bind : Option<A> , A -> Option<B> -> Option<B> <A, B>",
      "pure : A -> Result<A, E> <A, E>",
      "bind : Result<A, E> , A -> Result<B, E> -> Result<B, E> <A, B, E>",
      "pure : A -> impl Iterator<Item = A> <A>",
      "bind : impl Iterator<Item = A> , A -> impl Iterator<Item = B> -> impl Iterator<Item = B> <A, B>",
      "pure : A -> A <A>",
      "bind : A , A -> B -> B <A, B>",
      "pure : A -> Result<A, E> <A, E>",
      "bind : Result<A, E> , A -> Result<B, E> -> Result<B, E> <A, B, E>",
    ],
    "a `parameter` instance's type is never a Rust value (doc 103 §6.3): its \
     members are spelled at the element, or at the base a stacked one names"
  );
}

#[test]
fn settling_twice_changes_nothing() {
  let once = settled("with_its_class.vlt.md");
  let mut twice = once.clone();
  settle_members(&mut twice);
  assert_eq!(once, twice, "a signed member is never signed again");
}
