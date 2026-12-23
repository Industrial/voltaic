//! Industrial/voltaic#54, doc 125 §5: a resumable block's `__VLT_SHAPE` folds
//! in the hashes of what the block calls.
//!
//! A stored state is resumed by `step`, and `step` runs the functions the
//! block names. A block whose own text is unchanged but whose callee was
//! edited is therefore not the block that wrote the state, and its shape must
//! say so. The four fixtures under `tests/resumable_shape/` differ from
//! `base.vlt` in exactly one place each.

use std::path::PathBuf;

use voltaic_ast::Item;
use voltaic_parser::parse_source;

/// The value of the `__VLT_SHAPE` constant the lowering emits for a fixture.
fn shape(name: &str) -> String {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/resumable_shape")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("the fixture should be readable");
  let mut program = parse_source(&source).expect("the fixture should parse");
  let analysis = voltaic_driver::analyse(&mut program);
  assert!(
    analysis.open.is_empty(),
    "{name}: nothing should be refused, got {:#?}",
    analysis.open
  );
  let found: Vec<String> = program
    .items
    .iter()
    .filter_map(|item| match item {
      Item::InlineRust(inline) if inline.code.contains("__VLT_SHAPE") => Some(inline.code.clone()),
      _ => None,
    })
    .collect();
  assert_eq!(found.len(), 1, "{name}: one shape constant, got {found:#?}");
  let value = found[0]
    .split_once("u64 = ")
    .and_then(|pair| pair.1.split_once(';'))
    .map(|pair| pair.0.to_string())
    .expect("the constant should carry a value");
  assert_ne!(value, "0", "{name}: the shape should be a real hash");
  value
}

#[test]
fn a_changed_callee_changes_the_shape() {
  assert_ne!(
    shape("base"),
    shape("callee"),
    "`price` is called by the block, so editing it must change the block's shape"
  );
}

#[test]
fn an_uncalled_function_leaves_the_shape_alone() {
  assert_eq!(
    shape("base"),
    shape("unrelated"),
    "`spare` is not reached from the block, so editing it must not change the shape"
  );
}

#[test]
fn a_renamed_local_leaves_the_shape_alone() {
  assert_eq!(
    shape("base"),
    shape("renamed"),
    "the hash is of the normalised definition, in which a local's name does not appear"
  );
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
