//! The book's language pages, held to the compiler (Industrial/voltaic#490).
//!
//! Every fenced `voltaic` block under `www/src/language/` is either a lone
//! `{{#include ../../../examples/<name>.vlt}}` or, since doc 110 - 112, inline
//! literate source. The pages stay `.md` because mdBook renders only that
//! name, so this test treats each page as literate source itself:
//!
//! - an include must name an example that exists, has a golden `.vrs`, and
//!   builds with `voltaic build` (the examples tests then run it);
//! - inline `voltaic` blocks, with no `ignore` in the info string, are the
//!   page's code and are built together as one module, exactly as a
//!   `.vlt.md` would be;
//! - a block marked `voltaic ignore` is prose, as in a literate file;
//! - an example that is itself literate (`examples/<name>.vlt.md`, doc 137 §5)
//!   is included whole, outside any fence, as `{{#include ….vlt.md:2:}}`, and is
//!   held to the same three conditions as a fenced include.
//!
//! A broken book example therefore fails here rather than shipping.

mod support;

use std::collections::BTreeSet;
use std::path::{Path, PathBuf};
use std::process::Command;

const NOT_PARSEABLE: [&str; 1] = ["lexical.vlt"];

fn root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn pages() -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(root().join("www/src/language"))
    .expect("www/src/language should exist")
    .map(|e| e.expect("a directory entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "md"))
    .collect();
  found.sort();
  found
}

struct Block {
  info: String,
  body: Vec<String>,
}

fn blocks(text: &str) -> Vec<Block> {
  let mut out = Vec::new();
  let mut open: Option<Block> = None;
  for line in text.lines() {
    if let Some(info) = line.strip_prefix("```") {
      match open.take() {
        Some(done) => out.push(done),
        None => {
          open = Some(Block {
            info: info.trim().to_string(),
            body: Vec::new(),
          })
        }
      }
    } else if let Some(b) = open.as_mut() {
      b.body.push(line.to_string());
    }
  }
  out
}

fn counts_as_code(info: &str) -> bool {
  let mut words = info.split_whitespace();
  words.next() == Some("voltaic") && !words.any(|w| w == "ignore")
}

fn include_targets(body: &[String]) -> Option<Vec<String>> {
  let lines: Vec<&String> = body.iter().filter(|l| !l.trim().is_empty()).collect();
  if lines.is_empty() {
    return None;
  }
  lines
    .into_iter()
    .map(|line| {
      let inner = line
        .trim()
        .strip_prefix("{{#include ")?
        .strip_suffix("}}")?;
      Some(inner.split(':').next()?.to_string())
    })
    .collect()
}

/// The literate examples a page includes whole: a `{{#include ….vlt.md:2:}}`
/// line outside every fence (doc 137 §5). The example brings its own prose and
/// its own `voltaic` blocks, and `:2:` leaves its heading behind.
fn literate_includes(text: &str) -> Vec<String> {
  let mut found = Vec::new();
  let mut fenced = false;
  for line in text.lines() {
    if line.starts_with("```") {
      fenced = !fenced;
      continue;
    }
    if fenced {
      continue;
    }
    let Some(inner) = line
      .trim()
      .strip_prefix("{{#include ")
      .and_then(|rest| rest.strip_suffix("}}"))
    else {
      continue;
    };
    let target = inner.split(':').next().unwrap_or("");
    if target.ends_with(".vlt.md") {
      found.push(target.to_string());
    }
  }
  found
}

fn build(source: &Path, out: &Path) {
  let result = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(source)
    .arg("-o")
    .arg(out)
    .output()
    .expect("should run the voltaic binary");
  assert!(
    result.status.success(),
    "voltaic build failed on {}:\n{}",
    source.display(),
    String::from_utf8_lossy(&result.stderr)
  );
}

#[test]
fn every_include_in_a_language_page_names_a_built_example() {
  let mut examples = BTreeSet::new();
  for page in pages() {
    let text = std::fs::read_to_string(&page).expect("should read the page");
    let fenced = blocks(&text)
      .into_iter()
      .filter(|block| counts_as_code(&block.info))
      .filter_map(|block| include_targets(&block.body));
    for targets in fenced.chain(std::iter::once(literate_includes(&text))) {
      for target in targets {
        let resolved = page.parent().expect("a parent").join(&target);
        assert!(
          resolved.is_file(),
          "{} includes {target}, which does not exist",
          page.display()
        );
        let name = resolved
          .file_name()
          .expect("a name")
          .to_string_lossy()
          .to_string();
        assert!(
          resolved
            .canonicalize()
            .expect("a real path")
            .starts_with(root().join("examples").canonicalize().expect("examples/")),
          "{} includes {target}, which is not under examples/",
          page.display()
        );
        examples.insert(name);
      }
    }
  }
  assert!(
    !examples.is_empty(),
    "the language pages should include examples"
  );

  let dir = std::env::temp_dir().join(format!("voltaic-book-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  for name in examples {
    if NOT_PARSEABLE.contains(&name.as_str()) {
      continue;
    }
    let golden = root()
      .join("tests/golden")
      .join(support::beside(Path::new(&name), "vrs"));
    assert!(golden.is_file(), "{name} has no golden file");
    build(&root().join("examples").join(&name), &dir.join("out.vrs"));
  }
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn the_inline_voltaic_blocks_of_each_language_page_build_as_one_module() {
  let dir = std::env::temp_dir().join(format!("voltaic-book-inline-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  for page in pages() {
    let text = std::fs::read_to_string(&page).expect("should read the page");
    let inline = blocks(&text)
      .iter()
      .any(|b| counts_as_code(&b.info) && include_targets(&b.body).is_none());
    if !inline {
      continue;
    }
    let stem = page.file_stem().expect("a stem").to_string_lossy();
    let literate = dir.join(format!("{stem}.vlt.md"));
    let mut ignored = text.clone();
    for block in blocks(&text) {
      if counts_as_code(&block.info) && include_targets(&block.body).is_some() {
        let body = block.body.join("\n");
        ignored = ignored.replace(
          &format!("```voltaic\n{body}\n```"),
          &format!("```voltaic ignore\n{body}\n```"),
        );
      }
    }
    std::fs::write(&literate, ignored).expect("should write the literate copy");
    build(&literate, &dir.join(format!("{stem}.vrs")));
  }
  let _ = std::fs::remove_dir_all(&dir);
}
