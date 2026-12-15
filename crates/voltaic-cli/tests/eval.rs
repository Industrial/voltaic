//! `voltaic eval` and `voltaic repl`: every answer comes from compiled code
//! (Industrial/voltaic#40).
//!
//! Two corpora, each case a file beside its expectation:
//!
//! ```text
//! tests/eval/arithmetic.expr      tests/eval/arithmetic.stdout
//! tests/eval/definitions.vlt      (passed with --load when present)
//! tests/repl/session.session      tests/repl/session.stdout
//! ```
//!
//! An `.expr` is the expression `voltaic eval` is given; a `.session` is fed to
//! `voltaic repl` on stdin, one input per line and a blank line closing a
//! multi-line definition. A `.vlt` of the same stem is loaded first. A case
//! with a `.stderr` is compared on stderr too, which is how a compile error
//! is pinned; an `eval` case with a `.stderr` must also fail.
//!
//! Each case is compiled by real rustc and run, because that is the whole
//! design: the REPL is not an interpreter, so the only way to check what it
//! prints is to let rustc build it. `VOLTAIC_UPDATE=1` re-records the
//! expectations from what the commands printed.

mod support;

use std::io::Write as _;
use std::path::{Path, PathBuf};
use std::process::{Command, Output, Stdio};

fn corpus(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests")
    .join(name)
}

fn inputs(dir: &Path, extension: &str) -> Vec<PathBuf> {
  let mut found: Vec<PathBuf> = std::fs::read_dir(dir)
    .unwrap_or_else(|e| panic!("should read {}: {e}", dir.display()))
    .map(|e| e.expect("should read an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == extension))
    .collect();
  found.sort();
  found
}

/// A `.vlt` of the input's stem is loaded before it.
fn flags(input: &Path) -> Vec<String> {
  let mut flags = Vec::new();
  let definitions = input.with_extension("vlt");
  if definitions.exists() {
    flags.push("--load".to_string());
    flags.push(definitions.display().to_string());
  }
  flags
}

fn voltaic() -> Command {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
}

fn eval(input: &Path) -> Output {
  let expression = std::fs::read_to_string(input).expect("should read the expression");
  voltaic()
    .arg("eval")
    .args(flags(input))
    .arg(expression.trim_end())
    .output()
    .expect("should run voltaic eval")
}

fn repl(input: &Path) -> Output {
  let script = std::fs::read(input).expect("should read the session");
  let mut child = voltaic()
    .arg("repl")
    .args(flags(input))
    .stdin(Stdio::piped())
    .stdout(Stdio::piped())
    .stderr(Stdio::piped())
    .spawn()
    .expect("should start voltaic repl");
  child
    .stdin
    .take()
    .expect("a stdin")
    .write_all(&script)
    .expect("should write the session");
  child.wait_with_output().expect("should finish")
}

/// Compare, or record under `VOLTAIC_UPDATE`, one stream against its file.
fn expect(path: &Path, actual: &[u8], required: bool) {
  let actual = String::from_utf8_lossy(actual).to_string();
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    if required || path.exists() || !actual.is_empty() {
      std::fs::write(path, &actual).expect("should write the expectation");
    }
    return;
  }
  if !required && !path.exists() {
    return;
  }
  let expected = std::fs::read_to_string(path).unwrap_or_else(|e| {
    panic!(
      "{} is missing ({e}); run with VOLTAIC_UPDATE=1 to record it",
      path.display()
    )
  });
  assert_eq!(
    actual,
    expected,
    "{} differs; re-run with VOLTAIC_UPDATE=1 if the change was deliberate",
    path.display()
  );
}

#[test]
fn every_eval_case_prints_its_expectation() {
  if support::skip_without_rustc("every_eval_case_prints_its_expectation") {
    return;
  }
  let cases = inputs(&corpus("eval"), "expr");
  assert!(!cases.is_empty(), "the eval corpus should not be empty");
  for input in &cases {
    let out = eval(input);
    let fails = input.with_extension("stderr").exists();
    if std::env::var_os("VOLTAIC_UPDATE").is_none() {
      assert_eq!(
        out.status.success(),
        !fails,
        "{}: a case with a .stderr must fail and one without must pass:\n{}",
        input.display(),
        String::from_utf8_lossy(&out.stderr)
      );
    }
    expect(&input.with_extension("stdout"), &out.stdout, true);
    expect(&input.with_extension("stderr"), &out.stderr, false);
  }
}

#[test]
fn every_repl_session_prints_its_expectation() {
  if support::skip_without_rustc("every_repl_session_prints_its_expectation") {
    return;
  }
  let cases = inputs(&corpus("repl"), "session");
  assert!(!cases.is_empty(), "the repl corpus should not be empty");
  for input in &cases {
    let out = repl(input);
    assert!(
      out.status.success(),
      "{}: a session ends cleanly even when an input fails:\n{}",
      input.display(),
      String::from_utf8_lossy(&out.stderr)
    );
    expect(&input.with_extension("stdout"), &out.stdout, true);
    expect(&input.with_extension("stderr"), &out.stderr, false);
  }
}

/// A kept session directory survives the command, so the next `eval` in it
/// reuses rustc's incremental cache. That is what makes it a session.
#[test]
fn a_kept_session_directory_survives_with_its_incremental_cache() {
  if support::skip_without_rustc("a_kept_session_directory_survives_with_its_incremental_cache") {
    return;
  }
  let dir = std::env::temp_dir().join(format!("voltaic-eval-kept-{}", std::process::id()));
  let _ = std::fs::remove_dir_all(&dir);
  let input = corpus("eval").join("arithmetic.expr");
  let expression = std::fs::read_to_string(&input).expect("should read the expression");
  let out = voltaic()
    .args(["eval", "--session"])
    .arg(&dir)
    .arg(expression.trim_end())
    .output()
    .expect("should run voltaic eval");
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  assert!(
    dir.join("session.vlt").exists(),
    "the session source is kept"
  );
  assert!(
    dir.join("incremental").is_dir(),
    "rustc's incremental cache is kept"
  );
  let _ = std::fs::remove_dir_all(&dir);
}

/// Every `.stdout` and `.stderr` belongs to an input, so none goes stale.
#[test]
fn every_expectation_has_its_input() {
  for (dir, extension) in [("eval", "expr"), ("repl", "session")] {
    for entry in std::fs::read_dir(corpus(dir)).expect("should read the corpus") {
      let path = entry.expect("should read an entry").path();
      let kind = path.extension().and_then(|x| x.to_str()).unwrap_or("");
      if kind == "stdout" || kind == "stderr" || kind == "vlt" {
        assert!(
          path.with_extension(extension).exists(),
          "{} has no .{extension} beside it",
          path.display()
        );
      }
    }
  }
}
