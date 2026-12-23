//! A ranged `data` that derives `Deserialize` decodes through its checked
//! constructor (Industrial/voltaic#600), and one that does not is unchanged.
//!
//! `tests/ranged_deserialize/percent.vlt.md` declares both. The generated Rust
//! names nothing beyond what the program derives: `try_from` is serde's own
//! attribute, and the error is a `String`.

mod support;

use std::path::Path;

fn generated() -> String {
  let source =
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/ranged_deserialize/percent.vlt.md");
  support::transpile_path(&source).rust.clone()
}

#[test]
fn a_deserialising_range_goes_through_try_from() {
  let rust = generated();
  assert!(
    rust.contains("#[serde(try_from = \"u8\")]\n#[repr(transparent)]\nstruct Percent(u8);"),
    "got:\n{rust}"
  );
  assert!(
    rust.contains("impl TryFrom<u8> for Percent {"),
    "got:\n{rust}"
  );
  assert!(
    rust.contains("Percent::new(value).ok_or_else("),
    "got:\n{rust}"
  );
}

#[test]
fn a_range_that_does_not_deserialise_gets_no_serde_attribute() {
  let rust = generated();
  assert_eq!(rust.matches("serde(").count(), 1, "got:\n{rust}");
  assert!(!rust.contains("TryFrom<u8> for Level"), "got:\n{rust}");
}
