//! A template declared in one crate is copied by another crate, from the
//! committed `.vlt.sig` alone (Industrial/voltaic#262, doc 103 §6.6).
//!
//! #79 made a file's higher-kinded classes, their instances and its exported
//! templates its *published source*, written into its `.vlt.sig` as `| ` lines,
//! and copied a template imported from a sibling file. Across crates the
//! importer reads that section of `crates/<name>/vlt/<module>.vlt.sig` and
//! never the upstream `.vlt` (plan 100 leaf 2), so the `VLT0135` escape check,
//! which needs the unpublished items beside a template, is computed when the
//! sidecar is written and recorded there as a `|! <template> names <item>`
//! line.
//!
//! The fixtures are `tests/cross_crate_template/`, copied into a scratch
//! workspace with two crates, `monads` and `user`. Each test deletes the
//! upstream `.vlt` once its sidecar is written, which is what shows that only
//! the sidecar is read.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/cross_crate_template")
    .join(name)
}

/// `Cargo.toml` and `crates/` mark the workspace root, which is what
/// `workspace_above` climbs to.
fn workspace(label: &str) -> PathBuf {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-crate-template-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  for dir in ["crates/monads/vlt", "crates/user/vlt"] {
    std::fs::create_dir_all(root.join(dir)).expect("should create the scratch workspace");
  }
  std::fs::write(root.join("Cargo.toml"), "[workspace]\n").expect("should write the manifest");
  for (name, dir) in [
    ("monad.vlt.md", "crates/monads/vlt"),
    ("tagged.vlt.md", "crates/monads/vlt"),
    ("user.vlt.md", "crates/user/vlt"),
    ("tagging.vlt.md", "crates/user/vlt"),
  ] {
    std::fs::copy(fixture(name), root.join(dir).join(name)).expect("should copy a fixture");
  }
  root
}

fn voltaic(args: &[&Path]) -> std::process::Output {
  let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
  for arg in args {
    command.arg(arg);
  }
  command.output().expect("should run voltaic")
}

/// Writes `source`'s sidecar, then deletes `source`, returning the sidecar.
fn publish(source: &Path) -> String {
  let run = voltaic(&[Path::new("sig"), Path::new("--emit"), source]);
  assert!(
    run.status.success(),
    "{}",
    String::from_utf8_lossy(&run.stderr)
  );
  std::fs::remove_file(source).expect("should delete the upstream source");
  let mut sidecar = source.as_os_str().to_owned();
  sidecar.push(".sig");
  std::fs::read_to_string(PathBuf::from(sidecar)).expect("should read the sidecar")
}

fn build(root: &Path, source: &str) -> (std::process::Output, String) {
  let out = root.join(format!("{}.vrs", source.replace('/', "_")));
  let run = voltaic(&[
    Path::new("build"),
    &root.join(source),
    Path::new("-o"),
    &out,
  ]);
  (run, std::fs::read_to_string(&out).unwrap_or_default())
}

#[test]
fn a_template_is_copied_from_another_crates_sidecar() {
  let root = workspace("copied");
  let sidecar = publish(&root.join("crates/monads/vlt/monad.vlt.md"));
  let (run, rust) = build(&root, "crates/user/vlt/user.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    sidecar.contains("| pub both : Monad m => m a -> m b -> m (a, b)"),
    "{sidecar}"
  );
  assert!(
    run.status.success(),
    "{}",
    String::from_utf8_lossy(&run.stderr)
  );
  assert!(rust.contains("__vlt_both_option(x, y)"), "{rust}");
  assert!(
    rust.contains("fn __vlt_both_option<A, B>(ma: Option<A>, mb: Option<B>) -> Option<(A, B)>"),
    "{rust}"
  );
  assert!(
    !rust.contains("use monads::monad"),
    "the import of the erased template is dropped:\n{rust}"
  );
  assert!(
    !rust.contains("trait"),
    "no class reaches the Rust:\n{rust}"
  );
}

#[test]
fn without_the_sidecar_the_upstream_source_is_not_read() {
  let root = workspace("unpublished");
  let (_, rust) = build(&root, "crates/user/vlt/user.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    !rust.contains("__vlt_both_option"),
    "another crate's template is copied only from its sidecar:\n{rust}"
  );
}

#[test]
fn an_escape_is_recorded_in_the_sidecar_and_refused_at_the_import() {
  let root = workspace("escaped");
  let sidecar = publish(&root.join("crates/monads/vlt/tagged.vlt.md"));
  let (run, _) = build(&root, "crates/user/vlt/tagging.vlt.md");
  std::fs::remove_dir_all(&root).ok();
  assert!(
    sidecar.contains("\n|! tagged names tag\n"),
    "the escape is recorded at publish time:\n{sidecar}"
  );
  assert!(!run.status.success(), "the import should be refused");
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(stderr.contains("VLT0135"), "{stderr}");
  assert!(
    stderr.contains("`tagged` is a template in `monads::tagged`, and it names `tag`"),
    "{stderr}"
  );
}
