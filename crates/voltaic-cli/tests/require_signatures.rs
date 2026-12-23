//! Doc 98 leaf 5: `--require-signatures` is on for the compiler's own crates,
//! and this is the gate that proves it (acceptance criterion 5).
//!
//! # What was missing
//!
//! Doc 98 §10.4.1 records that every published definition in the compiler carries
//! a written signature — measured by hand, once. Nothing ran the flag again, so
//! the claim was true on the day it was written and unguarded after it. The
//! test that section cites, `generation_1_cannot_express_an_unsigned_definition`,
//! was never committed; generation 2 *can* express an unsigned definition, which
//! is what makes the demand able to fail at all.
//!
//! # Why a positive control
//!
//! Doc 98 §10.4.2 is the reason: a gate keyed on a predicate narrows silently when
//! the predicate gets it wrong, and that gate was green the whole time. So the
//! flag is first shown refusing `require_signatures/unsigned.vlt.md` — one signed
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
    } else if path.extension().is_some_and(|e| e == "vlt")
      || path.to_string_lossy().ends_with(".vlt.md")
    {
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
  let fixture = repo_root().join("crates/voltaic-cli/tests/require_signatures/unsigned.vlt.md");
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
fn a_receiverless_signature_counts_as_written() {
  let fixture = repo_root().join("crates/voltaic-cli/tests/require_signatures/receiverless.vlt.md");
  let run = require(&[fixture]);
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(
    run.status.success(),
    "members signed without a receiver are written signatures:\n{stderr}"
  );
}

#[test]
fn the_refusal_suggests_the_type_and_not_the_judgement() {
  let fixture = repo_root().join("crates/voltaic-cli/tests/require_signatures/unsigned.vlt.md");
  let stderr = String::from_utf8_lossy(&require(&[fixture]).stderr).into_owned();
  assert!(
    stderr.contains("  write  depth : &Self -> f64\n"),
    "the suggestion is the type alone, with the receiver borrowed as inferred:\n{stderr}"
  );
  assert!(
    !stderr.contains(" @ "),
    "a written mode has no surface yet (#29), so it is not suggested:\n{stderr}"
  );
}

#[test]
fn a_type_with_holes_gets_no_suggestion() {
  let fixture = repo_root().join("crates/voltaic-cli/tests/require_signatures/holes.vlt.md");
  let run = require(&[fixture]);
  let stderr = String::from_utf8_lossy(&run.stderr);
  assert!(
    !run.status.success(),
    "the definition is still unsigned:\n{stderr}"
  );
  assert!(
    stderr.contains("`across` is published with no written signature"),
    "the refusal should still name it:\n{stderr}"
  );
  assert!(
    !stderr.contains("  write  "),
    "a hole has no Rust spelling, so there is no line to paste:\n{stderr}"
  );
  assert!(
    stderr.contains("no signature to suggest"),
    "the missing suggestion should be explained:\n{stderr}"
  );
}

/// Each `(line, name, type)` the refusal suggests, `line` counted from 1.
fn suggestions(stderr: &str) -> Vec<(usize, String, String)> {
  let mut found = Vec::new();
  let mut lines = stderr.lines();
  while let Some(line) = lines.next() {
    if !line.ends_with("is published with no written signature") {
      continue;
    }
    let at: usize = line
      .split(':')
      .nth(1)
      .and_then(|n| n.parse().ok())
      .expect("the refusal names a line");
    let next = lines.next().expect("a suggestion follows the refusal");
    let (name, ty) = next
      .trim_start()
      .strip_prefix("write  ")
      .and_then(|rest| rest.split_once(" : "))
      .unwrap_or_else(|| panic!("expected a `write` line, found {next:?}"));
    found.push((at, name.to_string(), ty.to_string()));
  }
  found
}

/// The source with each suggestion written in, where the language server's
/// code action writes it (#220): before the definition's name, so `export`
/// stays in front and moves onto the signature line.
fn pasted(source: &str, suggested: &[(usize, String, String)]) -> String {
  let mut lines: Vec<String> = source.lines().map(str::to_string).collect();
  for (at, name, ty) in suggested {
    let line = &lines[at - 1];
    let indent: String = line.chars().take_while(|c| c.is_whitespace()).collect();
    let name_at = line
      .find(&format!("pub {name} "))
      .map(|i| i + "pub ".len())
      .unwrap_or_else(|| panic!("line {at} should define `{name}`: {line:?}"));
    lines[at - 1] = format!(
      "{}{name} : {ty}\n{indent}{}",
      &line[..name_at],
      &line[name_at..]
    );
  }
  let mut text = lines.join("\n");
  text.push('\n');
  text
}

fn voltaic(args: &[&str], file: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .arg(file)
    .output()
    .expect("should run voltaic")
}

#[test]
fn the_suggested_signature_pasted_in_builds_to_the_same_rust() {
  if support::skip_without_rustc("the_suggested_signature_pasted_in_builds_to_the_same_rust") {
    return;
  }
  let fixture = repo_root().join("crates/voltaic-cli/tests/require_signatures/suggested.vlt");
  let source = std::fs::read_to_string(&fixture).expect("should read the fixture");
  let suggested = suggestions(&String::from_utf8_lossy(
    &require(std::slice::from_ref(&fixture)).stderr,
  ));
  let names: Vec<&str> = suggested.iter().map(|s| s.1.as_str()).collect();
  assert_eq!(
    names,
    ["depth", "shown", "applied"],
    "every unsigned definition is suggested"
  );

  let scratch = std::env::temp_dir().join(format!("voltaic-suggested-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should make a scratch directory");
  let before = scratch.join("before.vlt");
  let after = scratch.join("after.vlt");
  std::fs::write(&before, &source).expect("should copy the fixture");
  std::fs::write(&after, pasted(&source, &suggested)).expect("should write the pasted source");

  let checked = voltaic(&["check"], &after);
  let signed = voltaic(&["sig", "--require-signatures"], &after);
  let built_before = voltaic(&["build"], &before);
  let built_after = voltaic(&["build"], &after);
  let rust_before = std::fs::read_to_string(scratch.join("before.vrs"));
  let rust_after = std::fs::read_to_string(scratch.join("after.vrs"));
  let written = std::fs::read_to_string(&after).unwrap_or_default();
  std::fs::remove_dir_all(&scratch).ok();

  assert!(
    checked.status.success(),
    "the pasted signatures should build:\n{written}\n{}",
    String::from_utf8_lossy(&checked.stderr)
  );
  assert!(
    signed.status.success(),
    "the pasted signatures should satisfy the demand:\n{}",
    String::from_utf8_lossy(&signed.stderr)
  );
  assert!(built_before.status.success() && built_after.status.success());
  assert_eq!(
    rust_before.expect("the unsigned build writes .vrs"),
    rust_after.expect("the signed build writes .vrs"),
    "writing the inferred type down should not change the generated Rust:\n{written}"
  );
}

/// The language server's write-signature fixture (#226), and what this command
/// suggests for it. `crates/voltaic-lsp/tests/session.rs` reads the expectation
/// and asserts its code action inserts exactly these lines; this test keeps the
/// file equal to what `sig --require-signatures` actually prints, so the two
/// cannot drift apart behind a stale copy.
const LSP_FIXTURE: &str = "crates/voltaic-lsp/tests/inferred/methods.vlt.md";
const LSP_SUGGESTED: &str = "crates/voltaic-lsp/tests/inferred/methods.suggested";

#[test]
fn the_language_servers_expectation_is_what_sig_suggests() {
  let run = require(&[PathBuf::from(LSP_FIXTURE)]);
  assert!(
    !run.status.success(),
    "the fixture has unsigned published definitions"
  );
  let actual = String::from_utf8_lossy(&run.stderr).into_owned();
  let path = repo_root().join(LSP_SUGGESTED);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &actual).expect("should record the expectation");
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_else(|e| {
    panic!(
      "{} is missing ({e}); run with VOLTAIC_UPDATE=1 to record it",
      path.display()
    )
  });
  assert_eq!(
    actual, expected,
    "`sig --require-signatures {LSP_FIXTURE}` changed; re-run with VOLTAIC_UPDATE=1 if that was deliberate"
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
