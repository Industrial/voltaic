//! A template declared in one file is copied by another file of the same crate
//! (Industrial/voltaic#79, doc 103 §6.6).
//!
//! Templates are erased in the file that declares them, so before this a call
//! into another file's template named a function that was never emitted:
//! rustc's `E0425`. Now a file's higher-kinded classes, their instances and its
//! exported templates are its *published source*: written into its `.vlt.sig`
//! as `| `-prefixed lines, and read again from the sibling's `.vlt` (always
//! fresh) when another file of the crate imports a template. The importing file
//! specialises the template as if it were its own, and the import of the erased
//! name is dropped.
//!
//! The fixtures are `tests/cross_file_template/`, copied into a scratch crate so
//! that the build and the sidecar write nothing into the tree.

use std::path::{Path, PathBuf};
use std::process::Command;

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/cross_file_template")
    .join(name)
}

fn scratch(label: &str) -> PathBuf {
  let root = std::env::temp_dir().join(format!(
    "voltaic-cross-file-template-{}-{label}",
    std::process::id()
  ));
  std::fs::remove_dir_all(&root).ok();
  std::fs::create_dir_all(&root).expect("should create the scratch crate");
  for name in [
    "monad.vlt.md",
    "user.vlt.md",
    "prelude_home.vlt.md",
    "prelude_user.vlt.md",
  ] {
    std::fs::copy(fixture(name), root.join(name)).expect("should copy a fixture");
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

#[test]
fn a_template_imported_from_a_sibling_file_is_copied_in_the_caller() {
  let root = scratch("copied");
  let out = root.join("user.vrs");
  let run = voltaic(&[
    Path::new("build"),
    &root.join("user.vlt.md"),
    Path::new("-o"),
    &out,
  ]);
  let rust = std::fs::read_to_string(&out).unwrap_or_default();
  std::fs::remove_dir_all(&root).ok();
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
    !rust.contains("use crate::monad"),
    "the import of the erased template is dropped:\n{rust}"
  );
  assert!(
    !rust.contains("trait"),
    "no class reaches the Rust:\n{rust}"
  );
}

#[test]
fn the_sidecar_publishes_the_classes_instances_and_templates_verbatim() {
  let root = scratch("sidecar");
  let run = voltaic(&[
    Path::new("sig"),
    Path::new("--emit"),
    &root.join("monad.vlt.md"),
  ]);
  let sidecar = std::fs::read_to_string(root.join("monad.vlt.md.sig")).unwrap_or_default();
  std::fs::remove_dir_all(&root).ok();
  assert!(
    run.status.success(),
    "{}",
    String::from_utf8_lossy(&run.stderr)
  );
  for line in [
    "| pub class Monad m",
    "| @voltaic::lowering statement\n| instance Monad Option",
    "| pub both : Monad m => m a -> m b -> m (a, b)",
  ] {
    assert!(sidecar.contains(line), "{line:?} in:\n{sidecar}");
  }
  assert!(
    !sidecar.contains("| --"),
    "comments are not published:\n{sidecar}"
  );
}

#[test]
fn without_the_import_the_template_is_not_copied() {
  let root = scratch("unimported");
  let user = root.join("user.vlt.md");
  let text = std::fs::read_to_string(&user).expect("should read user.vlt.md");
  std::fs::write(&user, text.replace("import crate::monad::both\n", ""))
    .expect("should rewrite user.vlt.md");
  let out = root.join("user.vrs");
  voltaic(&[Path::new("build"), &user, Path::new("-o"), &out]);
  let rust = std::fs::read_to_string(&out).unwrap_or_default();
  std::fs::remove_dir_all(&root).ok();
  assert!(
    !rust.contains("__vlt_both_option"),
    "only an import reaches a sibling's templates:\n{rust}"
  );
}

/// Industrial/voltaic#850: a template written over the prelude's `Monad`,
/// in a file that declares no class, crosses files like one written over a
/// class of the file's own.
#[test]
fn a_template_over_the_prelude_class_is_copied_in_the_caller() {
  let root = scratch("prelude");
  let out = root.join("prelude_user.vrs");
  let run = voltaic(&[
    Path::new("build"),
    &root.join("prelude_user.vlt.md"),
    Path::new("-o"),
    &out,
  ]);
  let sig = voltaic(&[
    Path::new("sig"),
    Path::new("--emit"),
    &root.join("prelude_home.vlt.md"),
  ]);
  let rust = std::fs::read_to_string(&out).unwrap_or_default();
  let sidecar = std::fs::read_to_string(root.join("prelude_home.vlt.md.sig")).unwrap_or_default();
  std::fs::remove_dir_all(&root).ok();
  assert!(
    run.status.success(),
    "{}",
    String::from_utf8_lossy(&run.stderr)
  );
  assert!(
    sig.status.success(),
    "{}",
    String::from_utf8_lossy(&sig.stderr)
  );
  assert!(rust.contains("__vlt_both_option(x, y)"), "{rust}");
  assert!(rust.contains("__vlt_both_result(x, y)"), "{rust}");
  assert!(
    !rust.contains("use crate::prelude_home"),
    "the import of the erased template is dropped:\n{rust}"
  );
  assert!(
    !rust.contains("trait"),
    "no class reaches the Rust:\n{rust}"
  );
  for line in [
    "| class Monad m",
    "| pub both : Monad m => m a -> m b -> m (a, b)",
  ] {
    assert!(sidecar.contains(line), "{line:?} in:\n{sidecar}");
  }
}
