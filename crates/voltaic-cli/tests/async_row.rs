//! `voltaic sig` prints `async` in a function's row exactly when the build emits it
//! `async fn` (#520, the owner's ruling of 2027-01-01).
//!
//! A row used to collect `async` from any call of an async function and from an
//! `async move` block, so `main`, which only hands futures to `block_on`, printed
//! `! async`, and `summed`, whose `do` over `Future` the build lowers to an
//! `async fn`, did not. Each file below is transpiled and its `voltaic sig` read, and
//! the two lists of names must agree in both directions.

mod support;

use std::path::{Path, PathBuf};
use std::process::Command;

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

const FILES: &[&str] = &[
  "examples/async.vlt.md",
  "examples/colourless.vlt.md",
  "crates/voltaic-cli/tests/run/future_instance.vlt.md",
  "crates/voltaic-cli/tests/run/async_inferred.vlt.md",
  "crates/voltaic-cli/tests/run/async_block_deferred.vlt.md",
];

/// The names the Rust declares `async fn`, leaving out the copies the compiler adds.
fn async_fns(rust: &str) -> Vec<String> {
  let mut found: Vec<String> = rust
    .split("async fn ")
    .skip(1)
    .filter_map(|rest| {
      let name: String = rest
        .chars()
        .take_while(|c| c.is_alphanumeric() || *c == '_')
        .collect();
      (!name.is_empty()).then_some(name)
    })
    .collect();
  found.sort();
  found.dedup();
  found
}

/// The row of a `sig` line: what follows the top-level ` ! `, before ` @ `.
fn row_of(line: &str) -> String {
  let bytes = line.as_bytes();
  let mut depth = 0i32;
  let mut at = None;
  for (i, b) in bytes.iter().enumerate() {
    match b {
      b'(' | b'<' | b'[' => depth += 1,
      b')' | b']' => depth -= 1,
      b'>' if i > 0 && bytes[i - 1] != b'-' => depth -= 1,
      b'!' if depth == 0 && i > 0 && bytes[i - 1] == b' ' && bytes.get(i + 1) == Some(&b' ') => {
        at = Some(i + 2);
      }
      _ => {}
    }
  }
  match at {
    Some(start) => line[start..]
      .split(" @ ")
      .next()
      .unwrap_or_default()
      .to_string(),
    None => String::new(),
  }
}

fn rows(path: &Path) -> Vec<(String, String)> {
  let out = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .arg("sig")
    .arg(path)
    .output()
    .expect("voltaic sig runs");
  String::from_utf8_lossy(&out.stdout)
    .lines()
    .filter_map(|line| {
      let (name, _) = line.split_once(" : ")?;
      Some((name.trim().to_string(), row_of(line)))
    })
    .collect()
}

#[test]
fn a_row_holds_async_exactly_when_the_function_is_emitted_async() {
  let mut wrong = Vec::new();
  for file in FILES {
    let path = root().join(file);
    let rust = support::transpile_path(&path).rust.clone();
    let emitted = async_fns(&rust);
    let printed = rows(&path);
    for (name, row) in &printed {
      let suspends = row.split(" + ").any(|e| e.trim() == "async");
      let is_async = emitted.contains(name);
      if suspends != is_async {
        wrong.push(format!(
          "{file}: `{name}` prints row `{row}` but is emitted {}",
          if is_async { "`async fn`" } else { "`fn`" }
        ));
      }
    }
    for name in &emitted {
      if !name.starts_with("__vlt_")
        && !name.ends_with("_async")
        && !printed.iter().any(|(n, _)| n == name)
      {
        wrong.push(format!(
          "{file}: `async fn {name}` has no row in `voltaic sig`"
        ));
      }
    }
  }
  assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}
