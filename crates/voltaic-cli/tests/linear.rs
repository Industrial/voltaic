//! Linear types (#144): the mark costs one attribute and nothing else.
//!
//! The ticket's second acceptance criterion is that *the emitted Rust differs from
//! the unmarked program only by `#[must_use]`*. The check lives entirely in Voltaic,
//! because rustc cannot make it, so the Rust it hands rustc must be the program the
//! author would have written without the mark. This test builds
//! `examples/linear.vlt.md` twice — as written, and with its `@linear` lines removed —
//! and compares the two outputs with every `#[must_use]` line taken out of the first.
//!
//! The diagnostics side is the `tests/ui/linear_*.vlt` corpus.

mod support;

use std::path::PathBuf;

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn without(text: &str, line: &str) -> String {
  text
    .lines()
    .filter(|l| l.trim() != line)
    .map(|l| format!("{l}\n"))
    .collect()
}

#[test]
fn the_mark_adds_must_use_and_nothing_else() {
  let path = workspace_root().join("examples").join("linear.vlt.md");
  let text = std::fs::read_to_string(&path).expect("should read examples/linear.vlt.md");
  let source = voltaic_driver::voltaic_text(&path, text);
  let unmarked = without(&source, "@linear");
  assert_ne!(unmarked, source, "the example should carry `@linear`");

  let marked = support::transpile("linear.vlt").rust.clone();
  let plain = support::transpile_source("linear_unmarked", &unmarked);

  let attributes = |text: &str| text.lines().filter(|l| l.trim() == "#[must_use]").count();
  assert_eq!(
    attributes(&marked),
    source.lines().filter(|l| l.trim() == "@linear").count(),
    "each `@linear` should become exactly one `#[must_use]`"
  );
  assert_eq!(
    attributes(&plain),
    0,
    "the unmarked program should carry no `#[must_use]`"
  );
  assert_eq!(without(&marked, "#[must_use]"), plain);
}
