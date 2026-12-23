//! #579, on the owner's ruling: a call whose callee row cannot be read is
//! reported by `voltaic sig` and `voltaic explain`, and never by the build.
//!
//! Under `@!voltaic::propagate` a call into a sibling module is lifted with `?`
//! only when the callee's row is known, and the row comes from a `.vlt.sig`
//! beside it. `tests/unread_callee/vlt/helper.vlt.md` has no sidecar and `fetch`
//! has no written signature to read in its place, so `load` calls a callee
//! that cannot be read. `known` has one, so it is not listed.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn fixture() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/unread_callee/vlt")
}

fn voltaic(args: &[&str]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(fixture())
    .output()
    .expect("should run the voltaic binary")
}

fn notes(out: &Output) -> String {
  String::from_utf8_lossy(&out.stdout)
    .lines()
    .filter(|l| l.starts_with("note: "))
    .collect::<Vec<_>>()
    .join("\n")
    + "\n"
}

fn check(name: &str, actual: String) {
  let path = fixture().join(name);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &actual).expect("should write the expectation");
  }
  let expected = std::fs::read_to_string(&path).expect("should read the expectation");
  assert_eq!(actual, expected);
}

#[test]
fn sig_lists_the_call_whose_callee_row_cannot_be_read() {
  let out = voltaic(&["sig", "caller.vlt.md"]);
  check("caller.sig.notes", notes(&out));
}

#[test]
fn explain_lists_it_too() {
  let out = voltaic(&["explain", "load", "caller.vlt.md"]);
  check("caller.explain.notes", notes(&out));
}

#[test]
fn the_build_stays_quiet_about_it() {
  let out = voltaic(&[
    "build",
    "caller.vlt.md",
    "-o",
    "/tmp/voltaic-unread-callee.vrs",
  ]);
  let said =
    String::from_utf8_lossy(&out.stdout).to_string() + &String::from_utf8_lossy(&out.stderr);
  assert!(!said.contains("cannot be read"), "{said}");
}
