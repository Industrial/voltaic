//! A literate `.vlt.md` is translated, line for line, into the `.vlt` the
//! rest of the pipeline reads (Industrial/voltaic#158, owner ruling 1 and 2).
//!
//! Each case under `tests/literate/` is a pair:
//!
//! ```text
//! tests/literate/prose_rule.vlt.md   the Markdown
//! tests/literate/prose_rule.translated   the `.vlt` that `translate` makes of it
//! ```
//!
//! The expectation is the `.vlt` text, so a reader sees exactly the comments the
//! prose became. It is not named `.vlt` because `vlt-fmt.sh` holds every tracked
//! `.vlt` to the formatter, and an expectation is what the translation writes,
//! formatted or not. `VOLTAIC_UPDATE=1` rewrites the expectations and then fails, so
//! a change is reviewed rather than absorbed.

use std::path::{Path, PathBuf};

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/literate")
}

fn cases() -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(corpus())
    .expect("should read tests/literate")
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| voltaic_driver::is_literate(p))
    .collect();
  found.sort();
  found
}

fn expectation(source: &Path) -> PathBuf {
  voltaic_driver::replace_suffix(source, "translated")
}

#[test]
fn every_case_translates_to_its_expectation() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let cases = cases();
  assert!(!cases.is_empty(), "the literate corpus should not be empty");
  let mut updated = Vec::new();
  for source in &cases {
    let markdown = std::fs::read_to_string(source).expect("should read the case");
    let actual = voltaic_driver::translate(&markdown);
    let expected_path = expectation(source);
    if updating {
      let changed = std::fs::read_to_string(&expected_path).map_or(true, |prev| prev != actual);
      std::fs::write(&expected_path, &actual).expect("should write the expectation");
      if changed {
        updated.push(expected_path.display().to_string());
      }
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path).unwrap_or_else(|e| {
      panic!(
        "{} has no expectation ({e}); run with VOLTAIC_UPDATE=1",
        source.display()
      )
    });
    assert_eq!(
      actual,
      expected,
      "{} translated differently",
      source.display()
    );
  }
  assert!(
    updated.is_empty(),
    "updated {}; review the diff and re-run without VOLTAIC_UPDATE",
    updated.join(", ")
  );
}

/// Ruling 1: the translation keeps every line where it was, which is what lets
/// a diagnostic and a remapped rustc span name the Markdown line unchanged.
#[test]
fn the_translation_keeps_every_line_where_it_was() {
  for source in cases() {
    let markdown = std::fs::read_to_string(&source).expect("should read the case");
    let translated = voltaic_driver::translate(&markdown);
    assert_eq!(
      translated.split('\n').count(),
      markdown.split('\n').count(),
      "{} changed its line count",
      source.display()
    );
    for (line, (before, after)) in markdown.split('\n').zip(translated.split('\n')).enumerate() {
      let code = after.trim_start();
      if !after.is_empty() && !code.starts_with("--") {
        assert_eq!(
          before,
          after,
          "{} line {}: a code line must be copied as it is",
          source.display(),
          line + 1
        );
      }
    }
  }
}

/// `code_blocks`, which `voltaic fmt` formats, names exactly the lines the
/// translation copies as code: inside a block a line is kept as it is, outside
/// every block it is empty or a comment.
#[test]
fn the_code_blocks_are_the_lines_the_translation_keeps() {
  for source in cases() {
    let markdown = std::fs::read_to_string(&source).expect("should read the case");
    let translated = voltaic_driver::translate(&markdown);
    let blocks = voltaic_driver::code_blocks(&markdown);
    assert!(
      !blocks.is_empty() || !markdown.contains("```voltaic\n"),
      "{}",
      source.display()
    );
    for (line, (before, after)) in markdown.split('\n').zip(translated.split('\n')).enumerate() {
      let inside = blocks
        .iter()
        .any(|(start, end)| (*start..*end).contains(&line));
      if inside {
        assert_eq!(before, after, "{} line {}", source.display(), line + 1);
      } else {
        assert!(
          after.is_empty() || after.starts_with("--"),
          "{} line {}: `{after}` is outside every block but is not a comment",
          source.display(),
          line + 1
        );
      }
    }
  }
}

/// No case is left without its Markdown, and no Markdown without its case.
#[test]
fn every_expectation_has_its_case() {
  for entry in std::fs::read_dir(corpus()).expect("should read tests/literate") {
    let path = entry.expect("should read an entry").path();
    if voltaic_driver::is_literate(&path) {
      continue;
    }
    assert!(
      path.extension().is_some_and(|x| x == "translated"),
      "{} is neither a case nor an expectation",
      path.display()
    );
    assert!(
      path.with_extension("vlt.md").is_file(),
      "{} has no .vlt.md beside it",
      path.display()
    );
  }
}

#[test]
fn a_literate_name_drops_both_suffixes() {
  let path = Path::new("docs/tour.vlt.md");
  assert!(voltaic_driver::is_literate(path));
  assert_eq!(voltaic_driver::source_stem(path).as_deref(), Some("tour"));
  assert_eq!(
    voltaic_driver::replace_suffix(path, "vrs"),
    Path::new("docs/tour.vrs")
  );
  assert!(!voltaic_driver::is_literate(Path::new("README.md")));
  assert_eq!(
    voltaic_driver::replace_suffix(Path::new("a/main.vlt"), "rs"),
    Path::new("a/main.rs")
  );
}

#[test]
fn a_literate_file_and_a_vlt_of_the_same_stem_are_twins() {
  let dir = std::env::temp_dir().join(format!("voltaic-literate-twin-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let literate = dir.join("tour.vlt.md");
  let plain = dir.join("tour.vlt");
  std::fs::write(&literate, "").expect("should write");
  assert_eq!(voltaic_driver::literate_twin(&literate), None);
  std::fs::write(&plain, "").expect("should write");
  assert_eq!(
    voltaic_driver::literate_twin(&literate),
    Some(plain.clone())
  );
  assert_eq!(
    voltaic_driver::literate_twin(&plain),
    Some(literate.clone())
  );
  std::fs::remove_dir_all(&dir).ok();
}
