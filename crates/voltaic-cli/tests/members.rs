//! Members under their type (#320 PR 1): a member written under its `data`
//! block must emit the Rust of the receiver equation it lowers to.

mod support;

use std::path::Path;

fn code(name: &str) -> String {
  let here = Path::new(env!("CARGO_MANIFEST_DIR"));
  let literate = format!("{name}.md");
  let run = [name, literate.as_str()]
    .iter()
    .map(|n| here.join("tests/run").join(n))
    .find(|p| p.exists());
  let path = match run {
    Some(run) => run,
    None => [name, literate.as_str()]
      .iter()
      .map(|n| here.join("../../examples").join(n))
      .find(|p| p.exists())
      .unwrap_or_else(|| here.join("../../examples").join(name)),
  };
  support::transpile_path(&path)
    .rust
    .lines()
    .filter(|l| !l.trim_start().starts_with("//") && !l.trim().is_empty())
    .collect::<Vec<_>>()
    .join("\n")
}

#[test]
fn a_signed_and_a_pub_member_emit_the_receiver_equation_rust() {
  if support::skip_without_rustc("a_signed_and_a_pub_member_emit_the_receiver_equation_rust") {
    return;
  }
  assert_eq!(code("members_signed.vlt"), code("members_signed_twin.vlt"));
}

#[test]
fn a_receiverless_signature_emits_the_explicit_receiver_rust() {
  if support::skip_without_rustc("a_receiverless_signature_emits_the_explicit_receiver_rust") {
    return;
  }
  assert_eq!(
    code("members_implicit.vlt"),
    code("members_implicit_twin.vlt")
  );
}

#[test]
fn a_restricted_visibility_member_emits_the_receiver_equation_rust() {
  if support::skip_without_rustc("a_restricted_visibility_member_emits_the_receiver_equation_rust")
  {
    return;
  }
  assert_eq!(
    code("members_restricted.vlt"),
    code("members_restricted_twin.vlt")
  );
}

#[test]
fn a_member_under_its_type_emits_the_receiver_equation_rust() {
  if support::skip_without_rustc("a_member_under_its_type_emits_the_receiver_equation_rust") {
    return;
  }
  assert_eq!(
    code("members_under_type.vlt"),
    code("members_receiver_twin.vlt")
  );
}

#[test]
fn it_is_the_whole_receiver_inside_a_member() {
  if support::skip_without_rustc("it_is_the_whole_receiver_inside_a_member") {
    return;
  }
  assert_eq!(code("members_it.vlt"), code("members_it_twin.vlt"));
}

#[test]
fn a_class_block_under_a_type_emits_the_receiver_equation_rust() {
  if support::skip_without_rustc("a_class_block_under_a_type_emits_the_receiver_equation_rust") {
    return;
  }
  assert_eq!(
    code("members_class_block.vlt"),
    code("members_class_block_twin.vlt")
  );
}

#[test]
fn a_class_block_with_type_arguments_emits_the_instance_rust() {
  if support::skip_without_rustc("a_class_block_with_type_arguments_emits_the_instance_rust") {
    return;
  }
  assert_eq!(
    code("members_class_block_args.vlt"),
    code("members_class_block_args_twin.vlt")
  );
}

#[test]
fn a_member_under_a_generic_type_emits_the_receiver_equation_rust() {
  if support::skip_without_rustc("a_member_under_a_generic_type_emits_the_receiver_equation_rust") {
    return;
  }
  assert_eq!(
    code("members_generic.vlt"),
    code("members_generic_twin.vlt")
  );
}

#[test]
fn a_member_under_a_sum_type_emits_the_receiver_equation_rust() {
  if support::skip_without_rustc("a_member_under_a_sum_type_emits_the_receiver_equation_rust") {
    return;
  }
  assert_eq!(code("members_sum.vlt"), code("members_sum_twin.vlt"));
}

#[test]
fn a_member_whose_receiver_is_not_first_emits_the_receiver_equation_rust() {
  if support::skip_without_rustc(
    "a_member_whose_receiver_is_not_first_emits_the_receiver_equation_rust",
  ) {
    return;
  }
  assert_eq!(
    code("members_nonfirst_under_type.vlt"),
    code("members_nonfirst_twin.vlt")
  );
}

#[test]
fn a_member_under_a_newtype_and_a_union_emits_the_receiver_equation_rust() {
  if support::skip_without_rustc(
    "a_member_under_a_newtype_and_a_union_emits_the_receiver_equation_rust",
  ) {
    return;
  }
  assert_eq!(
    code("members_newtype.vlt"),
    code("members_newtype_twin.vlt")
  );
}

#[test]
fn an_owned_receiver_member_emits_bare_self_like_its_twin() {
  if support::skip_without_rustc("an_owned_receiver_member_emits_bare_self_like_its_twin") {
    return;
  }
  let owned = code("members_owned.vlt");
  assert_eq!(owned, code("members_owned_twin.vlt"));
  assert!(!owned.contains("self:"), "{owned}");
}

#[test]
fn a_receiver_written_as_its_type_in_an_instance_and_inherent_block_emits_self() {
  if support::skip_without_rustc(
    "a_receiver_written_as_its_type_in_an_instance_and_inherent_block_emits_self",
  ) {
    return;
  }
  assert_eq!(
    code("self_receiver_instance.vlt"),
    code("self_receiver_instance_twin.vlt")
  );
}

#[test]
fn a_receiver_written_mut_self_emits_a_mutable_owned_receiver() {
  if support::skip_without_rustc("a_receiver_written_mut_self_emits_a_mutable_owned_receiver") {
    return;
  }
  let written = code("members_mut_self.vlt");
  assert_eq!(written, code("members_mut_self_twin.vlt"));
  assert!(written.contains("(mut self, "), "{written}");
}
