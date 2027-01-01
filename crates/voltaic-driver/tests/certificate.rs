//! Row inference over a lifted dependency (Industrial/voltaic#533, doc 93 §10.20).
//!
//! `tests/certificate/lifted.vlt` is `voltaic lift`'s output for
//! `tests/certificate/lifted.rs`, kept beside it so the certificate can be read
//! against the Rust it came from. `certify` gives each definition its row, adds
//! the `panic` of a standard macro the row walker does not count, and marks a
//! row unknown where Voltaic cannot read it.

use std::path::{Path, PathBuf};

use voltaic_driver::{
  Certificate, Certified, certificate_key, certificate_text, certify, read_certificate,
};

fn lifted() -> (PathBuf, String) {
  let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/certificate/lifted.vlt");
  let text = std::fs::read_to_string(&path).expect("should read the lifted fixture");
  (path, text)
}

fn item<'a>(items: &'a [Certified], name: &str) -> &'a Certified {
  items
    .iter()
    .find(|i| i.name == name)
    .unwrap_or_else(|| panic!("no item `{name}` in {items:#?}"))
}

#[test]
fn each_definition_has_its_row_and_what_cannot_be_read_is_unknown() {
  let (path, text) = lifted();
  let items = certify("src/lib.rs", &path, &text);
  let first = item(&items, "first");
  assert_eq!(first.row, vec!["panic".to_string()], "`unwrap` panics");
  assert_eq!(first.unknown, None);
  let halve = item(&items, "halve");
  assert_eq!(
    halve.row,
    vec!["panic".to_string()],
    "`panic!` panics, though the row walker does not count it"
  );
  assert_eq!(halve.unknown, None);
  assert!(
    item(&items, "apply").unknown.is_some(),
    "a call through `&dyn Fn` has no row to read"
  );
  assert_eq!(
    item(&items, "three").unknown.as_deref(),
    Some("it calls the macro `sum!`, whose expansion Voltaic does not read")
  );
  assert_eq!(
    item(&items, "impl Meters").unknown.as_deref(),
    Some("it is kept in a `rust` block, which Voltaic does not read")
  );
  assert!(item(&items, "macro_rules! sum").unknown.is_some());
  assert!(
    !items.iter().any(|i| i.name.starts_with("struct")),
    "a struct that derives nothing runs no code:\n{items:#?}"
  );
}

#[test]
fn a_certificate_reads_back_as_it_was_written() {
  let (path, text) = lifted();
  let written = Certificate {
    package: "panicky".to_string(),
    version: "0.2.0".to_string(),
    features: vec!["default".to_string()],
    items: certify("src/lib.rs", &path, &text),
  };
  let back = read_certificate(&certificate_text(&written));
  assert_eq!(back, Some(written));
  assert_eq!(read_certificate("not a certificate\n"), None);
}

#[test]
fn the_key_changes_with_the_version_the_features_and_the_source() {
  let files = vec![("src/lib.rs".to_string(), "pub fn f() {}".to_string())];
  let edited = vec![("src/lib.rs".to_string(), "pub fn f() { }".to_string())];
  let base = certificate_key("tinydep", "0.1.0", &[], &files);
  assert_eq!(base, certificate_key("tinydep", "0.1.0", &[], &files));
  assert_ne!(base, certificate_key("tinydep", "0.1.1", &[], &files));
  assert_ne!(
    base,
    certificate_key("tinydep", "0.1.0", &["fast".to_string()], &files)
  );
  assert_ne!(base, certificate_key("tinydep", "0.1.0", &[], &edited));
}
