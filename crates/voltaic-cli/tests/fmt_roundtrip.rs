//! `build(fmt(x)) == build(x)` for every corpus source the formatter accepts.
//!
//! Industrial/voltaic#329, the formatter half of #42. A formatter that changes
//! meaning (#18) shows as a different generated Rust, so each source is built
//! as written, formatted in a scratch copy of its directory, and built again;
//! the two output directories must hold the same files with the same text.
//!
//! One rewrite is exempt from identical Rust by owner decision (#312, 2026-12-09):
//! a pattern-only guard ladder becomes equations, and its emitted `if let` chain
//! becomes a `match` with a generated parameter name. The behaviour of such a
//! file is what must not change, and that is gated by the `.stdout` of `run` and
//! `examples` staying byte-identical and by `fmt_rewrites`. Every ladder in this
//! corpus is already rewritten and canonical, so formatting it again is the
//! identity and the text comparison below holds for all of it; a source that is
//! not yet canonical and holds such a ladder is formatted once, with its `.vrs`
//! reviewed as `if let` to `match` only, before it joins the corpus.
//!
//! The corpus is the one `generated_snapshot.rs` walks plus `examples/`. The
//! files `vlt-fmt.sh` excludes are skipped here for the same reasons (each is
//! a deliberately non-canonical or non-parsing fixture), and a file the
//! compiler rejects as written has no build to compare, so it is skipped too.
//!
//! The formatted copy lives inside the repository, because name resolution
//! reads the project around a file (a bare `HashMap` gets its `use` only inside
//! the repository), and a copy under `/tmp` builds differently for that reason
//! alone. It lives under `target/` rather than beside the original, because a
//! corpus directory another test lists, such as `tests/run/`, would otherwise
//! hold it while that test runs (#766). `mirror` says how it is placed.

use std::path::{Path, PathBuf};
use std::process::Command;

const ROOTS: [&str; 5] = [
  "tests",
  "benchmarks",
  "docs/canonical",
  "crates",
  "examples",
];

const EXCLUDED_DIRS: [&str; 11] = [
  "crates/voltaic-cli/tests/fmt_literate/",
  "crates/voltaic-driver/tests/literate/",
  "crates/voltaic-lsp/tests/literate/",
  "crates/voltaic-cli/tests/migrate/v2/",
  "crates/voltaic-cli/tests/hash/",
  "crates/voltaic-cli/tests/ui/",
  "tests/unreachable/",
  "tests/probes/",
  "crates/voltaic-lexer/tests/macro_body/",
  "crates/voltaic-fmt/tests/fmt/",
  "crates/voltaic-mcp/tests/fixtures/",
];

const EXCLUDED_FILES: [&str; 22] = [
  "docs/canonical/variants.vlt",
  "examples/lexical.vlt",
  "crates/voltaic-cli/tests/check/syntax.vlt",
  "crates/voltaic-cli/tests/check/column_in_line.vlt",
  "crates/voltaic-cli/tests/run/dot_chain_lines.vlt",
  "crates/voltaic-cli/tests/run/short_lambdas.vlt.md",
  "crates/voltaic-cli/tests/run/or_pattern.vlt",
  "crates/voltaic-cli/tests/migrate/attributes.vlt",
  "crates/voltaic-cli/tests/migrate/unformatted.vlt",
  "crates/voltaic-cli/tests/migrate/export_pub.vlt",
  "crates/voltaic-cli/tests/migrate/retired.vlt",
  "crates/voltaic-cli/tests/migrate/generation_one.vlt",
  "crates/voltaic-cli/tests/migrate/interpolation.vlt",
  "crates/voltaic-cli/tests/migrate/retired_else.vlt",
  "crates/voltaic-cli/tests/migrate/retired_try.vlt",
  "crates/voltaic-cli/tests/migrate/composition.vlt",
  "crates/voltaic-cli/tests/migrate/unspellable.vlt",
  "crates/voltaic-cli/tests/migrate/ladder_pipe.vlt",
  "crates/voltaic-cli/tests/migrate/multi_pipe.vlt",
  "crates/voltaic-cli/tests/migrate/pipeline.vlt",
  "crates/voltaic-cli/tests/migrate/compound.vlt",
  // The 3.x input of #511's `reassign` rewrite: it writes `count := count + k`,
  // which the formatter prints `count += k`, a compound assignment in the Rust.
  "crates/voltaic-cli/tests/migrate4/reassign/assigns.vlt.md",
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
    .filter(|p| !(p.starts_with("crates/") && p.contains("/vlt/")))
    .collect();
  rel.sort();
  rel
}

fn excluded(rel: &str) -> bool {
  EXCLUDED_DIRS.iter().any(|d| rel.starts_with(d))
    || EXCLUDED_FILES.iter().any(|f| !f.is_empty() && *f == rel)
}

fn voltaic(args: &[&Path]) -> std::process::Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .output()
    .expect("should run the voltaic binary")
}

