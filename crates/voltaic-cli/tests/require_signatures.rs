//! Doc 98 leaf 5: `--require-signatures` is on for the compiler's own crates,
//! and this is the gate that proves it (acceptance criterion 5).
//!
//! # What was missing
//!
//! Doc 98 §10.6 records that every published definition in the compiler carries
//! a written signature — measured by hand, once. Nothing ran the flag again, so
//! the claim was true on the day it was written and unguarded after it. The
//! test that section cites, `generation_1_cannot_express_an_unsigned_definition`,
//! was never committed; generation 2 *can* express an unsigned definition, which
//! is what makes the demand able to fail at all.
//!
//! # Why a positive control
//!
//! Doc 98 §10.7 is the reason: a gate keyed on a predicate narrows silently when
//! the predicate gets it wrong, and that gate was green the whole time. So the
//! flag is first shown refusing `require_signatures/unsigned.vlt` — one signed
//! and one unsigned published method — and naming exactly the unsigned one. A
//! flag that stopped seeing unsigned definitions would pass the compiler sweep
//! and fail here.
//!
//! The fixture is excluded from `vlt-fmt.sh`: `voltaic fmt` drops the `export`
//! from an unsigned definition, which would turn the case it exists to hold
//! into a private method the flag rightly ignores.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

mod support;

fn repo_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .parent()
    .and_then(Path::parent)
    .expect("the crate sits two levels below the repository root")
    .to_path_buf()
}

/// Every `.vlt` of every crate `seed/GENERATION` lists — the compiler's own
/// published surface.
fn compiler_sources() -> Vec<PathBuf> {
  let root = repo_root();
  let mut found = Vec::new();
  for (name, _, _) in support::generations() {
    collect(&root.join("crates").join(name).join("vlt"), &mut found);
  }
  found.sort();
  found
}

fn collect(dir: &Path, into: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      collect(&path, into);
    } else if path.extension().is_some_and(|e| e == "vlt") {
      into.push(path);
    }
  }
}

fn require(inputs: &[PathBuf]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["sig", "--require-signatures"])
    .args(inputs)
    .current_dir(repo_root())
    .output()
    .expect("should run voltaic sig")
}

#[test]
fn the_flag_refuses_an_unsigned_published_definition() {
  let fixture = repo_root().join("crates/voltaic-cli/tests/require_signatures/unsigned.vlt");
  let run = require(&[fixture]);
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(
    !run.status.success(),
    "an unsigned published method should be refused:\n{stderr}"
  );
  assert!(
    stderr.contains("`depth` is published with no written signature"),
    "the refusal should name the unsigned definition:\n{stderr}"
  );
  assert!(
    !stderr.contains("`across`"),
    "a signed definition should not be named:\n{stderr}"
  );
  assert!(
    stderr.contains("1 published definition(s) have no written signature"),
    "exactly one definition is unsigned:\n{stderr}"
  );
}

#[test]
fn every_published_definition_in_the_compiler_is_signed() {
  let sources = compiler_sources();
  // A floor, so a moved directory cannot pass by checking nothing: the
  // compiler was 132 files when this gate landed.
  assert!(
    sources.len() >= 100,
    "only {} compiler sources found under the crates `seed/GENERATION` lists",
    sources.len()
  );
  let run = require(&sources);
  assert!(
    run.status.success(),
    "doc 98 §1.4: the compiler's own crates run with `--require-signatures`. \
     Write the signature each line below prints:\n{}",
    String::from_utf8_lossy(&run.stderr)
  );
}
