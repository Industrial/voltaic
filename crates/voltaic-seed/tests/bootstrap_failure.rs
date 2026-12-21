//! `./bootstrap.sh` stops and says so when the seed cannot parse a crate (#617).

use std::path::PathBuf;
use std::process::Command;

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .canonicalize()
    .expect("the workspace root should exist")
}

#[test]
fn a_crate_the_seed_cannot_parse_fails_the_bootstrap_and_is_never_reported_regenerated() {
  let root = workspace_root();
  let clone = root.join("target/voltaic-bootstrap-failure");
  let _ = std::fs::remove_dir_all(&clone);
  std::fs::create_dir_all(clone.join("seed")).expect("should create seed/");
  std::fs::create_dir_all(clone.join("crates/broken/vlt")).expect("should create the crate");
  std::fs::copy(root.join("bootstrap.sh"), clone.join("bootstrap.sh"))
    .expect("should copy bootstrap.sh");
  std::fs::copy(
    root.join("seed/voltaic-g2.wasm"),
    clone.join("seed/voltaic-g2.wasm"),
  )
  .expect("should copy the seed");
  std::fs::write(clone.join("seed/GENERATION"), "broken fixture g2\n")
    .expect("should write GENERATION");
  std::fs::copy(
    root.join("crates/voltaic-seed/tests/fixtures/broken_crate/bad.vlt"),
    clone.join("crates/broken/vlt/bad.vlt"),
  )
  .expect("should copy the fixture");

  let boot = Command::new("./bootstrap.sh")
    .current_dir(&clone)
    .output()
    .expect("should run ./bootstrap.sh");
  let stdout = String::from_utf8_lossy(&boot.stdout);
  let stderr = String::from_utf8_lossy(&boot.stderr);

  assert!(
    !boot.status.success(),
    "a crate the seed rejects must fail the bootstrap:\n{stdout}\n{stderr}"
  );
  assert!(
    stderr.contains("VLT0"),
    "the seed's diagnostic should reach stderr:\n{stderr}"
  );
  assert!(
    stderr.contains("could not compile broken"),
    "the failing crate should be named:\n{stderr}"
  );
  assert!(
    !stdout.contains("regenerated"),
    "a rejected crate must not be reported regenerated:\n{stdout}"
  );
}
