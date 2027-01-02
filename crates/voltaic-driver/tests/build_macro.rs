//! The `voltaic!` macro `voltaic_driver::build` writes to `OUT_DIR/voltaic.rs`,
//! and the module list `listing` writes, compiled by a real rustc.
//!
//! A crate's build script writes these files and the crate's own code includes
//! them, so what has to hold is that rustc accepts every arm of the macro and
//! that the modules it declares are the generated files. The test stands up an
//! `OUT_DIR` of hand-written "generated" files, compiles a `main.rs` that uses
//! each arm with `OUT_DIR` set in rustc's environment (which is where `env!`
//! reads it), and runs the program.

use std::path::{Path, PathBuf};
use std::process::Command;

use voltaic_driver::build::{listing, write_include_macro};
use voltaic_driver::rustc_path;

struct Scratch(PathBuf);

impl Drop for Scratch {
  fn drop(&mut self) {
    std::fs::remove_dir_all(&self.0).ok();
  }
}

fn write(path: &Path, text: &str) {
  std::fs::create_dir_all(path.parent().expect("a parent")).expect("should create a directory");
  std::fs::write(path, text).expect("should write a file");
}

const MAIN: &str = r#"
include!(concat!(env!("OUT_DIR"), "/voltaic.rs"));

voltaic!(
    /// A documented public module.
    #[allow(dead_code)]
    pub greet
);
voltaic!(report, store,);
voltaic!("tests" => case, other_case);
voltaic!(pub changes in "changes");
voltaic!(include app);

fn main() {
    let listed: u32 = changes::all().iter().sum();
    let total = greet::one() + report::two() + store::three() + case::four() + other_case::five()
        + listed + six();
    std::process::exit(if total == 1 + 2 + 3 + 4 + 5 + 30 + 6 { 0 } else { 1 });
}
"#;

#[test]
fn every_arm_of_the_macro_compiles_and_includes_the_generated_files() {
  let root = std::env::temp_dir().join(format!("voltaic-build-macro-{}", std::process::id()));
  std::fs::remove_dir_all(&root).ok();
  let scratch = Scratch(root);
  let out = scratch.0.join("out");

  write_include_macro(&{
    std::fs::create_dir_all(&out).expect("should create OUT_DIR");
    out.clone()
  });
  write(&out.join("greet.rs"), "pub fn one() -> u32 { 1 }\n");
  write(&out.join("report.rs"), "pub fn two() -> u32 { 2 }\n");
  write(&out.join("store.rs"), "pub fn three() -> u32 { 3 }\n");
  write(&out.join("tests/case.rs"), "pub fn four() -> u32 { 4 }\n");
  write(
    &out.join("tests/other_case.rs"),
    "pub fn five() -> u32 { 5 }\n",
  );
  write(&out.join("app.rs"), "fn six() -> u32 { 6 }\n");

  let changes = out.join("changes");
  write(
    &changes.join("a-first.rs"),
    "pub fn change() -> u32 { 10 }\n",
  );
  write(
    &changes.join("b-second.rs"),
    "pub fn change() -> u32 { 20 }\n",
  );
  let names = vec!["a-first".to_string(), "b-second".to_string()];
  write(
    &changes.join("mod.rs"),
    &listing(&names, &changes, "c_", Some(("change", "u32"))),
  );

  let main = scratch.0.join("main.rs");
  write(&main, MAIN);
  let binary = scratch.0.join("main");
  let rustc = rustc_path().expect("the toolchain should provide a rustc");
  let built = Command::new(rustc)
    .args(["--edition", "2024", "-o"])
    .arg(&binary)
    .arg(&main)
    .env("OUT_DIR", &out)
    .output()
    .expect("should run rustc");
  assert!(
    built.status.success(),
    "rustc refused the macro:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let ran = Command::new(&binary)
    .status()
    .expect("should run the program");
  assert!(ran.success(), "the modules are not the generated files");
}
