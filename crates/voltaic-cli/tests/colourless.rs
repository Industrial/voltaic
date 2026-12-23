//! Colourless async (#152, `docs/107 - 109 - Colourless Async.md`).
//!
//! `examples/colourless.vlt.md` writes `retry` once and uses it with a sync and an
//! async callback. That both copies compile and run is `examples.rs`'s and
//! `run.rs`'s job, and that each is the hand-written twin's IR is
//! `voltaic-bench`'s `zero_cost.rs`. This file asserts what those cannot see:
//! both copies are emitted, and the generated code names no executor and no
//! crate.

mod support;

use std::path::Path;

fn generated() -> String {
  let here = Path::new(env!("CARGO_MANIFEST_DIR"));
  support::transpile_path(&here.join("../../examples/colourless.vlt.md"))
    .rust
    .clone()
}

#[test]
fn one_definition_is_emitted_as_a_sync_and_an_async_copy() {
  let rust = generated();
  assert!(
    rust.contains("fn retry(attempts: u32, op: impl Fn(u32)"),
    "{rust}"
  );
  assert!(
    rust.contains("async fn retry_async(attempts: u32, op: impl AsyncFn(u32)"),
    "{rust}"
  );
  assert!(rust.contains("let got = op(tried);"), "{rust}");
  assert!(rust.contains("let got = op(tried).await;"), "{rust}");
  assert!(rust.contains("retry_async(3, fetch).await"), "{rust}");
  assert!(rust.contains("retry(3, flaky)"), "{rust}");
}

#[test]
fn the_copies_name_no_executor_and_no_crate() {
  let rust = generated();
  for line in rust.lines().filter(|l| !l.trim_start().starts_with("//")) {
    for word in line
      .split(|c: char| !(c.is_alphanumeric() || c == '_' || c == ':'))
      .filter(|w| w.contains("::"))
    {
      let root = word.split("::").next().unwrap_or_default();
      assert!(
        matches!(
          root,
          "core" | "std" | "Box" | "Waker" | "Context" | "Poll" | "F" | ""
        ),
        "`{root}` in `{line}` is outside `core`, `std` and the program"
      );
    }
  }
}
