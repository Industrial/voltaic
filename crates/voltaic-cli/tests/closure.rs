//! `voltaic sig --deny --closure`: the row bound over a crate's dependency closure
//! (Industrial/voltaic#533, doc 93 §10.20).
//!
//! The fixtures under `tests/closure/` are vendored crates read through
//! `cargo metadata --offline`, so nothing reaches a registry. `app` depends on
//! `tinydep`, whose `read_raw` is an `unsafe fn` and therefore stays Rust when
//! lifted; `mixed` depends on `tinydep` and `panicky`, which holds a known
//! `panic` (an `unwrap`) and a `macro_rules!` macro whose expansion Voltaic does
//! not read. Each run caches its certificates in a directory of its own.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn fixtures() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests")
}

fn cache(name: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-closure-{name}-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&dir);
  dir
}

fn gate(effects: &str, krate: &str, vouch: Option<&str>, cache: &Path) -> Output {
  let mut command = Command::new(env!("CARGO_BIN_EXE_voltaic"));
  command
    .args(["sig", "--deny", effects, "--closure"])
    .arg(fixtures().join("closure").join(krate).join("Cargo.toml"))
    .arg("--cache")
    .arg(cache);
  if let Some(file) = vouch {
    command
      .arg("--vouch")
      .arg(fixtures().join("closure").join(file));
  }
  command
    .arg(fixtures().join("deny/pure.vlt.md"))
    .output()
    .expect("should run voltaic sig")
}

fn texts(run: &Output) -> (String, String) {
  (
    String::from_utf8_lossy(&run.stdout).to_string(),
    String::from_utf8_lossy(&run.stderr).to_string(),
  )
}

#[test]
fn an_unliftable_item_in_the_closure_fails_deny_panic_and_is_named() {
  let dir = cache("unliftable");
  let run = gate("panic", "app", None, &dir);
  let (stdout, stderr) = texts(&run);
  assert!(
    !run.status.success(),
    "an unread item should fail the gate:\n{stdout}\n{stderr}"
  );
  assert!(
    stderr.contains(
      "tinydep 0.1.0 src/lib.rs: `unsafe fn read_raw` has a row Voltaic could not read: it is kept in a `rust` block, which Voltaic does not read"
    ),
    "the refusal names the package, the file and the item:\n{stderr}"
  );
  assert!(
    stderr.contains("error: 1 item(s) in the dependency closure"),
    "exactly one item offends:\n{stderr}"
  );
  for clean in ["`double`", "`larger`"] {
    assert!(
      !stderr.contains(clean),
      "{clean} lifts and is pure:\n{stderr}"
    );
  }
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_vouched_item_is_listed_in_the_output() {
  let dir = cache("vouched");
  let run = gate("panic", "app", Some("vouch.txt"), &dir);
  let (stdout, stderr) = texts(&run);
  assert!(
    run.status.success(),
    "the one unread item is vouched for:\n{stdout}\n{stderr}"
  );
  let vouch = fixtures().join("closure/vouch.txt").display().to_string();
  assert!(
    stdout.contains(&format!(
      "vouched: tinydep 0.1.0 src/lib.rs: `unsafe fn read_raw`: it reads the one pointer its caller hands it, and performs no IO and no panic ({vouch}:3)"
    )),
    "the vouched item is listed with its reason and where the vouch is:\n{stdout}"
  );
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn an_unread_item_fails_every_denied_effect() {
  let dir = cache("every");
  let run = gate("io", "app", None, &dir);
  let (_, stderr) = texts(&run);
  assert!(
    !run.status.success(),
    "an unread row could hold io:\n{stderr}"
  );
  assert!(
    stderr.contains("`unsafe fn read_raw` has a row Voltaic could not read"),
    "{stderr}"
  );
}

#[test]
fn a_known_panic_and_an_unread_macro_are_refused_beside_a_vouch() {
  let dir = cache("mixed");
  let run = gate("panic", "mixed", Some("vouch.txt"), &dir);
  let (stdout, stderr) = texts(&run);
  assert!(
    !run.status.success(),
    "panicky's `first` panics:\n{stdout}\n{stderr}"
  );
  assert!(
    stderr.contains("panicky 0.2.0 src/lib.rs: `first` has panic, which `--deny` refuses"),
    "a vouch covers an unread row, never an inferred panic:\n{stderr}"
  );
  assert!(
    stderr.contains("`three` has a row Voltaic could not read: it calls the macro `sum!`, whose expansion Voltaic does not read"),
    "{stderr}"
  );
  assert!(
    stderr.contains("`macro_rules! sum` has a row Voltaic could not read"),
    "{stderr}"
  );
  assert!(
    stdout.contains("vouched: tinydep 0.1.0 src/lib.rs: `unsafe fn read_raw`"),
    "{stdout}"
  );
  assert!(
    stderr.contains("error: 3 item(s) in the dependency closure"),
    "{stderr}"
  );
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_certificate_is_cached_by_package_version_and_features() {
  let dir = cache("cached");
  let first = gate("panic", "app", Some("vouch.txt"), &dir);
  let (stdout, _) = texts(&first);
  assert!(
    stdout.contains("closure: tinydep 0.1.0 (default, fast): lifted 1 file(s) into"),
    "the first run lifts, and names the features it was keyed by:\n{stdout}"
  );
  let second = gate("panic", "app", Some("vouch.txt"), &dir);
  let (stdout, stderr) = texts(&second);
  assert!(second.status.success(), "{stderr}");
  assert!(
    stdout.contains("closure: tinydep 0.1.0 (default, fast): certificate cached in"),
    "the second run reads the certificate the first wrote:\n{stdout}"
  );
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_vouch_that_matches_nothing_is_reported() {
  let dir = cache("stale");
  let run = gate("panic", "app", Some("stale.txt"), &dir);
  let (_, stderr) = texts(&run);
  assert!(run.status.success(), "{stderr}");
  assert!(
    stderr.contains("the vouch for tinydep `fn gone` matched nothing in the closure"),
    "{stderr}"
  );
  let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn a_vouch_without_a_reason_is_refused() {
  let dir = cache("unreasoned");
  let run = gate("panic", "app", Some("unreasoned.txt"), &dir);
  let (_, stderr) = texts(&run);
  assert!(!run.status.success(), "{stderr}");
  assert!(stderr.contains("gives no reason"), "{stderr}");
}

#[test]
fn the_crate_and_its_closure_are_both_gated() {
  let dir = cache("both");
  let run = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["sig", "--deny", "io", "--closure"])
    .arg(fixtures().join("closure/app/Cargo.toml"))
    .arg("--cache")
    .arg(&dir)
    .arg(fixtures().join("deny/impure.vlt.md"))
    .output()
    .expect("should run voltaic sig");
  let (_, stderr) = texts(&run);
  assert!(!run.status.success(), "{stderr}");
  assert!(
    stderr.contains("2 definition(s) carry an effect `--deny io` refuses"),
    "{stderr}"
  );
  assert!(
    stderr.contains("1 item(s) in the dependency closure"),
    "{stderr}"
  );
  let _ = std::fs::remove_dir_all(&dir);
}
