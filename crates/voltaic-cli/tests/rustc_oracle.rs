//! rustc as the oracle for the emitter, over every program Voltaic accepts.
//!
//! Industrial/voltaic#329, the fuzz slice of #42. A program `voltaic build`
//! accepts must emit Rust that rustc accepts (AGENTS.md: a program Lattice
//! accepts and rustc rejects is a Lattice bug). `voltaic check` runs rustc over
//! the emitted file as a binary crate, so a library fragment with no `main`
//! answers `E0601` and nothing else; that is the one code treated as accepted.
//!
//! The corpus is `examples/`, `benchmarks/` and `tests/` (minus the fixtures
//! that are meant to be rejected: `ui`, `unreachable`, `probes`), a fixed list
//! in a fixed order, so the run is deterministic and bounded by the corpus. The
//! crates' own tests are not swept: `tests/check/` there holds programs rustc is
//! supposed to reject, and `docs/canonical/` imports sibling modules a lone check
//! cannot resolve.

use std::path::{Path, PathBuf};
use std::process::Command;

const ROOTS: [&str; 3] = ["examples", "benchmarks", "tests"];

const REJECT_BY_DESIGN: [&str; 4] = [
  "tests/ui/",
  "tests/unreachable/",
  "tests/probes/",
  "tests/python_smoke/",
];

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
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
    .filter(|p| !REJECT_BY_DESIGN.iter().any(|d| p.starts_with(d)))
    .collect();
  rel.sort();
  rel
}

fn error_codes(stderr: &str) -> Vec<String> {
  let mut codes: Vec<String> = Vec::new();
  let mut rest = stderr;
  while let Some(at) = rest.find('E') {
    let tail = &rest[at + 1..];
    if tail.len() >= 4 && tail[..4].chars().all(|c| c.is_ascii_digit()) {
      let code = format!("E{}", &tail[..4]);
      if !codes.contains(&code) {
        codes.push(code);
      }
    }
    rest = tail;
  }
  codes.sort();
  codes
}

#[test]
fn rustc_accepts_what_the_emitter_writes_for_every_accepted_program() {
  let root = workspace_root();
  let scratch = std::env::temp_dir().join(format!("voltaic-rustc-oracle-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should make a scratch directory");
  let mut accepted = 0usize;
  let mut rejected_by_rustc: Vec<String> = Vec::new();

  for rel in corpus() {
    let input = root.join(&rel);
    let built = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .arg("build")
      .arg(&input)
      .arg("-o")
      .arg(scratch.join("out.vrs"))
      .output()
      .expect("should run the voltaic binary");
    if !built.status.success() {
      continue;
    }
    accepted += 1;
    let checked = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .arg("check")
      .arg("--plain")
      .arg(&input)
      .output()
      .expect("should run the voltaic binary");
    if checked.status.success() {
      continue;
    }
    let codes = error_codes(&String::from_utf8_lossy(&checked.stderr));
    if codes != ["E0601"] {
      rejected_by_rustc.push(format!("{rel}: {}", codes.join(",")));
    }
  }
  std::fs::remove_dir_all(&scratch).ok();

  assert!(
    accepted >= 50,
    "only {accepted} programs were accepted; the corpus walk broke"
  );
  assert!(
    rejected_by_rustc.is_empty(),
    "voltaic accepted these and rustc rejected what it emitted (a Lattice or emitter bug):\n  {}",
    rejected_by_rustc.join("\n  ")
  );
}
