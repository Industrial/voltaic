//! A build reads the interface files beside it, and refuses one it cannot (#529).
//!
//! Doc 143 §1.3 and `docs/INTERFACE.md` §3. Each case is a directory under
//! `tests/interface/` holding a `main.vlt` and a neighbour's interface file
//! stored as `<name>.vlt.sig.future`. The suffix keeps the file out of
//! `sidecars_current.rs`'s walk, which would otherwise call a version this
//! compiler does not write stale. The harness copies the case into a scratch
//! `vlt/` directory, which is what makes the files one unit, drops the suffix,
//! runs `voltaic build --plain main.vlt` there, and compares
//! stderr with `tests/interface/<case>.stderr`.
//!
//! - `newer_major`: an interface 2.0 neighbour is `VLT0908`, and the build fails
//!   rather than reading facts whose meaning may have changed.
//! - `newer_minor`: an interface 1.7 neighbour is the `VLT0909` warning naming
//!   the kinds it skipped, and the build goes on.
//! - `two_crates`: not a `main.vlt` case but two packages, `up` and `down`,
//!   which `two_crates` lays out side by side; `down` builds against `up`'s
//!   interface file alone, found through `cargo metadata` (doc 143 §1.5).
//!
//! `VOLTAIC_UPDATE=1` rewrites the expectations and then fails, as the other
//! corpora do.

use std::path::{Path, PathBuf};
use std::process::Command;

fn corpus() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/interface")
}

fn run_case(name: &str) -> (bool, String) {
  let root = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../../target/interface-test")
    .join(format!("{name}-{}", std::process::id()));
  let scratch = root.join("vlt");
  let _ = std::fs::remove_dir_all(&root);
  std::fs::create_dir_all(&scratch).expect("should create the scratch directory");
  for entry in std::fs::read_dir(corpus().join(name)).expect("the case exists") {
    let path = entry.expect("an entry").path();
    let file = path
      .file_name()
      .expect("a name")
      .to_string_lossy()
      .into_owned();
    let target = file.strip_suffix(".future").unwrap_or(&file).to_owned();
    std::fs::copy(&path, scratch.join(target)).expect("should copy the case");
  }
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["build", "--plain", "main.vlt", "-o", "main.vrs"])
    .current_dir(&scratch)
    .output()
    .expect("should run voltaic build");
  let _ = std::fs::remove_dir_all(&root);
  (
    run.status.success(),
    String::from_utf8_lossy(&run.stderr).into_owned(),
  )
}

fn matches_expectation(name: &str, stderr: &str) {
  let expected = corpus().join(format!("{name}.stderr"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected, stderr).expect("should write the expectation");
    panic!("rewrote {} — review the diff", expected.display());
  }
  let want = std::fs::read_to_string(&expected)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected.display()));
  assert_eq!(stderr, want, "{name}: stderr differs from its expectation");
}

#[test]
fn a_newer_major_interface_is_refused() {
  let (built, stderr) = run_case("newer_major");
  assert!(
    !built,
    "a build must not read an interface of a newer major:\n{stderr}"
  );
  assert!(stderr.contains("VLT0908"), "{stderr}");
  matches_expectation("newer_major", &stderr);
}

#[test]
fn a_newer_minor_interface_warns_and_builds() {
  let (built, stderr) = run_case("newer_minor");
  assert!(
    built,
    "a newer minor only adds kinds, so the build goes on:\n{stderr}"
  );
  assert!(stderr.contains("VLT0909"), "{stderr}");
  assert!(
    stderr.contains("`effect`"),
    "the warning names the skipped kind:\n{stderr}"
  );
  matches_expectation("newer_minor", &stderr);
}