fn build(input: &Path, out_dir: &Path) -> Option<String> {
  std::fs::create_dir_all(out_dir).expect("should make an output directory");
  let out = out_dir.join("out.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(input)
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run the voltaic binary");
  if !run.status.success() {
    return None;
  }
  let mut names: Vec<_> = std::fs::read_dir(out_dir)
    .expect("should list the output directory")
    .flatten()
    .map(|e| e.path())
    .collect();
  names.retain(|p| {
    let name = p.to_string_lossy();
    !name.ends_with(".skel.json") && !name.ends_with(".vrs.map")
  });
  names.sort();
  let scrub = input.display().to_string();
  let mut text = String::new();
  for path in names {
    let body = std::fs::read_to_string(&path).unwrap_or_default();
    text.push_str(&format!(
      "--- {}\n{}\n",
      path.file_name().expect("a name").to_string_lossy(),
      body.replace(&scrub, "<src>")
    ));
  }
  Some(text)
}

fn copy_siblings(from: &Path, to: &Path) {
  std::fs::create_dir_all(to).expect("should make the copy directory");
  for entry in std::fs::read_dir(from)
    .expect("should list the directory")
    .flatten()
  {
    let path = entry.path();
    if path.is_file() {
      std::fs::copy(&path, to.join(entry.file_name())).expect("should copy a sibling");
    } else if path.is_dir() && !entry.file_name().to_string_lossy().starts_with('.') {
      copy_siblings(&path, &to.join(entry.file_name()));
    }
  }
}

/// The directory under `copies` that stands for `original`'s. A source inside
/// a package is placed at its path within the package, beside a copy of the
/// package's `Cargo.toml` at `copies`; for a crate under `crates/` that is as
/// many levels below the root as the original, which matters because the
/// driver climbs at most eight levels to find the workspace. Any other source
/// keeps its path relative to the repository.
fn mirror(root: &Path, original: &Path, copies: &Path) -> PathBuf {
  std::fs::remove_dir_all(copies).ok();
  std::fs::create_dir_all(copies).expect("should make the copies directory");
  let rel = original
    .parent()
    .expect("a parent")
    .strip_prefix(root)
    .expect("under the root");
  for package in rel.ancestors().filter(|p| !p.as_os_str().is_empty()) {
    let manifest = root.join(package).join("Cargo.toml");
    if std::fs::read_to_string(&manifest).is_ok_and(|t| t.contains("[package]")) {
      std::fs::copy(&manifest, copies.join("Cargo.toml")).expect("should copy the manifest");
      return copies.join(rel.strip_prefix(package).expect("an ancestor"));
    }
  }
  copies.join(rel)
}

#[test]
fn building_the_formatted_source_generates_the_same_rust_as_building_the_source() {
  let root = workspace_root();
  let scratch = std::env::temp_dir().join(format!("voltaic-fmt-roundtrip-{}", std::process::id()));
  std::fs::remove_dir_all(&scratch).ok();
  let copies = root
    .join("target")
    .join(format!("fmt-roundtrip-{}", std::process::id()));
  std::fs::remove_dir_all(&copies).ok();
  let mut checked = 0usize;
  let mut skipped: Vec<String> = Vec::new();
  let mut broken: Vec<String> = Vec::new();

  for (n, rel) in corpus().iter().enumerate() {
    if excluded(rel) {
      skipped.push(format!("{rel}: excluded by vlt-fmt.sh"));
      continue;
    }
    let original = root.join(rel);
    let Some(before) = build(&original, &scratch.join(format!("{n}/before-out"))) else {
      skipped.push(format!("{rel}: the compiler rejects it as written"));
      continue;
    };
    let copy_dir = mirror(&root, &original, &copies);
    copy_siblings(original.parent().expect("a parent"), &copy_dir);
    let copy = copy_dir.join(original.file_name().expect("a file name"));
    let formatted = voltaic(&[Path::new("fmt"), &copy]);
    if !formatted.status.success() {
      std::fs::remove_dir_all(&copy_dir).ok();
      skipped.push(format!("{rel}: the formatter rejects it"));
      continue;
    }
    let after = build(&copy, &scratch.join(format!("{n}/after-out")));
    std::fs::remove_dir_all(&copy_dir).ok();
    checked += 1;
    if after.as_deref() != Some(before.as_str()) {
      broken.push(rel.clone());
    }
  }
  std::fs::remove_dir_all(&scratch).ok();
  std::fs::remove_dir_all(&copies).ok();

  eprintln!("round-tripped {checked} files; skipped {}:", skipped.len());
  for line in &skipped {
    eprintln!("  {line}");
  }
  assert!(
    checked >= 100,
    "only {checked} files round-tripped; the corpus walk broke"
  );
  assert!(
    broken.is_empty(),
    "voltaic fmt changed what these build to (Industrial/voltaic#18):\n  {}",
    broken.join("\n  ")
  );
}
