//! The generated Rust of every corpus file, committed as one snapshot.
//!
//! Industrial/voltaic#42. `tests/golden/` pins the examples and `port.rs` pins
//! the compiler's own crates; this pins everything else a `.vlt` file lives in
//! (`tests/`, `benchmarks/`, `docs/canonical/` and each crate's `tests/`), so a
//! change to what the emitter writes for any of them shows in the PR diff of
//! `tests/snapshots/generated_rust.txt`, and a change nobody committed fails
//! this test.
//!
//! A file the compiler rejects is recorded as `!! rejected` with its first
//! diagnostic code, so a rejection that starts to compile (or the reverse) is as
//! visible as a changed line of Rust. One refused only for a 3.x spelling
//! (`VLT0118`, batch 10) is recorded as `!! retired` and the Rust the migrator
//! reads it as, so the emitter's output for the 3.x corpora stays pinned.
//!
//! Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test
//! generated_snapshot`, then review the diff.

use std::path::{Path, PathBuf};
use std::process::Command;

const ROOTS: [&str; 4] = ["tests", "benchmarks", "docs/canonical", "crates"];

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn snapshot_path() -> PathBuf {
  workspace_root().join("tests/snapshots/generated_rust.txt")
}

fn collect(dir: &Path, out: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    let name = entry.file_name().to_string_lossy().to_string();
    if path.is_dir() {
      if name != "target" && !name.starts_with('.') {
        collect(&path, out);
      }
    } else if path.extension().is_some_and(|x| x == "vlt")
      || path.to_string_lossy().ends_with(".vlt.md")
    {
      out.push(path);
    }
  }
}

fn corpus() -> Vec<String> {
  let root = workspace_root();
  let mut found = Vec::new();
  for r in ROOTS {
    collect(&root.join(r), &mut found);
  }
  let mut rel: Vec<String> = found
    .iter()
    .map(|p| {
      p.strip_prefix(&root)
        .expect("under the root")
        .to_string_lossy()
        .replace('\\', "/")
    })
    .filter(|p| !(p.starts_with("crates/") && p.contains("/vlt/")))
    .filter(|p| !p.starts_with("crates/voltaic-cli/tests/migrate/v2/"))
    .collect();
  rel.sort();
  rel
}

fn diagnostic_code(stderr: &str) -> String {
  stderr
    .find("VLT")
    .map(|at| {
      stderr[at..]
        .chars()
        .take_while(|c| c.is_ascii_alphanumeric())
        .collect()
    })
    .unwrap_or_else(|| "no-code".to_string())
}

fn generated(rel: &str, scratch: &Path) -> String {
  let out_path = scratch.join("out.vrs");
  let _ = std::fs::remove_file(&out_path);
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(workspace_root().join(rel))
    .arg("-o")
    .arg(&out_path)
    .output()
    .expect("should run the voltaic binary");
  let code = diagnostic_code(&String::from_utf8_lossy(&out.stderr));
  match std::fs::read_to_string(&out_path) {
    Ok(rust) if out.status.success() => rust,
    _ if code == "VLT0118" => retired(rel).unwrap_or_else(|| format!("!! rejected {code}\n")),
    _ => format!("!! rejected {code}\n"),
  }
}

/// A file refused for a retired spelling, read the way the migrator reads it
/// (`voltaic_driver::transpile`, doc 142 §9 OQ5). Most of these are a crate's
/// own test corpus, parsed by that crate's tests in 3.x, and the snapshot keeps
/// their Rust under a marker rather than losing it to one `!! rejected` line.
fn retired(rel: &str) -> Option<String> {
  let path = workspace_root().join(rel);
  let text = voltaic_driver::voltaic_text(&path, std::fs::read_to_string(&path).ok()?);
  let rust = voltaic_driver::transpile(&path, &text).ok()?;
  Some(format!(
    "!! retired VLT0118, read as `voltaic migrate` reads it\n{rust}"
  ))
}

fn render(scratch: &Path) -> String {
  let mut text = String::new();
  for rel in corpus() {
    text.push_str(&format!("=== {rel}\n"));
    let rust = generated(&rel, scratch);
    text.push_str(&rust);
    if !rust.ends_with('\n') {
      text.push('\n');
    }
  }
  text
}

#[test]
fn the_generated_rust_of_every_corpus_file_matches_the_snapshot() {
  let scratch = std::env::temp_dir().join(format!("voltaic-snapshot-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should create a scratch directory");
  let first = render(&scratch);
  let second = render(&scratch);
  let _ = std::fs::remove_dir_all(&scratch);
  assert_eq!(
    first, second,
    "the corpus should generate identically twice"
  );

  let path = snapshot_path();
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::create_dir_all(path.parent().expect("a parent")).expect("should create the dir");
    let changed = std::fs::read_to_string(&path).map_or(true, |prev| prev != first);
    std::fs::write(&path, &first).expect("should write the snapshot");
    assert!(
      !changed,
      "updated the snapshot; review the diff and re-run without VOLTAIC_UPDATE"
    );
    return;
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_default();
  if expected != first {
    let at = expected
      .lines()
      .zip(first.lines())
      .position(|(a, b)| a != b)
      .unwrap_or_else(|| expected.lines().count().min(first.lines().count()));
    panic!(
      "the generated Rust of the corpus changed (first difference at line {}).\n\
       If the change is intended: VOLTAIC_UPDATE=1 cargo test -p voltaic-cli \
       --test generated_snapshot, then review and commit tests/snapshots/generated_rust.txt",
      at + 1
    );
  }
}
