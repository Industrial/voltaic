//! `voltaic ts`, end to end (Industrial/voltaic#56).
//!
//! The printer's own goldens are `crates/voltaic-ts/tests/golden.rs`; this
//! checks that the command prints exactly that text, writes it with `--out`, and
//! lists what it left out on standard error.

use std::path::PathBuf;
use std::process::Command;

fn root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn golden(name: &str) -> PathBuf {
  root().join("crates/voltaic-ts/tests/golden").join(name)
}

fn voltaic(args: &[&str]) -> std::process::Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .output()
    .expect("should run the voltaic binary")
}

#[test]
fn it_prints_the_golden_text_to_standard_output() {
  let source = golden("shapes.vlt.md");
  let out = voltaic(&["ts", source.to_str().expect("utf-8 path")]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let expected = std::fs::read_to_string(golden("shapes.ts")).expect("the golden should read");
  assert_eq!(String::from_utf8_lossy(&out.stdout), expected);
  let summary = String::from_utf8_lossy(&out.stderr);
  assert!(summary.starts_with("ts: "), "{summary}");
  assert!(summary.contains(", 0 not printed"), "{summary}");
}

#[test]
fn it_writes_to_out_and_lists_what_it_left_out() {
  let dir = std::env::temp_dir().join(format!("voltaic-ts-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  let target = dir.join("declined.ts");
  let source = golden("declined.vlt.md");
  let out = voltaic(&[
    "ts",
    source.to_str().expect("utf-8 path"),
    "--out",
    target.to_str().expect("utf-8 path"),
  ]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert!(out.stdout.is_empty());
  let written = std::fs::read_to_string(&target).expect("--out should write the file");
  let expected = std::fs::read_to_string(golden("declined.ts")).expect("the golden should read");
  assert_eq!(written, expected);
  let summary = String::from_utf8_lossy(&out.stderr);
  assert!(
    summary.contains("not printed: fn twice: a function is not printed"),
    "{summary}"
  );
  std::fs::remove_dir_all(&dir).ok();
}

/// `crates/voltaic-ts/tests/roundtrip.rs` includes `contract.vrs` and encodes with
/// serde, so the file has to be what `voltaic build` writes for `contract.vlt.md`
/// today. `VOLTAIC_UPDATE=1` rewrites it and then fails.
#[test]
fn the_round_trip_contract_is_the_rust_build_emits() {
  let dir = std::env::temp_dir().join(format!("voltaic-ts-contract-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  let source = dir.join("contract.vlt.md");
  std::fs::copy(golden("contract.vlt.md"), &source).expect("should copy the fixture");
  let out = voltaic(&["build", source.to_str().expect("utf-8 path")]);
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  let built = std::fs::read_to_string(dir.join("contract.vrs")).expect("build should write");
  std::fs::remove_dir_all(&dir).ok();
  let expected_path = golden("contract.vrs");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &built).expect("should write the expectation");
    panic!(
      "rewrote {} — review the diff rather than absorbing it",
      expected_path.display()
    );
  }
  let expected = std::fs::read_to_string(&expected_path).expect("the golden should read");
  assert_eq!(built, expected, "contract.vlt.md's Rust changed");
}

#[test]
fn it_needs_an_input() {
  let out = voltaic(&["ts"]);
  assert!(!out.status.success());
  assert!(String::from_utf8_lossy(&out.stderr).contains("ts needs a .vlt"));
}
