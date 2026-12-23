//! Two siblings that define one function name with different arities each
//! fold their own callers correctly (Industrial/voltaic#671).
//!
//! `one.vlt.md` and `two.vlt.md` both publish `copied`, of two and three parameters.
//! `top_one.vlt.md` and `top_two.vlt.md` import it from the module they name, so the
//! `$` fold must use that module's arity and not give up on the clash.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/same_name_siblings")
    .join(name)
}

fn generated(label: &str, top: &str) -> String {
  let root = std::env::temp_dir().join(format!("voltaic-same-name-{}-{label}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(root.join("crates/sib/vlt")).expect("should create the workspace");
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for name in ["one.vlt.md", "two.vlt.md", top] {
    std::fs::copy(fixture(name), root.join("crates/sib/vlt").join(name))
      .expect("should copy a fixture");
  }
  let out = root.join("out.vrs");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("build")
    .arg(root.join("crates/sib/vlt").join(top))
    .arg("-o")
    .arg(&out)
    .output()
    .expect("should run voltaic");
  assert!(
    run.status.success(),
    "build failed: {}",
    String::from_utf8_lossy(&run.stderr)
  );
  let text = std::fs::read_to_string(&out).expect("should read the output");
  std::fs::remove_dir_all(&root).ok();
  text
}

#[test]
fn a_caller_folds_with_the_arity_of_the_module_it_imports_from_one() {
  let text = generated("one", "top_one.vlt.md");
  assert!(text.contains("copied(&a, &b)"), "got:\n{text}");
}

#[test]
fn a_caller_folds_with_the_arity_of_the_module_it_imports_from_two() {
  let text = generated("two", "top_two.vlt.md");
  assert!(text.contains("copied(&a, &b, &c)"), "got:\n{text}");
}
