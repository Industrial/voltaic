//! Every code sample in `README.md` is an excerpt of a gated program (#641).
//!
//! The README is the first thing a reader sees, and at 3.0.0 most of its samples
//! were Voltaic 1 or 2 spelling that no longer compiled — `self`, the `instance`
//! header, `deriving`, `|>`, `case … of` — and one, a `#{name}` hole, built and
//! printed the wrong text. Nothing read the README, so nothing noticed.
//!
//! So a `voltaic` block must be a run of consecutive lines of some
//! `examples/*.vlt`, which `examples.rs` and `run.rs` build and run, and a `rust`
//! block a run of consecutive lines of some `tests/golden/*.vrs`, which is what
//! those examples compile to. An excerpt may be indented as it is in the file,
//! because it is compared line for line, exactly.

use std::fs;
use std::path::{Path, PathBuf};

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// The fenced blocks of `text` whose info string is `lang`, each with the line
/// its fence opens on.
fn blocks(text: &str, lang: &str) -> Vec<(usize, Vec<String>)> {
  let mut found = Vec::new();
  let mut current: Option<(usize, Vec<String>)> = None;
  for (number, line) in text.lines().enumerate() {
    match current.take() {
      Some((start, body)) if line.trim_start().starts_with("```") => found.push((start, body)),
      Some((start, mut body)) => {
        body.push(line.to_string());
        current = Some((start, body));
      }
      None if line.trim() == format!("```{lang}") => current = Some((number + 1, Vec::new())),
      None => {}
    }
  }
  found
}

/// The lines of every file under `dir` with extension `ext`, or `ext` then
/// `.md` for a literate page.
fn corpus(dir: &Path, ext: &str) -> Vec<(PathBuf, Vec<String>)> {
  let plain = format!(".{ext}");
  let page = format!(".{ext}.md");
  let mut files: Vec<_> = fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("reading {}: {e}", dir.display()))
    .map(|entry| entry.expect("a directory entry").path())
    .filter(|path| {
      let name = path
        .file_name()
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_default();
      name.ends_with(&plain) || name.ends_with(&page)
    })
    .collect();
  files.sort();
  files
    .into_iter()
    .map(|path| {
      let text =
        fs::read_to_string(&path).unwrap_or_else(|e| panic!("reading {}: {e}", path.display()));
      (path, text.lines().map(str::to_string).collect())
    })
    .collect()
}

fn is_excerpt(block: &[String], file: &[String]) -> bool {
  !block.is_empty() && file.windows(block.len()).any(|window| window == block)
}

fn check(lang: &str, dir: &str, ext: &str) -> usize {
  let root = workspace_root();
  let readme = fs::read_to_string(root.join("README.md")).expect("README.md");
  let files = corpus(&root.join(dir), ext);
  let samples = blocks(&readme, lang);
  let strays: Vec<String> = samples
    .iter()
    .filter(|(_, body)| !files.iter().any(|(_, lines)| is_excerpt(body, lines)))
    .map(|(line, body)| {
      format!(
        "README.md:{line}: {}",
        body.first().map_or("", String::as_str)
      )
    })
    .collect();
  assert!(
    strays.is_empty(),
    "these ```{lang} blocks in README.md are not an excerpt of any {dir}/*.{ext}, so nothing \
     builds them; copy them from a program that runs:\n  {}",
    strays.join("\n  ")
  );
  samples.len()
}

#[test]
fn every_voltaic_sample_is_an_excerpt_of_an_example() {
  assert!(
    check("voltaic", "examples", "vlt") > 0,
    "README.md has no ```voltaic block"
  );
}

#[test]
fn every_rust_sample_is_an_excerpt_of_a_golden() {
  check("rust", "tests/golden", "vrs");
}
