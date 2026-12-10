//! Members under their type (#320 PR 1): a member written under its `data`
//! block must emit the Rust of the receiver equation it lowers to.

mod support;

use std::path::Path;

fn code(name: &str) -> String {
  let path = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../../examples")
    .join(name);
  support::transpile_path(&path)
    .rust
    .lines()
    .filter(|l| !l.trim_start().starts_with("//") && !l.trim().is_empty())
    .collect::<Vec<_>>()
    .join("\n")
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
