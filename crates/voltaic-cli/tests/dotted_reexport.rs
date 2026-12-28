//! A dependency's `lib` re-exports a name with a dotted single-name
//! `pub import inner.Thing`, and a dependant that uses `Thing` without an
//! import still gets its implied `use upcrate::Thing;` (#702).
//!
//! `names.vlt.md`'s `imported_names` took an import's last name by splitting on
//! `::` only, so a dotted import was read whole, as the name `inner.Thing`, and
//! the dependant was never offered `Thing`. The `::` spelling beside it is the
//! control: it worked before and must still work.
//!
//! The sources are the files under `tests/dotted_reexport/`; the test copies them
//! into a scratch workspace under `target/`, since `workspace_above` needs a
//! `Cargo.toml` and a `crates/` beside it, and writes the manifests there.

use std::path::{Path, PathBuf};
use std::process::Command;

fn repo_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .parent()
    .and_then(Path::parent)
    .expect("the crate sits two levels below the repository root")
    .to_path_buf()
}

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/dotted_reexport")
    .join(name)
}

fn copy(from: &str, to: &Path) {
  std::fs::copy(fixture(from), to)
    .unwrap_or_else(|e| panic!("should copy {from} to {}: {e}", to.display()));
}

fn write(path: &Path, text: &str) {
  std::fs::write(path, text).unwrap_or_else(|e| panic!("should write {}: {e}", path.display()));
}

#[test]
fn a_dotted_single_name_reexport_is_offered_to_a_dependant() {
  let root = repo_root().join("target/dotted-reexport");
  let _ = std::fs::remove_dir_all(&root);
  let up = root.join("crates/upcrate");
  let down = root.join("crates/downcrate");
  for dir in [up.join("vlt"), down.join("vlt")] {
    std::fs::create_dir_all(&dir).expect("should create the scratch workspace");
  }
  write(&root.join("Cargo.toml"), "[workspace]\n");
  write(
    &up.join("Cargo.toml"),
    "[package]\nname = \"upcrate\"\nversion = \"0.1.0\"\nedition = \"2024\"\n",
  );
  write(
    &down.join("Cargo.toml"),
    "[package]\nname = \"downcrate\"\nversion = \"0.1.0\"\nedition = \"2024\"\n\n[dependencies]\nupcrate = { path = \"../upcrate\" }\n",
  );
  copy("upcrate/lib.vlt.md", &up.join("vlt/lib.vlt.md"));
  copy("upcrate/inner.vlt.md", &up.join("vlt/inner.vlt.md"));
  copy("upcrate/outer.vlt.md", &up.join("vlt/outer.vlt.md"));
  let show = down.join("vlt/show.vlt.md");
  copy("downcrate/show.vlt.md", &show);

  let out = Command::new(repo_root().join("target/debug/voltaic"))
    .arg("build")
    .arg(&show)
    .output()
    .expect("voltaic should run");
  assert!(
    out.status.success(),
    "voltaic build should succeed:\n{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let rust =
    std::fs::read_to_string(show.with_file_name("show.vrs")).expect("should read the Rust");
  assert!(
    rust.contains("use upcrate::Thing;"),
    "the dotted re-export should be imported:\n{rust}"
  );
  assert!(
    rust.contains("use upcrate::Other;"),
    "the `::` re-export should still be imported:\n{rust}"
  );
}
