//! The lowering contracts: which higher-kinded instances are read, and which
//! are refused with `VLT0131`.
//!
//! Plan 105 leaf-instances (`docs/103 - 105 - Specialised Classes.md` §4).
//! Milestone 1 reads two `bind` shapes and one `pure` shape and refuses the
//! rest rather than pattern-matching an arbitrary body into one of them. The
//! three end-to-end refusals live in `crates/voltaic-cli/tests/ui/`
//! (`lowering_missing`, `lowering_shape`, and `kind_shape` for `VLT0129`); this
//! file covers the remaining shapes against [`oracles`] directly, one fixture
//! file under `tests/lowering/` each.

use std::path::PathBuf;

use voltaic_diag::Code;
use voltaic_driver::{Lowering, Oracle, Unresolved, oracles};
use voltaic_parser::parse_source;

fn read(name: &str) -> (Vec<Oracle>, Vec<Unresolved>) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/lowering")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let program = parse_source(&source).expect("the fixture should parse");
  oracles(&program)
}

/// One `VLT0131`, whose message carries `phrase`.
fn refused(name: &str, phrase: &str) {
  let (found, refused) = read(name);
  assert!(
    found.is_empty(),
    "{name}: nothing should be read, got {found:#?}"
  );
  assert_eq!(
    refused.len(),
    1,
    "{name}: exactly one refusal, got {refused:#?}"
  );
  assert_eq!(refused[0].code, Code::LoweringShape, "{name}");
  assert!(
    refused[0].shown.contains(phrase),
    "{name}: expected {phrase:?} in {:?}",
    refused[0].shown
  );
}

#[test]
fn a_pure_that_uses_its_argument_twice_is_refused() {
  refused("pure_twice", "uses `a` 2 times");
}

#[test]
fn a_pure_that_binds_a_name_of_its_own_is_refused() {
  refused("pure_lambda", "not a plain expression");
}

#[test]
fn a_closure_modifier_other_than_repeated_is_refused() {
  refused(
    "unknown_modifier",
    "`sideways` is not a modifier of `closure` lowering",
  );
}

#[test]
fn an_unknown_lowering_form_is_refused() {
  refused("unknown_form", "`reader` is not a lowering form");
}

#[test]
fn a_parameter_form_without_its_access_is_refused() {
  refused("parameter_no_access", "names how the state is passed");
}

#[test]
fn a_second_lowering_attribute_is_refused() {
  refused("two_attributes", "this is a second");
}

#[test]
fn a_member_other_than_bind_or_pure_is_refused() {
  refused("stray_member", "`fmap` is not `bind` or `pure`");
}

/// Doc 115 §3: an instance of a `* -> * -> *` class is copied, so it needs
/// no lowering attribute and no `bind`, and may define only the class's
/// members.
#[test]
fn a_two_argument_instance_is_copied_and_defines_only_class_members() {
  let (found, problems) = read("copied_instance");
  assert!(problems.is_empty(), "{problems:#?}");
  assert_eq!(found.len(), 1, "{found:#?}");
  assert_eq!(found[0].lowering, Lowering::Copied);
  assert_eq!(found[0].constructor, "Result");
  refused(
    "copied_stray_member",
    "`second` is not a member of `Bifunctor`",
  );
}

#[test]
fn an_instance_with_no_bind_is_refused() {
  refused("no_bind", "has no `bind`");
}

#[test]
fn a_second_instance_for_one_constructor_is_refused() {
  let (found, refused) = read("second_instance");
  assert_eq!(found.len(), 1, "the first instance is still read");
  assert_eq!(refused.len(), 1);
  assert_eq!(refused[0].code, Code::LoweringShape);
  assert!(
    refused[0]
      .shown
      .contains("already has an instance of `Monad`")
  );
}

/// Doc 103 §6.8: `statement` takes `lift = <path>`, read with the awaited
/// `bind`, and the path is kept exactly as written.
#[test]
fn a_lift_instance_is_read_with_its_path() {
  let (found, refused) = read("lift");
  assert!(refused.is_empty(), "{refused:#?}");
  assert_eq!(found.len(), 1);
  assert_eq!(found[0].lowering, Lowering::Awaited);
  assert_eq!(found[0].lift.as_deref(), Some("Task::from_future"));
}

#[test]
fn a_lift_instance_whose_bind_is_not_awaited_is_refused() {
  refused(
    "lift_question",
    "`lift` wraps the `do` in an `async move` block",
  );
}

#[test]
fn a_lift_with_no_path_is_refused() {
  refused(
    "lift_no_path",
    "is not a modifier of `statement` lowering: `statement` takes `lift = <path>`",
  );
}

#[test]
fn a_lift_on_a_future_instance_is_refused() {
  refused(
    "lift_trait",
    "`Future` is a trait, and its `do` is already an `async` block",
  );
}

/// `pure` is optional: an instance without one is read, and a template that
/// needs it at this constructor is leaf-specialise's to refuse.
#[test]
fn an_instance_with_no_pure_is_read() {
  let (found, refused) = read("no_pure");
  assert!(refused.is_empty(), "{refused:#?}");
  assert_eq!(found.len(), 1);
  assert!(found[0].pure.is_none());
  assert!(matches!(&found[0].lowering, Lowering::Closure(m) if m.text == "and_then"));
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
