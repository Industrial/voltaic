//! The compiler certifies itself: `voltaic sig --deny panic,diverge` over every
//! crate's `vlt/`, held to a recorded exception list (Industrial/voltaic#540).
//!
//! Doc 138 §5 reduced #540 to three things for 4.0: a baseline per crate, a
//! ratchet that fails on any increase, and the exception list in
//! `docs/STATUS.md`. Driving each crate to zero is 4.x work. This test is the
//! baseline and the ratchet; `status.rs` renders the list it guards.
//!
//! `tests/certify/exceptions.txt` holds one line per definition and effect,
//! `<crate>/<path under the crate>\t<definition>\t<effect>`. The gate compares
//! it with what the compiler infers now, in both directions:
//!
//! - **A definition, or an effect on one, that is not in the list fails.** That
//!   is the ratchet. `VOLTAIC_UPDATE` does not add it: a new exception is added
//!   to the file by hand, so it reaches a reviewer as a line in the diff.
//! - **A listed exception that is gone fails too**, so the list never claims
//!   more than the tree holds. `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli
//!   --test certify` removes those lines, and then fails, like every other
//!   updatable corpus here.
//!
//! `tests/certify/reasons.txt` gives each crate with an exception the reason
//! it has them, and the gate fails on a crate with exceptions and no reason, or
//! a reason for a crate with none.
//!
//! The rows are Lattice's, so the list inherits every blind spot doc 93 §10.12
//! restates: a `rust` block, a verbatim macro body and a method Lattice does
//! not know all pass unseen. A clean crate here is clean *as inferred*.

use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use std::process::Command;

/// The two effects the certificate covers (#540's sharp ask).
const DENIED: &str = "panic,diverge";

fn workspace_root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn certify_dir() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/certify")
}

/// Every crate under `crates/` with a `vlt/`, by name.
fn crates_with_source(root: &Path) -> Vec<String> {
  let mut out: Vec<String> = std::fs::read_dir(root.join("crates"))
    .expect("should read crates/")
    .flatten()
    .filter(|e| e.path().join("vlt").is_dir())
    .map(|e| e.file_name().to_string_lossy().into_owned())
    .collect();
  out.sort();
  out
}

/// One refusal line of `sig --deny`, as `(location, definition, effects)`.
///
/// The line is `<path>:<line>:<col>: `<name>` has <a + b>, which `--deny`
/// refuses`. The line and column are dropped: they move with every edit above
/// a definition, and an exception is the same exception wherever it sits.
fn refusal(line: &str) -> Option<(String, String, Vec<String>)> {
  let body = line.strip_suffix(", which `--deny` refuses")?;
  let (head, rest) = body.split_once(": `")?;
  let (name, effects) = rest.split_once("` has ")?;
  let mut parts = head.rsplitn(3, ':');
  let (_col, _line, path) = (parts.next()?, parts.next()?, parts.next()?);
  let path = path.replace("//", "/");
  let path = path.strip_prefix("crates/").unwrap_or(&path).to_owned();
  Some((
    path,
    name.to_owned(),
    effects.split(" + ").map(str::to_owned).collect(),
  ))
}

/// What the compiler infers now: one entry per definition and denied effect,
/// sorted, duplicates kept (two members of one name in one file are two
/// exceptions).
fn measured(root: &Path) -> Vec<String> {
  let inputs: Vec<String> = crates_with_source(root)
    .iter()
    .map(|c| format!("crates/{c}/vlt"))
    .collect();
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .current_dir(root)
    .args(["sig", "--deny", DENIED])
    .args(&inputs)
    .output()
    .expect("should run voltaic sig --deny");
  let stderr = String::from_utf8_lossy(&run.stderr);
  let mut out = Vec::new();
  for line in stderr.lines() {
    if let Some((path, name, effects)) = refusal(line) {
      for effect in effects {
        out.push(format!("{path}\t{name}\t{effect}"));
      }
    }
  }
  // A run that names nothing yet fails reports an error of its own, which is
  // not a certificate: refuse to read it as one.
  assert!(
    run.status.success() || !out.is_empty(),
    "voltaic sig --deny failed without naming a definition:\n{stderr}"
  );
  out.sort();
  out
}

