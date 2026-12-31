//! What `voltaic lift` writes for a struct construction is a program `voltaic check`
//! accepts (#515).
//!
//! `voltaic lift` verifies its own output through the parser's accepting entry point,
//! which still reads the retired 3.x spellings, so a braced record it wrote would pass
//! that verification and then be refused, `VLT0118`, by every other command. This test
//! lifts `tests/lift_check/records.rs` (a named, a shorthand, a spread and a nested
//! construction) with the binary and checks the result with the binary, which parses
//! through the refusing entry point and then runs rustc.

use std::path::PathBuf;
use std::process::Command;

#[test]
fn a_lifted_struct_construction_passes_voltaic_check() {
  let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
  let scratch = std::env::temp_dir().join(format!("voltaic-lift-check-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should make a scratch directory");
  let lifted = scratch.join("records.vlt");
  let lift = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .current_dir(&root)
    .args(["lift", "tests/lift_check/records.rs", "--out"])
    .arg(&lifted)
    .output()
    .expect("voltaic should start");
  assert!(
    lift.status.success(),
    "voltaic lift failed:\n{}",
    String::from_utf8_lossy(&lift.stderr)
  );
  let text = std::fs::read_to_string(&lifted).expect("should read the lifted file");
  assert!(
    !text.lines().any(|line| line.trim_end().ends_with('{')),
    "the lifted file should build its records with labels:\n{text}"
  );
  let check = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["check"])
    .arg(&lifted)
    .output()
    .expect("voltaic should start");
  let stderr = String::from_utf8_lossy(&check.stderr).to_string();
  let _ = std::fs::remove_dir_all(&scratch);
  assert!(
    check.status.success() && !stderr.contains("VLT0118"),
    "voltaic check refused the lifted file:\n{stderr}\n{text}"
  );
}
