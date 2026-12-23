//! The compiler never writes a `clone` the program did not.
//!
//! Plan 96 criterion 4, Industrial/voltaic#162. Implicit cloning is declined
//! non-negotiably (doc 01 §25.1, and the charter reversal in doc 92 leaves it
//! standing): when no mode assignment satisfies every use, the answer is a
//! diagnostic, never a clone. Mode inference is exactly the pass that would be
//! tempted to insert one, so this holds it to the rule over every corpus whose
//! generated Rust exists:
//!
//! - `tests/golden/*.vrs`, which `examples.rs` keeps equal to what
//!   `examples/*.vlt` emits, so it covers both directories at once;
//! - `benchmarks/pairs/*.vlt`, built here, since their `.rs` is the
//!   hand-written baseline rather than the compiler's output.
//!
//! The count is of the identifier `clone`, as a whole word, on both sides.
//! Comments and string literals reach the `.vrs` as written, so they count the
//! same on both sides and cannot hide an inserted call. `Clone` in a derive is
//! a different word and is not counted.

mod support;

use std::path::{Path, PathBuf};

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn files(dir: &Path, extension: &str) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| {
      let name = p
        .file_name()
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default();
      name.ends_with(&format!(".{extension}")) || name.ends_with(&format!(".{extension}.md"))
    })
    .collect();
  found.sort();
  found
}

fn is_word(c: char) -> bool {
  c.is_alphanumeric() || c == '_'
}

/// How many times `clone` appears as a whole identifier.
fn clones(text: &str) -> usize {
  text
    .match_indices("clone")
    .filter(|(at, word)| {
      let before = text[..*at].chars().next_back().is_none_or(|c| !is_word(c));
      let after = text[at + word.len()..]
        .chars()
        .next()
        .is_none_or(|c| !is_word(c));
      before && after
    })
    .count()
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn excess(source: &Path, written: &str, generated: &str) -> Option<String> {
  let (w, g) = (clones(written), clones(generated));
  (g > w).then(|| {
    format!(
      "{}: the source writes {w} `clone`, the Rust has {g}",
      source.display()
    )
  })
}

#[test]
fn the_counter_counts_whole_words_only() {
  assert_eq!(
    clones("x.clone() .clone y Clone cloned clone_from a_clone"),
    2
  );
  assert_eq!(clones("clone"), 1);
}

#[test]
fn no_golden_has_more_clones_than_its_example() {
  let root = workspace_root();
  let goldens = files(&root.join("tests/golden"), "vrs");
  assert!(
    !goldens.is_empty(),
    "tests/golden should hold the examples' output"
  );
  let mut failures = Vec::new();
  for golden in goldens {
    let stem = golden
      .file_stem()
      .expect("a stem")
      .to_string_lossy()
      .to_string();
    // A literate example's golden has the same stem (Industrial/voltaic#158).
    let plain = root.join("examples").join(format!("{stem}.vlt"));
    let literate = root.join("examples").join(format!("{stem}.vlt.md"));
    let source = if literate.exists() { literate } else { plain };
    assert!(
      source.exists(),
      "{} has no example at {}",
      golden.display(),
      source.display()
    );
    failures.extend(excess(&source, &read(&source), &read(&golden)));
  }
  assert!(
    failures.is_empty(),
    "implicit clones:\n{}",
    failures.join("\n")
  );
}

#[test]
fn no_benchmark_pair_emits_more_clones_than_it_writes() {
  let pairs = files(&workspace_root().join("benchmarks/pairs"), "vlt");
  assert!(
    !pairs.is_empty(),
    "benchmarks/pairs should hold the benchmark programs"
  );
  let mut failures = Vec::new();
  for source in pairs {
    let case = support::transpile_path(&source);
    failures.extend(excess(&source, &read(&source), &case.rust));
  }
  assert!(
    failures.is_empty(),
    "implicit clones:\n{}",
    failures.join("\n")
  );
}