/// The recorded exceptions, sorted, comments and blank lines dropped.
fn recorded() -> Vec<String> {
  let text = std::fs::read_to_string(certify_dir().join("exceptions.txt")).unwrap_or_default();
  let mut out: Vec<String> = text
    .lines()
    .filter(|l| !l.is_empty() && !l.starts_with('#'))
    .map(str::to_owned)
    .collect();
  out.sort();
  out
}

/// The header kept at the top of `exceptions.txt` when it is rewritten.
const HEADER: &str = "# The compiler's own exceptions to `voltaic sig --deny panic,diverge`\n\
# (Industrial/voltaic#540). Checked by crates/voltaic-cli/tests/certify.rs.\n\
# One line per definition and effect: <crate>/<path>\\t<definition>\\t<effect>.\n\
# VOLTAIC_UPDATE=1 only removes lines. A new exception is added here by hand.\n";

/// `a` minus `b`, as multisets.
fn minus(a: &[String], b: &[String]) -> Vec<String> {
  let mut left: BTreeMap<&str, usize> = BTreeMap::new();
  for x in b {
    *left.entry(x.as_str()).or_default() += 1;
  }
  let mut out = Vec::new();
  for x in a {
    match left.get_mut(x.as_str()) {
      Some(n) if *n > 0 => *n -= 1,
      _ => out.push(x.clone()),
    }
  }
  out
}

#[test]
fn the_compiler_gains_no_panic_or_diverge_exception() {
  let root = workspace_root();
  let now = measured(&root);
  let listed = recorded();
  let added = minus(&now, &listed);
  let gone = minus(&listed, &now);

  if std::env::var("VOLTAIC_UPDATE").is_ok() && !gone.is_empty() {
    let kept = minus(&listed, &gone);
    let mut text = HEADER.to_owned();
    for line in &kept {
      text.push_str(line);
      text.push('\n');
    }
    std::fs::write(certify_dir().join("exceptions.txt"), text)
      .expect("should write exceptions.txt");
    panic!(
      "removed {} exception(s) the tree no longer has from tests/certify/exceptions.txt. \
       Review the diff, then regenerate docs/STATUS.md:\n{}",
      gone.len(),
      gone.join("\n")
    );
  }

  assert!(
    added.is_empty(),
    "{} new exception(s) to `voltaic sig --deny {DENIED}` (#540's ratchet). Remove the panic or \
     the unproven loop, or add the line(s) to crates/voltaic-cli/tests/certify/exceptions.txt by \
     hand so a reviewer sees them:\n{}",
    added.len(),
    added.join("\n")
  );
  assert!(
    gone.is_empty(),
    "{} listed exception(s) are gone from the tree. Shrink the list: VOLTAIC_UPDATE=1 cargo test \
     -p voltaic-cli --test certify, then regenerate docs/STATUS.md:\n{}",
    gone.len(),
    gone.join("\n")
  );
}

#[test]
fn every_crate_with_an_exception_has_a_reason() {
  let text =
    std::fs::read_to_string(certify_dir().join("reasons.txt")).expect("should read reasons.txt");
  let reasons: Vec<&str> = text
    .lines()
    .filter(|l| !l.is_empty() && !l.starts_with('#'))
    .filter_map(|l| l.split_once('\t').map(|(c, _)| c))
    .collect();
  let mut excepted: Vec<String> = recorded()
    .iter()
    .filter_map(|l| l.split('/').next().map(str::to_owned))
    .collect();
  excepted.dedup();
  let missing: Vec<&String> = excepted
    .iter()
    .filter(|c| !reasons.contains(&c.as_str()))
    .collect();
  let stale: Vec<&&str> = reasons
    .iter()
    .filter(|c| !excepted.iter().any(|e| e == **c))
    .collect();
  assert!(
    missing.is_empty() && stale.is_empty(),
    "tests/certify/reasons.txt is out of step with exceptions.txt: no reason for {missing:?}, a \
     reason for a crate with no exception {stale:?}"
  );
}

#[test]
fn a_refusal_line_is_read_without_its_position() {
  let line =
    std::fs::read_to_string(certify_dir().join("refusal.txt")).expect("should read refusal.txt");
  let (path, name, effects) = refusal(line.trim_end()).expect("the fixture line is a refusal");
  assert_eq!(path, "voltaic-lexer/vlt/lex.vlt.md");
  assert_eq!(name, "run");
  assert_eq!(effects, ["panic", "diverge"]);
}
