//! The lowering for an outside verifier: `?` written as the `match` it means.
//!
//! Industrial/voltaic#66. Aeneas reads `x?` on an `Option` as two calls it has
//! no model for, `Try::branch` and `FromResidual::from_residual`, and emits them
//! as axioms; the same code written as a `match` with an early `return` extracts
//! with none (#66's probe has the table). `voltaic build --verifiable` writes
//! that second form. It is opt-in, and the default output does not change.
//!
//! Every fixture is a file under `tests/verifiable/` with its expected `.vrs`
//! beside it. `VOLTAIC_UPDATE=1` rewrites the expectations and then fails, so a
//! changed expectation is always reviewed. Each is also compiled by rustc.

use std::path::PathBuf;
use std::process::Command;

use voltaic_driver::{emit_file, emit_file_with, rustc_path};

const FIXTURES: &[&str] = &["option_chain", "result_chain", "closure_kept", "chain_loop"];

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/verifiable")
    .join(format!("{name}.vlt.md"))
}

fn lowered(name: &str) -> String {
  let path = fixture(name);
  match emit_file_with(&path, &format!("{name}.vlt.md"), true) {
    Ok(out) => out.rust,
    Err(diagnostics) => panic!("{} should build: {diagnostics:#?}", path.display()),
  }
}

fn plain(name: &str) -> String {
  let path = fixture(name);
  match emit_file(&path, &format!("{name}.vlt.md")) {
    Ok(out) => out.rust,
    Err(diagnostics) => panic!("{} should build: {diagnostics:#?}", path.display()),
  }
}

#[test]
fn each_fixture_emits_its_expectation() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut changed = Vec::new();
  for name in FIXTURES {
    let expected_path = voltaic_lexer::replace_suffix(&fixture(name), "vrs");
    let actual = lowered(name);
    if updating {
      std::fs::write(&expected_path, &actual).expect("should write the expectation");
      changed.push(expected_path.display().to_string());
      continue;
    }
    let expected = read_page(&expected_path)
      .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
    assert_eq!(actual, expected, "{name}: the verifier lowering changed");
  }
  assert!(
    !updating,
    "rewrote {changed:?} — review the diff rather than absorbing it"
  );
}

/// The point of the lowering: no `?` is left at function level.
#[test]
fn no_question_mark_is_left_at_function_level() {
  for name in ["option_chain", "result_chain"] {
    let text = lowered(name);
    assert!(
      !text.contains('?'),
      "{name}: a `?` reached the lowered Rust:\n{text}"
    );
    assert!(
      plain(name).contains('?'),
      "{name}: the fixture has no `?` to lower"
    );
  }
}

/// A `?` inside a closure returns from the closure, not from the function, and
/// the function's return type says nothing about it. It is left alone.
#[test]
fn a_question_mark_inside_a_closure_is_left_alone() {
  let text = lowered("closure_kept");
  assert!(
    text.contains(".checked_sub(1)?"),
    "the closure's `?` should survive:\n{text}"
  );
  assert!(
    !text.contains("lengths(words)?"),
    "the function-level `?` should be lowered:\n{text}"
  );
}

/// An iterator chain collected into a `Vec` becomes the loop it means. Aeneas
/// emits Lean that does not compile for `filter`, `map` and `collect`, and Lean
/// with no axioms for a `for` that pushes (#66's probe).
#[test]
fn a_collected_chain_becomes_a_loop() {
  let text = lowered("chain_loop");
  for gone in [".filter(", ".map(", ".collect()"] {
    let kept = text.matches(gone).count();
    let before = plain("chain_loop").matches(gone).count();
    assert!(
      kept < before,
      "`{gone}` appears {kept} times lowered and {before} times plain:\n{text}"
    );
  }
  assert!(text.contains("let mut __vlt_out = Vec::new();"), "{text}");
  assert!(text.contains("for __vlt_item in "), "{text}");
  assert!(text.contains("__vlt_out.push("), "{text}");
}

/// The chains the lowering must leave alone: a closure whose body leaves the
/// closure with `?`, a function passed by name, and a chain that is not
/// collected into something the source says is a `Vec`.
#[test]
fn a_chain_it_cannot_inline_is_left_alone() {
  let text = lowered("chain_loop");
  let squashed: String = text.split_whitespace().collect();
  assert!(
    squashed.contains("words.iter().map(|w|Some(w.len().checked_sub(1)?)).collect()"),
    "a closure with `?` in it must stay a closure:\n{text}"
  );
  assert!(
    squashed.contains("numbers.iter().map(double).collect()"),
    "a function passed by name is not inlined:\n{text}"
  );
  assert!(
    text.contains(".collect::<String>()") || text.contains("let joined: String = "),
    "a chain collected into a `String` is not a `Vec` loop:\n{text}"
  );
}

/// A function that returns neither `Option` nor `Result` is untouched, and so
/// is the whole file when it is built without the flag.
#[test]
fn nothing_else_changes() {
  let text = lowered("closure_kept");
  assert!(
    text.contains("pub fn untouched(n: u32) -> u32 {\n    n\n}"),
    "{text}"
  );
  for name in FIXTURES {
    assert_ne!(
      lowered(name),
      plain(name),
      "{name}: the flag changed nothing"
    );
  }
}

/// Generated names carry the `__vlt_` prefix, as every generated name must.
#[test]
fn the_bound_names_are_generated_names() {
  let text = lowered("result_chain");
  assert!(text.contains("Ok(__vlt_held) => __vlt_held"), "{text}");
  assert!(
    text.contains("Err(__vlt_failed) => return Err(From::from(__vlt_failed))"),
    "{text}"
  );
}

/// rustc is the check that the lowered form is well typed: the `match` has to
/// infer what the `?` inferred, the `parse::<u32>` in `result_chain` included.
#[test]
fn rustc_accepts_every_lowered_fixture() {
  let Some(rustc) = rustc_path() else {
    eprintln!("skipping rustc_accepts_every_lowered_fixture: no working rustc");
    return;
  };
  let dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("verifiable");
  std::fs::create_dir_all(&dir).expect("should create the scratch directory");
  for name in FIXTURES {
    let source = dir.join(format!("{name}.rs"));
    std::fs::write(&source, lowered(name)).expect("should write the lowered Rust");
    let out = Command::new(&rustc)
      .args([
        "--edition",
        "2024",
        "--crate-type",
        "lib",
        "--crate-name",
        "lowered",
      ])
      .args(["--emit", "metadata", "-A", "dead_code", "-o"])
      .arg(dir.join(format!("{name}.rmeta")))
      .arg(&source)
      .output()
      .expect("should run rustc");
    assert!(
      out.status.success() && out.stderr.is_empty(),
      "{name}: rustc should accept the lowered Rust with no diagnostic:\n{}",
      String::from_utf8_lossy(&out.stderr)
    );
  }
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