/// `tests/interface/two_crates/` laid out in scratch as two packages side by
/// side, `down` depending on `up` by path, with no `crates/` directory above
/// them: the layout a registry or git dependency has, which the workspace rule
/// cannot reach. `up`'s interface file is written, then its source deleted.
/// The `.fixture` suffix keeps the manifests out of cargo's and the gates' way.
fn two_crates(label: &str, keep_interface: bool) -> (PathBuf, String) {
  let root =
    std::env::temp_dir().join(format!("voltaic-two-crates-{label}-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&root);
  let case = corpus().join("two_crates");
  for package in ["up", "down"] {
    let vlt = root.join(package).join("vlt");
    std::fs::create_dir_all(&vlt).expect("should create the scratch package");
    std::fs::create_dir_all(root.join(package).join("src")).expect("should create src/");
    std::fs::write(root.join(package).join("src/lib.rs"), "").expect("cargo needs a target");
    for entry in std::fs::read_dir(case.join(package)).expect("the package exists") {
      let path = entry.expect("an entry").path();
      let file = path
        .file_name()
        .expect("a name")
        .to_string_lossy()
        .into_owned();
      let target = match file.strip_suffix(".fixture") {
        Some(manifest) => root.join(package).join(manifest),
        None => vlt.join(&file),
      };
      std::fs::copy(&path, target).expect("should copy the case");
    }
  }
  let voltaic = |args: &[&str]| {
    Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .args(args)
      .current_dir(&root)
      .output()
      .expect("should run voltaic")
  };
  let written = voltaic(&["fmt", "--sidecars", "up/vlt/point.vlt"]);
  assert!(
    written.status.success(),
    "{}",
    String::from_utf8_lossy(&written.stderr)
  );
  assert!(root.join("up/vlt/point.vlt.sig").is_file());
  std::fs::remove_file(root.join("up/vlt/point.vlt")).expect("should delete up's source");
  if !keep_interface {
    std::fs::remove_file(root.join("up/vlt/point.vlt.sig")).expect("should delete up's interface");
  }
  let built = voltaic(&["build", "down/vlt/use.vlt", "-o", "out.vrs"]);
  assert!(
    built.status.success(),
    "down should build:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let rust = std::fs::read_to_string(root.join("out.vrs")).expect("should read the Rust");
  (root, rust)
}

/// #529's second criterion, doc 143 §1.5 and §1.6: a crate builds against
/// another's interface files with the other's source absent, the other found
/// through the package directory `cargo metadata` gives, not the workspace
/// layout. A published method is a call, a field stays a field, and a macro the
/// interface publishes is called as one (doc 139 OQ9's rule 3, from the file).
#[test]
fn a_crate_builds_against_a_dependencys_interface_with_its_source_absent() {
  let (root, rust) = two_crates("present", true);
  let cached = std::fs::read_dir(root.join("down/target/voltaic"))
    .map(|entries| {
      entries
        .flatten()
        .any(|e| e.file_name().to_string_lossy().starts_with("packages-"))
    })
    .unwrap_or(false);
  let _ = std::fs::remove_dir_all(&root);
  assert!(
    rust.contains("p.depth()"),
    "a method published by up's interface is a call:\n{rust}"
  );
  assert!(
    rust.contains("p.x") && !rust.contains("p.x()"),
    "a field published by up's interface stays a field read:\n{rust}"
  );
  assert!(
    rust.contains("loud!(1)"),
    "a macro up's interface publishes is called as a macro:\n{rust}"
  );
  assert!(
    cached,
    "the package lookup is cached under down's target/voltaic/"
  );
}

/// The negative of the pair: with up's interface deleted too, nothing says
/// `depth` is a method or `loud` a macro, so both stay as written.
#[test]
fn without_the_dependencys_interface_nothing_is_published() {
  let (root, rust) = two_crates("absent", false);
  let _ = std::fs::remove_dir_all(&root);
  assert!(
    rust.contains("p.depth") && !rust.contains("p.depth()"),
    "{rust}"
  );
  assert!(
    rust.contains("loud(1)") && !rust.contains("loud!(1)"),
    "{rust}"
  );
}
