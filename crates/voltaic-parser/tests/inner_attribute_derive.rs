//! Industrial/voltaic#580: an inner attribute, a blank line, then `@derive`
//! was reported as `VLT0103` on the `feat/3.0-batch-2` branch and did not
//! survive the merge. Each fixture under `tests/inner_attribute_derive/` has
//! that shape, and each must parse to the data declaration that follows it.

use std::path::PathBuf;
use voltaic_ast::Item;

fn data_name(name: &str) -> String {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/inner_attribute_derive")
    .join(name);
  let source = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let source = voltaic_lexer::voltaic_text(&path, source);
  let program = voltaic_parser::parse_source(&source)
    .unwrap_or_else(|e| panic!("{} should parse: {e:?}", path.display()));
  program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Data(d) => Some(d.name.text.clone()),
      _ => None,
    })
    .unwrap_or_else(|| panic!("{} should hold a data declaration", path.display()))
}

#[test]
fn an_export_attribute_then_a_blank_line_then_derive_parses() {
  assert_eq!(data_name("export_blank_derive.vlt.md"), "P");
}

#[test]
fn a_propagate_attribute_then_a_blank_line_then_derive_parses() {
  assert_eq!(data_name("propagate_blank_derive.vlt.md"), "Q");
}

#[test]
fn two_blank_lines_before_a_public_data_parse() {
  assert_eq!(data_name("two_blank_lines.vlt.md"), "R");
}
