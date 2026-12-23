//! A class's requirements are published in its `.vlt.sig`, so an `instance` in
//! another file or another crate is signed from the class (Industrial/voltaic#33,
//! taking #31's triage Q5; doc 98 §10.16).
//!
//! # What this closes
//!
//! `voltaic_driver::settle_members` signs an unsigned instance member from the
//! class's `Requirement`, but only for a class declared earlier in the same file
//! (#187). An instance elsewhere had its members inferred alone, and AGENTS.md
//! records the symptom: `describe self = "a square"` infers `-> &str` against the
//! class's `-> &'static str`, which rustc rejects as an impl that does not match
//! its trait.
//!
//! Now a sidecar carries one `Class.member requires <signature>` line per
//! requirement, and `settle_members_at` seeds the known requirements from the
//! sidecars an `import` reaches: the importing crate's own `vlt/` for a
//! `crate::` path, and the named crate's for any other.
//!
//! # The three cases
//!
//! The fixtures are `tests/cross_file_class/`: `shape.vlt.md` declares the class,
//! `square.vlt.md` instances it from the same crate and `circle.vlt.md` from another.
//! They are copied into a scratch workspace, because a sidecar has to be written
//! and deleted for the negative case.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/cross_file_class")
    .join(name)
}

/// `geo` holds the class and a same-crate instance; `user` instances it from
/// another crate. `Cargo.toml` and `crates/` mark the workspace root, which is
/// what `workspace_above` climbs to.
fn workspace(label: &str) -> PathBuf {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-file-class-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  for dir in ["crates/geo/vlt", "crates/user/vlt"] {
    std::fs::create_dir_all(root.join(dir)).expect("should create the scratch workspace");
  }
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for (name, dir) in [
    ("shape.vlt.md", "crates/geo/vlt"),
    ("square.vlt.md", "crates/geo/vlt"),
    ("hexagon.vlt.md", "crates/geo/vlt"),
    ("circle.vlt.md", "crates/user/vlt"),
  ] {
    std::fs::copy(fixture(name), root.join(dir).join(name)).expect("should copy a fixture");
  }
  root
}

fn voltaic(args: &[&Path]) -> bool {
  let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
  for arg in args {
    command.arg(arg);
  }
  command
    .output()
    .expect("should run voltaic")
    .status
    .success()
}

fn built(root: &Path, source: &str) -> String {
  let out = root.join(format!("{}.vrs", source.replace('/', "_")));
  assert!(
    voltaic(&[
      Path::new("build"),
      &root.join(source),
      Path::new("-o"),
      &out
    ]),
    "{source} should transpile"
  );
  std::fs::read_to_string(&out).expect("should read the generated Rust")
}

fn publish(root: &Path) {
  assert!(
    voltaic(&[
      Path::new("fmt"),
      Path::new("--sidecars"),
      &root.join("crates/geo/vlt/shape.vlt.md")
    ]),
    "`voltaic fmt` should write the class's sidecar"
  );
}

#[test]
fn the_sidecar_publishes_each_requirement_with_its_signature() {
  let root = workspace("published");
  publish(&root);
  let sidecar = std::fs::read_to_string(root.join("crates/geo/vlt/shape.vlt.md.sig"))
    .expect("the sidecar should exist");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    sidecar.contains("Shape.area requires &self -> f64\n"),
    "{sidecar}"
  );
  assert!(
    sidecar.contains("Shape.describe requires &self -> &'static str\n"),
    "{sidecar}"
  );
}

#[test]
fn an_instance_in_another_file_of_the_crate_takes_the_class_signature() {
  let root = workspace("same-crate");
  publish(&root);
  let rust = built(&root, "crates/geo/vlt/square.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    rust.contains("fn describe(&self) -> &'static str"),
    "the member should be signed from the published class:\n{rust}"
  );
}

#[test]
fn an_instance_in_another_crate_takes_the_class_signature() {
  let root = workspace("other-crate");
  publish(&root);
  let rust = built(&root, "crates/user/vlt/circle.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    rust.contains("fn describe(&self) -> &'static str"),
    "the member should be signed from the published class:\n{rust}"
  );
}

/// Plan 98 §5.2 with no header at all (#31): `hexagon.vlt.md`'s equations name
/// their receiver, `(h Hexagon)`, and the class is in `shape.vlt.md`. The
/// published requirements are what tell `attach` that `area` and `describe`
/// are `Shape`'s, so the equations land in `impl Shape for Hexagon`, signed
/// from the class.
#[test]
fn a_receiver_equation_attaches_to_a_class_in_another_file() {
  let root = workspace("receiver");
  publish(&root);
  let rust = built(&root, "crates/geo/vlt/hexagon.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    rust.contains("impl Shape for Hexagon"),
    "the equations should attach to the published class:\n{rust}"
  );
  assert!(
    rust.contains("fn describe(&self) -> &'static str"),
    "and take its signature:\n{rust}"
  );
}

/// Without the sidecar nothing says `area` is `Shape`'s, so the receiver
/// equations are inherent methods: the same trap as the header's, one level
/// earlier.
#[test]
fn without_the_sidecar_a_receiver_equation_is_inherent() {
  let root = workspace("receiver-unpublished");
  let rust = built(&root, "crates/geo/vlt/hexagon.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    rust.contains("impl Hexagon {") && !rust.contains("impl Shape for Hexagon"),
    "with no published requirement there is no class to attach to:\n{rust}"
  );
}

/// The negative, which is what a silent regression would look like: with
/// nothing published the member is inferred alone, and the inferred `&str`
/// is the impl rustc refuses.
#[test]
fn without_the_sidecar_the_member_is_inferred_alone() {
  let root = workspace("unpublished");
  assert!(!root.join("crates/geo/vlt/shape.vlt.md.sig").exists());
  let rust = built(&root, "crates/geo/vlt/square.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    rust.contains("fn describe(&self) -> &str") && !rust.contains("&'static str"),
    "with no sidecar there is no class signature to take:\n{rust}"
  );
}
