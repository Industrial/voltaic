//! Industrial/voltaic#50: the function skeleton (`docs/120 - 122 - Program
//! Skeleton.md`).
//!
//! - `tests/skeleton/shapes.vlt.md` has one function per node kind. `shapes.json`
//!   is the `shapes.skel.json` that `voltaic build` writes beside the generated
//!   Rust, and `shapes.txt` is `voltaic explain main`.
//! - `specialised.txt` is `voltaic explain both examples/specialised.vlt.md`: a
//!   template is explained through the copies specialisation made of it.
//! - Every function in `examples/` has a skeleton, every node is one of the six
//!   kinds and carries a span, and the document names its version.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

const KINDS: [&str; 6] = ["bind", "call", "branch", "loop", "closure", "unknown"];

fn root() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn voltaic(args: &[&str]) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(root())
    .output()
    .expect("should run the voltaic binary")
}

fn expect(name: &str, actual: &str) {
  let path = root().join("tests/skeleton").join(name);
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, actual).expect("should write the expectation");
    panic!("{} rewritten; review it and run again", path.display());
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_else(|e| {
    panic!(
      "{} is missing ({e}); run with VOLTAIC_UPDATE=1",
      path.display()
    )
  });
  assert_eq!(actual, expected, "{name} differs");
}

fn scratch(tag: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!("voltaic-skeleton-{}-{tag}", std::process::id()));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should make a scratch directory");
  dir
}

fn stdout_of(out: &Output) -> String {
  assert!(
    out.status.success(),
    "{}",
    String::from_utf8_lossy(&out.stderr)
  );
  String::from_utf8_lossy(&out.stdout).into_owned()
}

#[test]
fn build_writes_the_skeleton_beside_the_generated_rust() {
  let dir = scratch("build");
  let output = dir.join("shapes.vrs");
  let output = output.to_str().expect("a UTF-8 path");
  stdout_of(&voltaic(&[
    "build",
    "tests/skeleton/shapes.vlt.md",
    "-o",
    output,
  ]));
  let first =
    std::fs::read_to_string(dir.join("shapes.skel.json")).expect("should write the skeleton");
  stdout_of(&voltaic(&[
    "build",
    "tests/skeleton/shapes.vlt.md",
    "-o",
    output,
  ]));
  let second =
    std::fs::read_to_string(dir.join("shapes.skel.json")).expect("should write the skeleton");
  assert_eq!(first, second, "the skeleton is stable across builds");
  expect("shapes.json", &first);
}

#[test]
fn explain_prints_one_functions_skeleton() {
  expect(
    "shapes.txt",
    &stdout_of(&voltaic(&[
      "explain",
      "main",
      "tests/skeleton/shapes.vlt.md",
    ])),
  );
}

#[test]
fn a_template_is_explained_through_its_copies() {
  expect(
    "specialised.txt",
    &stdout_of(&voltaic(&[
      "explain",
      "both",
      "examples/specialised.vlt.md",
    ])),
  );
}

#[test]
fn an_unknown_function_is_refused() {
  let out = voltaic(&["explain", "nowhere", "tests/skeleton/shapes.vlt.md"]);
  assert!(!out.status.success());
  assert!(String::from_utf8_lossy(&out.stderr).contains("no function called `nowhere`"));
}

fn check_nodes(nodes: &serde_json::Value, at: &str) {
  for node in nodes
    .as_array()
    .unwrap_or_else(|| panic!("{at}: nodes are a list"))
  {
    let kind = node["kind"]
      .as_str()
      .unwrap_or_else(|| panic!("{at}: a node has a kind"));
    assert!(
      KINDS.contains(&kind),
      "{at}: `{kind}` is not one of the six kinds"
    );
    assert!(
      node.get("span").is_some(),
      "{at}: a {kind} node has no span"
    );
    for key in ["value", "body", "receiver", "target", "condition", "source"] {
      if let Some(inner) = node.get(key) {
        check_nodes(inner, at);
      }
    }
    for list in ["arguments"] {
      for arg in node
        .get(list)
        .and_then(|a| a.as_array())
        .into_iter()
        .flatten()
      {
        check_nodes(arg, at);
      }
    }
    for arm in node
      .get("arms")
      .and_then(|a| a.as_array())
      .into_iter()
      .flatten()
    {
      check_nodes(&arm["nodes"], at);
    }
    if kind == "call" {
      assert!(
        node.get("via").is_some() && node.get("callee").is_some(),
        "{at}: a call names its callee and how it is reached"
      );
    }
  }
}

#[test]
fn every_function_in_the_examples_has_a_skeleton_of_the_six_kinds() {
  let text = stdout_of(&voltaic(&["explain", "--all", "--json", "examples"]));
  let document: serde_json::Value = serde_json::from_str(&text).expect("explain --json is JSON");
  assert_eq!(document["skeleton"], 1, "the schema names its version");
  let functions = document["functions"]
    .as_array()
    .expect("a list of functions");
  assert!(functions.len() > 100, "only {} functions", functions.len());
  for function in functions {
    let at = format!("{} {}", function["file"], function["name"]);
    assert!(function.get("span").is_some(), "{at} has no span");
    check_nodes(&function["body"], &at);
  }
}
